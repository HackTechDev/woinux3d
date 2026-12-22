extends Node
## Reactions de Woinux a ce qui l'entoure, quand il est libre : il sursaute quand un oiseau
## s'envole tout pres, rit quand un papillon se pose sur son groin, et frissonne sous la neige.

@export var scene: NodePath = ^"../.."
@export var meteo: NodePath = ^"../../Meteo"
@export var tete: NodePath = ^"../Woinux/Squelette/Skeleton3D/tete"
@export var voix: NodePath = ^"../Voix"
@export var animation_sursaut := "Sursauter"
@export var animation_rire := "Rire"
@export var animation_frisson := "Frissonner"
## Distance d'un oiseau qui le fait sursauter ; secondes minimales entre deux reactions.
@export var distance_sursaut := 4.0
@export var repos := 6.0
@export_group("Papillon")
## Secondes d'immobilite avant qu'un papillon vienne se poser, distance ou il le cherche,
## point du groin (dans le repere de la tete) et duree de la pose.
@export var immobile_papillon := 6.0
@export var distance_papillon := 8.0
@export var point_groin := Vector3(0, 0.42, 0.56)
@export var duree_pose := 3.0
@export_group("Frissons")
## Secondes entre deux frissons sous la neige (au hasard entre les deux).
@export var frisson_min := 18.0
@export var frisson_max := 35.0

var _repos := 0.0
var _immobile := 0.0
var _frisson := 20.0
var _papillon: Node3D


func _ready() -> void:
	_brancher.call_deferred()


func _brancher() -> void:
	for o in get_tree().get_nodes_in_group("oiseau"):
		if o.has_signal("envole") and not o.envole.is_connected(_oiseau):
			o.envole.connect(_oiseau.bind(o))


func _main() -> Node:
	return get_node_or_null(scene)


func _reagir(nom: String) -> bool:
	var m := _main()
	# seulement en promenade libre : pas pendant l'enchainement ni le Spectacle
	if m == null or _repos > 0.0 or not m.disponible() or m.endormi() or m.mode != m.Mode.LIBRE:
		return false
	if m.faire_geste(nom):
		_repos = repos
		return true
	return false


func _oiseau(o: Node3D) -> void:
	var m := _main()
	if m and o.global_position.distance_to(m.joueur.global_position) < distance_sursaut:
		_reagir(animation_sursaut)


func _process(delta: float) -> void:
	_repos = maxf(0.0, _repos - delta)
	var m := _main()
	if m == null:
		return
	var j: CharacterBody3D = m.joueur
	var calme: bool = m.disponible() and m.geste == "" and Vector2(j.velocity.x, j.velocity.z).length() < 0.05
	_immobile = _immobile + delta if calme else 0.0
	# un papillon vient se poser sur le groin
	if _immobile > immobile_papillon and _papillon == null and _repos <= 0.0:
		var t := get_node_or_null(tete) as Node3D
		var p := _papillon_proche(j.global_position)
		if t and p:
			_papillon = p
			p.poser_sur(t, point_groin, duree_pose)
			p.pose.connect(_papillon_pose, CONNECT_ONE_SHOT)
	if _papillon and (not is_instance_valid(_papillon) or _papillon.perche == null):
		_papillon = null
		_immobile = 0.0
	# frissons sous la neige
	var mt := get_node_or_null(meteo)
	if mt and mt.temps == 3 and mt.neige > 0.3:
		_frisson -= delta
		if _frisson <= 0.0 and _reagir(animation_frisson):
			_frisson = randf_range(frisson_min, frisson_max)
	else:
		_frisson = randf_range(3.0, 8.0)


func _papillon_pose() -> void:
	if _reagir(animation_rire):
		var v := get_node_or_null(voix)
		if v and v.has_method("dire"):
			v.dire("content", true)


func _papillon_proche(p: Vector3) -> Node3D:
	var meilleur: Node3D = null
	var d := distance_papillon
	for a in get_tree().get_nodes_in_group("regardable"):
		if a.has_method("poser_sur") and a.perche == null and a.global_position.distance_to(p) < d:
			d = a.global_position.distance_to(p)
			meilleur = a
	return meilleur
