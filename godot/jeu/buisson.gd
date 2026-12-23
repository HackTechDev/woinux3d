extends Node3D
## Buisson ou se cacher (cache-cache inverse) : Woinux est cache tant qu'il est dans sa zone
## « Cachette ». Le buisson frissonne quand quelqu'un bouge dedans.

@export var poser := true
var _dedans: Array[Node3D] = []
var _t := 0.0
var _frisson := 0.0


func _ready() -> void:
	var z := get_node_or_null("Cachette") as Area3D
	if z:
		z.body_entered.connect(func(b): if b is CharacterBody3D: _dedans.append(b))
		z.body_exited.connect(func(b): _dedans.erase(b))
	if poser:
		_poser.call_deferred()


func _poser() -> void:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(q)
	if i:
		global_position.y = i.position.y


func contient(corps: Node3D) -> bool:
	return _dedans.has(corps)


func _process(delta: float) -> void:
	_t += delta
	for b in _dedans:
		if b is CharacterBody3D and Vector2(b.velocity.x, b.velocity.z).length() > 0.2:
			_frisson = 1.0
	_frisson = maxf(0.0, _frisson - delta * 2.0)
	var f := get_node_or_null("Feuillage") as Node3D
	if f:
		f.rotation.z = sin(_t * 30.0) * 0.06 * _frisson
