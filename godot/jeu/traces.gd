extends Node3D
## Empreintes des sabots de Woinux : il en laisse dans la boue du chemin, au bord de la mare et
## du ruisseau, partout dans la neige, et sur le sol detrempe apres la pluie. Elles s'effacent
## peu a peu. Chaque empreinte est une copie de la scene « empreinte » (un Decal).

@export var empreinte: PackedScene = preload("res://jeu/objets/empreinte.tscn")
@export var joueur: NodePath = ^"../Joueur"
@export var meteo: NodePath = ^"../Meteo"
## Distance entre deux empreintes, et ecart de chaque pied au milieu.
@export var pas := 0.42
@export var ecart := 0.13
## Secondes avant qu'une empreinte ait disparu (deux fois moins sous la pluie), et nombre maximum.
@export var duree := 45.0
@export var nombre_max := 150
@export var couleur_boue := Color(0.22, 0.15, 0.09, 0.85)
@export var couleur_neige := Color(0.55, 0.6, 0.7, 0.8)
@export var couleur_sol_mouille := Color(0.25, 0.18, 0.1, 0.5)

@export_group("Zones boueuses")
## Demi-largeur boueuse du chemin de la clairiere (meme trace que dans outils/generer_decor.gd).
@export var largeur_chemin := 0.75
@export var centre_mare := Vector2(5.0, -3.5)
@export var rayon_mare := 1.8
## Largeur de la berge boueuse autour de la mare et le long du ruisseau.
@export var berge := 0.9
## Ruisseau (meme trace que dans outils/generer_lieux.gd) : centre et demi-largeur de l'eau.
@export var ruisseau := Vector2(3.0, 43.0)
@export var largeur_ruisseau := 1.5
## Au-dela de cette humidite (0 a 1), tout le sol garde les empreintes.
@export var sol_detrempe := 0.6

## Calque de rendu ou Woinux est mis, pour que les empreintes ne se posent pas sur lui.
@export_range(1, 20) var calque_woinux := 2

var _distance := 0.0
var _gauche := false
var _dernier := Vector3.INF


func _ready() -> void:
	var j := get_node_or_null(joueur)
	if j:
		for v in j.find_children("*", "VisualInstance3D", true, false):
			(v as VisualInstance3D).layers = 1 << (calque_woinux - 1)


static func chemin_x(z: float) -> float:
	return 2.4 * sin(-z * 0.13) + 0.6 * sin(-z * 0.37)


## Couleur de l'empreinte laissee en (x, z), ou transparent si le sol n'en garde pas.
func sol(p: Vector3) -> Color:
	var m := get_node_or_null(meteo)
	if m and m.neige > 0.3:
		return couleur_neige
	var d_chemin := Vector2(p.x - chemin_x(-3.0), p.z + 3.0).length() if p.z > -3.0 else absf(p.x - chemin_x(p.z))
	var d_mare := Vector2(p.x, p.z).distance_to(centre_mare) - rayon_mare
	var d_ruisseau := absf(p.z - (ruisseau.y + 2.5 * sin((p.x - ruisseau.x) * 0.09))) - largeur_ruisseau
	if d_chemin < largeur_chemin or (d_mare > -0.1 and d_mare < berge) or (d_ruisseau > -0.1 and d_ruisseau < berge):
		return couleur_boue
	if m and m.humidite > sol_detrempe:
		return couleur_sol_mouille
	return Color.TRANSPARENT


func _physics_process(delta: float) -> void:
	var j := get_node_or_null(joueur) as CharacterBody3D
	var pluie := 1.0
	var m := get_node_or_null(meteo)
	if m and m.temps == 1:
		pluie = 2.0
	for e in get_children():
		var age: float = e.get_meta("age", 0.0) + delta * pluie
		e.set_meta("age", age)
		var c: Color = e.get_meta("couleur", Color.WHITE)
		c.a *= clampf((duree - age) / (duree * 0.4), 0.0, 1.0)
		(e as Decal).modulate = c
		if age > duree:
			e.queue_free()
	if not j:
		return
	if not j.is_on_floor() or _dernier == Vector3.INF:
		_dernier = j.global_position
		return
	_distance += Vector2(j.global_position.x - _dernier.x, j.global_position.z - _dernier.z).length()
	_dernier = j.global_position
	if _distance < pas:
		return
	_distance = 0.0
	_gauche = not _gauche
	var cote := j.global_transform.basis.x.normalized() * (ecart if _gauche else -ecart)
	var p := j.global_position + cote
	var c := sol(p)
	if c.a <= 0.0:
		return
	var e: Decal = empreinte.instantiate()
	e.set_meta("couleur", c)
	e.modulate = c
	e.cull_mask = e.cull_mask & ~(1 << (calque_woinux - 1))
	add_child(e)
	e.global_position = p + Vector3.UP * 0.05
	e.rotation.y = j.rotation.y + PI
	while get_child_count() > nombre_max:
		var vieux := get_child(0)
		remove_child(vieux)
		vieux.queue_free()
