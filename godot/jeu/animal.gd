class_name Animal
extends Node3D
## Base des animaux de la clairiere : hauteur du sol et distance a Woinux.

## Woinux (noeud Joueur de la scene principale) ; trouve tout seul s'il est vide.
@export var joueur: NodePath

var _joueur: Node3D


func _ready() -> void:
	add_to_group("regardable")
	_joueur = get_node_or_null(joueur)
	if not _joueur:
		_joueur = get_tree().current_scene.get_node_or_null("Joueur") if get_tree().current_scene else null
	if not _joueur:
		_joueur = get_tree().root.find_child("Joueur", true, false)


## Hauteur du sol sous (x, z), d'apres le relief (couche de collision 2).
func sol(x: float, z: float, defaut := 0.0) -> float:
	var r := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -60, z), 2)
	var i := get_world_3d().direct_space_state.intersect_ray(r)
	return i.position.y if i else defaut


func distance_joueur() -> float:
	if not _joueur:
		return INF
	return Vector2(_joueur.global_position.x - global_position.x, _joueur.global_position.z - global_position.z).length()


## Tourne doucement vers une direction horizontale.
func tourner_vers(dir: Vector3, k: float) -> void:
	if Vector2(dir.x, dir.z).length() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clampf(k, 0.0, 1.0))
