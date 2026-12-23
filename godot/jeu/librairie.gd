extends Control
## Librairie de Tux, au village (Tux : jeu/tux_libraire.gd) : on emprunte librement les livres ; lire un
## livre la premiere fois donne une copie de sa carte. En face, le marchand de licences vend des
## objets qu'on n'a pas le droit de preter : essayer de les preter a la librairie est refuse.

@export var livres: Array[Livre] = []
@export var collection: NodePath = ^"../../Cartes"
@export var main: NodePath = ^"../.."
## Objets sous licence (Partie.objets) et ce que Tux repond quand on veut les preter.
@export var sous_licence: PackedStringArray = ["livre sous licence", "musique sous licence"]
@export_multiline var refus := "Tux regarde l'étiquette : « Sous licence : prêt interdit. » Dommage ! Ce que tu as acheté au marchand, tu n'as pas le droit de le partager, même avec la bibliothèque. Les livres d'ici, eux, sont libres : emprunte, recopie, fais-les lire à tes amis !"
@export var bouton_preter := "Prêter « %s » à la bibliothèque"
@export var copie := "Tux te laisse une copie de la carte « %s » : la copier ne prive personne !"
@export var titre_refus := "Sous licence"

var _bloquees_avant := false


func _ready() -> void:
	visible = false
	var f := find_child("Fermer") as Button
	if f:
		f.pressed.connect(fermer)


func ouvrir() -> void:
	var m := get_node_or_null(main)
	visible = true
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	_remplir()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _remplir() -> void:
	var l := find_child("Liste") as VBoxContainer
	for n in l.get_children():
		l.remove_child(n)
		n.queue_free()
	var p := _partie()
	for livre in livres:
		var b := Button.new()
		b.text = tr(livre.titre) + ("  ✓" if p.ramasses.has(cle(livre)) else "")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_color_override(&"font_color", livre.couleur.lightened(0.45))
		b.pressed.connect(lire.bind(livre))
		l.add_child(b)
	for o in sous_licence:
		if p.objets.has(o):
			var b := Button.new()
			b.text = tr(bouton_preter) % tr(o)
			b.pressed.connect(preter.bind(o))
			l.add_child(b)
	if l.get_child_count() > 0:
		(l.get_child(0) as Button).grab_focus.call_deferred()
	if not livres.is_empty():
		_montrer(livres[0].titre, livres[0].texte)


func cle(livre: Livre) -> String:
	return "livre:" + livre.resource_path.get_file().get_basename()


func _montrer(titre: String, texte: String) -> void:
	(find_child("TitreLivre") as Label).text = tr(titre)
	(find_child("Texte") as Label).text = tr(texte)


## Emprunte un livre (toujours possible) : sa lecture, et une copie de sa carte la premiere fois.
func lire(livre: Livre) -> void:
	_montrer(livre.titre, livre.texte)
	var p := _partie()
	if p.ramasses.has(cle(livre)):
		return
	p.ramasses.append(cle(livre))
	p.decouvrir("livre_" + cle(livre).get_slice(":", 1), livre.titre, livre.texte)
	var c := get_node_or_null(collection)
	if c and livre.carte and not c.possede(livre.carte):
		c.donner(livre.carte)
		p.annoncer(tr(copie) % tr(livre.carte.titre))
	_remplir.call_deferred()
	_montrer.call_deferred(livre.titre, livre.texte)


## Essaie de preter un objet sous licence : refuse.
func preter(objet: String) -> void:
	_montrer(titre_refus, refus)
	_partie().decouvrir("sous_licence", titre_refus, refus)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		fermer()
		get_viewport().set_input_as_handled()
