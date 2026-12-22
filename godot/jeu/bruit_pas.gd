class_name BruitPas
extends AudioStreamPlayer3D
## Bruit de pas : un son chaque fois qu'un pied de Woinux se pose (os « pieds » du squelette),
## quel que soit le mouvement (marche, course, pietinement, reception d'un saut). Le son depend
## de ce qui est sous les pieds, et il est plus fort quand Woinux va vite.
## Le son de base est « stream » (l'herbe) ; « sons_sol » donne d'autres sons selon ce qu'il touche,
## puis viennent, dans l'ordre : la neige, les flaques, les cailloux (zones), la terre des chemins
## et les feuilles mortes sous les feuillus (a l'automne et l'hiver, et toujours tout pres du tronc).

## Emis a chaque pas, avec le son joue et la position du pied.
signal pose(son: AudioStream, pied: Vector3)

@export var squelette: Skeleton3D
@export var corps: CharacterBody3D
@export var pieds: PackedStringArray = ["pied_G", "pied_D"]
## Un pied touche le sol quand il descend sous cette hauteur (au-dessus des pieds du personnage)...
@export var hauteur_contact := 0.09
## ... apres s'etre leve au-dessus de celle-ci.
@export var hauteur_levee := 0.15
## Sons selon le sol : nom d'un noeud parmi les parents de ce que Woinux a sous les pieds -> son.
@export var sons_sol: Dictionary[String, AudioStream] = {}
## Volume en dB a l'arret ou au pas lent, et a pleine course (vitesse_pleine).
@export var volume_lent := -10.0
@export var volume_course := -1.0
@export var vitesse_pleine := 2.2
@export_group("Sols")
@export var son_neige: AudioStream = preload("res://sons/pas_neige.tres")
@export var son_flaque: AudioStream = preload("res://sons/pas_flaque.tres")
@export var son_cailloux: AudioStream = preload("res://sons/pas_cailloux.tres")
@export var son_terre: AudioStream = preload("res://sons/pas_terre.tres")
@export var son_feuilles: AudioStream = preload("res://sons/pas_feuilles.tres")
@export var meteo: NodePath = ^"../../Meteo"
@export var saisons: NodePath = ^"../../Saisons"
@export var flaques: NodePath = ^"../../Flaques"
## Rubans des sentiers (MeshInstance3D enfants), et demi-largeur de terre battue.
@export var sentiers: NodePath = ^"../../Sentiers"
@export var largeur_chemin := 0.8
@export var arbres: NodePath = ^"../../Clairiere/Arbres"
## Distance au tronc d'un feuillu ou l'on marche dans les feuilles (en automne et hiver ; toujours).
@export var rayon_feuilles := 3.2
@export var rayon_feuilles_toujours := 1.3
## Zones de cailloux : (x, z, rayon) en metres. Rochers des Ardennes, place du village, grotte.
@export var zones_cailloux := PackedVector3Array([Vector3(40, -23, 10), Vector3(-1, -47, 9), Vector3(50, -28, 7)])
@export_group("")
## Silence tant que ce lecteur joue (la bande-son du spectacle a ses propres bruits de sabots).
@export var muet_pendant: AudioStreamPlayer

var _os: PackedInt32Array = []
var _leve: Array[bool] = []
var _son_herbe: AudioStream
## Son impose par un autre noeud (l'eau, voir Patauger), a la place de celui du sol.
var son_force: AudioStream = null
const _TRACES := preload("res://jeu/traces.gd")
var _chemin := PackedVector2Array()  # points des rubans des sentiers
var _feuillus := PackedVector2Array()


func _ready() -> void:
	_son_herbe = stream
	_lire_sols.call_deferred()
	for p in pieds:
		_os.append(squelette.find_bone(p) if squelette else -1)
		_leve.append(false)


func _process(_delta: float) -> void:
	if squelette == null or corps == null:
		return
	for i in _os.size():
		if _os[i] < 0:
			continue
		var h := (squelette.global_transform * squelette.get_bone_global_pose(_os[i])).origin.y - corps.global_position.y
		if h > hauteur_levee:
			_leve[i] = true
		elif h < hauteur_contact and _leve[i]:
			_leve[i] = false
			if corps.is_on_floor() and not (muet_pendant and muet_pendant.playing):
				poser((squelette.global_transform * squelette.get_bone_global_pose(_os[i])).origin)


## Joue un pas, avec le son du sol actuel.
func poser(pied := Vector3.INF) -> void:
	if pied == Vector3.INF:
		pied = corps.global_position
	stream = son_force if son_force else _son_du_sol()
	var v := Vector2(corps.velocity.x, corps.velocity.z).length()
	volume_db = lerpf(volume_lent, volume_course, clampf(v / maxf(vitesse_pleine, 0.01), 0.0, 1.0))
	play()
	pose.emit(stream, pied)


func _son_du_sol() -> AudioStream:
	for i in corps.get_slide_collision_count():
		var c := corps.get_slide_collision(i)
		if c.get_normal().y < 0.5:
			continue
		var n := c.get_collider() as Node
		while n:
			if sons_sol.has(String(n.name)):
				return sons_sol[String(n.name)]
			n = n.get_parent()
	var p := corps.global_position
	var q := Vector2(p.x, p.z)
	var m := get_node_or_null(meteo)
	if m and m.neige > 0.3 and son_neige:
		return son_neige
	var f := get_node_or_null(flaques) as Node3D
	if f and f.visible and son_flaque:
		for c in f.get_children():
			if c is Node3D and c.scale.x > 0.3 and Vector2(c.global_position.x, c.global_position.z).distance_to(q) < 0.8 * c.scale.x:
				return son_flaque
	for z in zones_cailloux:
		if son_cailloux and q.distance_to(Vector2(z.x, z.y)) < z.z:
			return son_cailloux
	if son_terre and (sur_le_chemin(q) or _proche(_chemin, q, largeur_chemin)):
		return son_terre
	if son_feuilles:
		var s := get_node_or_null(saisons)
		var r := rayon_feuilles if s and s.saison() >= 2 else rayon_feuilles_toujours
		if _proche(_feuillus, q, r):
			return son_feuilles
	return _son_herbe


## Sur le chemin de terre de la clairiere (qui mene au village) ?
func sur_le_chemin(q: Vector2) -> bool:
	var x0 := _TRACES.chemin_x(-3.0)
	if q.y > -3.0:
		return Vector2(q.x - x0, q.y + 3.0).length() < largeur_chemin
	return q.y > -48.0 and absf(q.x - _TRACES.chemin_x(q.y)) < largeur_chemin


func _proche(points: PackedVector2Array, q: Vector2, r: float) -> bool:
	var r2 := r * r
	for p in points:
		if p.distance_squared_to(q) < r2:
			return true
	return false


## Lit une fois les points des sentiers et les troncs des feuillus.
func _lire_sols() -> void:
	var s := get_node_or_null(sentiers)
	if s:
		for mi in s.find_children("*", "MeshInstance3D", true, false):
			var mesh := (mi as MeshInstance3D).mesh
			if mesh == null:
				continue
			var v: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for i in range(0, v.size() - 1, 2):  # milieu de chaque paire de bords du ruban
				var w: Vector3 = mi.global_transform * ((v[i] + v[i + 1]) * 0.5)
				_chemin.append(Vector2(w.x, w.z))
	var a := get_node_or_null(arbres)
	if a:
		for t in a.get_children():
			if t is Node3D and String(t.name).begins_with("Feuillu"):
				_feuillus.append(Vector2(t.global_position.x, t.global_position.z))
