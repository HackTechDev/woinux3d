extends Node3D
## Menu vivant : derriere le menu de depart ouvert au lancement, la foret vit a l'heure et a la
## saison reelles (horloge et date de l'ordinateur), et Woinux s'y promene d'un repere a l'autre
## (enfants Marker3D de « Promenade »), la camera tournant doucement autour de lui. En quittant le
## menu, tout revient comme dans la partie : heure, saison, place de Woinux. La saison n'est
## qu'un apercu (Saisons.apercevoir) : le jour ne change pas, et la sauvegarde garde la vraie
## heure et la vraie place (jeu/sauvegarde.gd).

@export var menu: NodePath = ^"../Interface/Menu"
@export var scene: NodePath = ^".."
@export var saisons: NodePath = ^"../Saisons"
@export var heure_reelle := true
@export var saison_reelle := true
@export var vitesse := 1.0
@export var animation := "Marcher"
## Rotation de la camera autour de Woinux, en degres par seconde.
@export var rotation_camera := 4.0

var actif := false
var vrai := {}
var _i := 0
var _couche := 1
@onready var _scene: Node = get_node_or_null(scene)


func _ready() -> void:
	add_to_group("menu_vivant")
	_commencer.call_deferred()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func reperes() -> Array[Vector3]:
	var l: Array[Vector3] = []
	var p := get_node_or_null("Promenade")
	if p:
		for c in p.get_children():
			if c is Node3D:
				l.append(c.global_position)
	return l


## Saison de la date reelle (hemisphere nord) : 0 printemps, 1 ete, 2 automne, 3 hiver.
static func saison_du_mois(mois: int) -> int:
	return [3, 3, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3][clampi(mois, 1, 12) - 1]


func _commencer() -> void:
	for k in 2:  # le menu s'ouvre lui aussi apres son _ready
		await get_tree().process_frame
	var m := get_node_or_null(menu) as CanvasItem
	if m == null or not m.visible or _scene == null or reperes().is_empty() or _scene.pilote != null:
		return
	var p := _partie()
	var j: CharacterBody3D = _scene.joueur
	vrai = {"heure": p.heure, "position": j.position, "lacet": j.rotation.y, "camera": _scene.camera_angle}
	actif = true
	m.visibility_changed.connect(_menu_change)
	var maintenant := Time.get_datetime_dict_from_system()
	if heure_reelle:
		p.heure = maintenant["hour"] + maintenant["minute"] / 60.0
	var s := get_node_or_null(saisons)
	if saison_reelle and s and s.has_method("apercevoir"):
		s.apercevoir(saison_du_mois(maintenant["month"]))
	# il se promene sans rien ramasser ni declencher : invisible pour les zones
	_couche = j.collision_layer
	j.collision_layer = 0
	var r := reperes()
	j.global_position = r[0] + Vector3.UP * 0.5
	_i = 1 % r.size()
	_scene.pilote = self
	_scene.geste = &"Promenade"
	_scene._jouer(animation)


func _menu_change() -> void:
	var m := get_node_or_null(menu) as CanvasItem
	if actif and m and not m.visible:
		restaurer()


func restaurer() -> void:
	if not actif:
		return
	actif = false
	var p := _partie()
	var j: CharacterBody3D = _scene.joueur
	p.heure = vrai["heure"]
	var s := get_node_or_null(saisons)
	if s and s.has_method("apercevoir"):
		s.apercevoir(-1)
	j.collision_layer = _couche
	j.position = vrai["position"]
	j.rotation.y = vrai["lacet"]
	j.velocity = Vector3.ZERO
	_scene.camera_angle = vrai["camera"]
	if _scene.pilote == self:
		_scene.pilote = null
		_scene.geste = ""
		_scene.anim.speed_scale = 1.0
		_scene._jouer(_scene.animation_arret)


## Appele par Main a chaque image tant que Woinux se promene.
func piloter(delta: float) -> void:
	var r := reperes()
	var j: CharacterBody3D = _scene.joueur
	var but := r[_i]
	var d := but - j.global_position
	d.y = 0.0
	if d.length() < 0.6:
		_i = (_i + 1) % r.size()
		return
	var cap := atan2(d.x, d.z)
	j.rotation.y = lerp_angle(j.rotation.y, cap, minf(1.0, 2.5 * delta))
	var devant := Vector3(sin(j.rotation.y), 0, cos(j.rotation.y))
	j.velocity = Vector3(devant.x * vitesse, j.velocity.y - 9.8 * delta, devant.z * vitesse)
	if j.is_on_floor():
		j.velocity.y = minf(j.velocity.y, 0.0)
	j.move_and_slide()
	if _scene.anim.current_animation != animation:
		_scene._jouer(animation)
	_scene.anim.speed_scale = vitesse / maxf(_scene.vitesse_animation, 0.01)
	_scene.camera_angle += deg_to_rad(rotation_camera) * delta
