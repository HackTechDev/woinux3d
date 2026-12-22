class_name Oeuf
extends Area3D
## Oeuf peint de la chasse aux oeufs (jeu/chasse_oeufs.gd) : cache dans l'herbe, il se pose au sol
## (relief, couche 2) et Woinux le prend en passant dessus.

@export var couleur := Color(0.9, 0.4, 0.5)
@export var couleur_motif := Color(1, 0.95, 0.6)


func _ready() -> void:
	add_to_group("regardable")
	body_entered.connect(func(c): if c is CharacterBody3D: get_parent().trouver(self))
	var m := get_node_or_null("Coquille") as MeshInstance3D
	if m:
		var mat := (m.mesh.surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
		mat.albedo_color = couleur
		m.material_override = mat
	var b := get_node_or_null("Coquille/Bande") as MeshInstance3D
	if b:
		var mat2 := (b.mesh.surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
		mat2.albedo_color = couleur_motif
		b.material_override = mat2
	_poser.call_deferred()


func _poser() -> void:
	var r := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(r)
	if i:
		global_position.y = i.position.y
