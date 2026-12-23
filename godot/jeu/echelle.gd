@tool
extends Node3D
## Echelle ou Woinux grimpe (Joueur/Mouvements) : face a elle, Z le fait monter, S descendre ;
## en haut, il passe par-dessus. Les montants et barreaux se redessinent selon « hauteur ».
## L'echelle monte selon son axe Y et regarde vers +Z : Woinux grimpe devant elle, tourne vers -Z.

@export var hauteur := 2.95:
	set(v):
		hauteur = v
		_construire()
@export var largeur := 0.7
@export var ecart_barreaux := 0.32
## Distance devant l'echelle a laquelle Woinux grimpe.
@export var recul := 0.45


func _ready() -> void:
	add_to_group("echelles")
	_construire()


## Point de prise au pied (global) et direction vers l'echelle (globale, horizontale).
func pied() -> Vector3:
	return global_transform * Vector3(0, 0, recul)


func vers() -> Vector3:
	var z := -global_basis.z
	z.y = 0.0
	return z.normalized()


func haut() -> float:
	return global_position.y + hauteur


func _construire() -> void:
	if not is_inside_tree():
		return
	for n: NodePath in [^"MontantG", ^"MontantD"]:
		var m := get_node_or_null(n) as MeshInstance3D
		if m:
			m.position = Vector3(largeur * 0.5 * (-1 if n == ^"MontantG" else 1), (hauteur + 0.3) * 0.5, 0)
			if m.mesh is BoxMesh:
				(m.mesh as BoxMesh).size = Vector3(0.08, hauteur + 0.3, 0.08)
	var b := get_node_or_null("Barreaux") as MultiMeshInstance3D
	if b and b.multimesh:
		var nb := maxi(1, int(hauteur / ecart_barreaux))
		b.multimesh.instance_count = nb
		for i in nb:
			b.multimesh.set_instance_transform(i, Transform3D(Basis(), Vector3(0, (i + 0.7) * ecart_barreaux, 0)))
