class_name PieceTenue
extends Ramassable
## Piece d'une tenue a retrouver dans la foret : un paquet a la couleur de la tenue, sous un
## rayon de lumiere visible de loin. Les pieces d'une tenue sont dans le noeud du meme nom de Quetes.

## Tenue (cle de GardeRobe.tenues) et nom affiche de la piece, avec son article.
@export var tenue := "Arch Linux"
@export var libelle := "le t-shirt Arch Linux"
@export var couleur := Color(0.09, 0.58, 0.82)


func _ready() -> void:
	super()
	for n in ["Paquet", "Rayon"]:
		var m := get_node_or_null(n) as MeshInstance3D
		if m and m.mesh and m.mesh.material:
			var mat: StandardMaterial3D = m.mesh.material.duplicate()
			mat.albedo_color = Color(couleur, mat.albedo_color.a)
			mat.emission = couleur
			m.material_override = mat


func _touche(corps: Node3D) -> void:
	if _pris or not corps is CharacterBody3D:
		return
	_pris = true
	Partie.trouver_piece(self, tenue, sorte, libelle)
	var t := create_tween()
	t.tween_property(self, "scale", Vector3.ONE * 0.01, 0.4)
	t.tween_callback(queue_free)
