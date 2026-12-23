extends Node3D
## Vieil ordinateur (a cote de la cabane) : avec E (son Interaction), Woinux ouvre son terminal.

## Terminal (interface/terminal.tscn).
@export var menu: NodePath
## Se pose sur le relief au demarrage.
@export var poser := true


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): ouvrir())
	if poser:
		_poser.call_deferred()


func ouvrir() -> void:
	var m := get_node_or_null(menu)
	if m and m.has_method("ouvrir"):
		m.ouvrir()


func _poser() -> void:
	var r := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(r)
	if i:
		global_position.y = i.position.y
