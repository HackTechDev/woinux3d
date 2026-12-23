extends Node3D
## Table de jeu du village : avec E (son Interaction), Woinux s'assoit pour une bataille de cartes
## contre un des adversaires, tire au hasard.

@export var adversaires: PackedStringArray = ["Gaston", "Mirabelle", "Barnabé", "Tux"]
## Menu de la bataille (interface/bataille.tscn).
@export var menu: NodePath


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): ouvrir())
	_poser.call_deferred()


## Pose la table sur le relief (couche 2).
func _poser() -> void:
	var r := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(r)
	if i:
		global_position.y = i.position.y


func ouvrir() -> void:
	var m := get_node_or_null(menu)
	if m and m.has_method("ouvrir") and not adversaires.is_empty():
		m.ouvrir(adversaires[randi() % adversaires.size()])
