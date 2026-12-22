extends Node3D
## Pose chaque enfant sur le relief (couche 2) a son chargement, en gardant sa hauteur au-dessus
## du sol : pour les lieux dont le terrain n'est pas plat (tourbiere...).

## Hauteur de depart du rayon au-dessus de chaque enfant.
@export var hauteur_rayon := 30.0


func _ready() -> void:
	_poser.call_deferred()


func _poser() -> void:
	var espace := get_world_3d().direct_space_state
	for c in get_children():
		if not c is Node3D:
			continue
		var n := c as Node3D
		var o := n.global_position
		var r := PhysicsRayQueryParameters3D.create(o + Vector3.UP * hauteur_rayon, o + Vector3.DOWN * hauteur_rayon, 2)
		var i := espace.intersect_ray(r)
		if i:
			n.global_position.y = i.position.y + n.position.y
