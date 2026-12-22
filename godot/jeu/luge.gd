extends "res://jeu/glissade.gd"
## Luge : comme la glissade (jeu/glissade.gd), mais assis sur une luge (noeud « traineau », montre
## pendant la descente) et seulement depuis le depart de la piste (jeu/piste_luge.gd) ; la neige de
## l'hiver la fait filer. Q et D pour se diriger, S pour freiner et descendre de la luge.

## Luge montree sous Woinux pendant la descente.
@export var traineau: NodePath = ^"../Traineau"
@export var saisons: NodePath = ^"../../Saisons"


func _ready() -> void:
	add_to_group("luge")
	_montrer(false)


func _unhandled_input(_event: InputEvent) -> void:
	pass  # pas de touche : on part du depart de la piste


func sur_la_neige() -> bool:
	var s := get_node_or_null(saisons)
	return super() or (s != null and s.saison() == 3)


## Part en luge dans la direction donnee (vers le bas de la piste).
func partir(direction: Vector3) -> void:
	if scene.pilote:
		return
	scene._finir_interaction()
	corps.rotation.y = atan2(direction.x, direction.z)
	commencer()
	_montrer(true)


func finir() -> void:
	super()
	_montrer(false)


func _montrer(oui: bool) -> void:
	var t := get_node_or_null(traineau) as Node3D
	if t:
		t.visible = oui
