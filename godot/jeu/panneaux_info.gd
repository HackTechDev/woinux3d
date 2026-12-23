extends Node3D
## Panneaux d'information des sentiers (enfants : jeu/panneau_info.gd). Lire un panneau montre son
## texte et ajoute une page au journal ; les lire tous donne la carte speciale.

## Emis a chaque lecture d'un panneau (deja lu ou non).
signal lu(panneau: Node)

@export var dialogue: NodePath = ^"../Interface/Dialogue"
@export var collection: NodePath = ^"../Cartes"
@export var carte: CarteInfo
@export var progression := "Panneaux lus : %d/%d"


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func panneaux() -> Array[Node]:
	var l: Array[Node] = []
	for c in get_children():
		if c.has_method("cle"):
			l.append(c)
	return l


func lus() -> int:
	var p := _partie()
	return panneaux().filter(func(x): return p.ramasses.has(x.cle())).size()


func lire(pa: Node) -> void:
	var d := get_node_or_null(dialogue)
	if d and d.has_method("dire"):
		d.dire(tr(pa.titre), tr(pa.texte), pa)
	lu.emit(pa)
	var p := _partie()
	if p.ramasses.has(pa.cle()):
		return
	p.ramasses.append(pa.cle())
	p.decouvrir("panneau_" + String(pa.name), pa.titre, pa.texte)
	p.annoncer(tr(progression) % [lus(), panneaux().size()])
	if lus() == panneaux().size():
		var c := get_node_or_null(collection)
		if c and carte:
			c.donner(carte)
