extends Control
## Panneau d'une lettre (jeu/boite_lettres.gd) : expediteur, titre et texte, sur papier.

@export var main: NodePath = ^"../.."
@export var texte_de := "De : %s"
@export var sortes: Dictionary[String, String] = {"invitation": "Invitation", "remerciement": "Remerciement", "indice": "Indice"}

var _bloquees_avant := false


func _ready() -> void:
	visible = false
	var f := find_child("Fermer") as Button
	if f:
		f.pressed.connect(fermer)


func montrer(x: Lettre) -> void:
	(find_child("De") as Label).text = tr(texte_de) % x.expediteur
	(find_child("Sorte") as Label).text = tr(sortes.get(x.sorte, ""))
	(find_child("Titre") as Label).text = tr(x.titre)
	(find_child("Texte") as Label).text = tr(x.texte)
	visible = true
	var m := get_node_or_null(main)
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	(find_child("Fermer") as Button).grab_focus()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")):
		fermer()
		get_viewport().set_input_as_handled()
