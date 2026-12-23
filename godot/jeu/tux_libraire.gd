extends Node3D
## Tux le manchot, libraire du village : il se dandine sur place ; avec E (son Interaction),
## Woinux ouvre sa librairie (interface/librairie.tscn).

@export var menu: NodePath
@export var amplitude := 0.08
@export var cadence := 2.2

var _t := 0.0


func _ready() -> void:
	add_to_group("regardable")
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): ouvrir())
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


func _process(delta: float) -> void:
	_t += delta
	var c := get_node_or_null("Manchot") as Node3D
	if c:
		c.rotation.z = sin(_t * cadence) * amplitude
		c.position.y = absf(sin(_t * cadence)) * 0.03
