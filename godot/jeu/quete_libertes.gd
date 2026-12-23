extends Node3D
## Quete des quatre libertes : ses enfants sont les gardiens (jeu/gardien.gd). Chacun pose son
## enigme ; quand les quatre sont resolues, Woinux gagne la carte speciale et une page du journal.

@export var fenetre: NodePath = ^"../Interface/Question"
@export var collection: NodePath = ^"../Cartes"
@export var carte: CarteInfo
@export var deja := "Tu connais déjà cette liberté. Il reste %d gardien(s) à trouver dans la forêt."
@export var annonce_liberte := "Liberté %d comprise ! (%d/4)"
@export var titre_fin := "Les quatre libertés"
@export_multiline var texte_fin := "Un logiciel est libre quand chacun peut l'utiliser (liberté 0), l'étudier (liberté 1), le partager (liberté 2) et le modifier pour partager ses améliorations (liberté 3)."

var _gardien: Node


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func gardiens() -> Array[Node]:
	var l: Array[Node] = []
	for g in get_children():
		if g.has_method("valide"):
			l.append(g)
	return l


func validees() -> int:
	var n := 0
	for g in gardiens():
		if g.valide():
			n += 1
	return n


func parler(g: Node) -> void:
	var f := get_node_or_null(fenetre)
	if g.valide():
		_partie().annoncer(tr(deja) % (gardiens().size() - validees()))
		return
	if f == null or g.question == null:
		return
	_gardien = g
	if not f.repondu.is_connected(_repondu):
		f.repondu.connect(_repondu)
	f.poser(g.question, g.nom)


func _repondu(juste: bool) -> void:
	var g := _gardien
	_gardien = null
	if g == null or not juste or g.valide():
		return
	var p := _partie()
	p.ramasses.append(g.cle())
	p.change.emit()
	p.annoncer(tr(annonce_liberte) % [g.liberte, validees()])
	p.decouvrir("liberte_%d" % g.liberte, g.nom, g.question.explication)
	if validees() == gardiens().size():
		p.decouvrir("quatre_libertes", titre_fin, texte_fin)
		var c := get_node_or_null(collection)
		if c and carte:
			c.donner(carte)
