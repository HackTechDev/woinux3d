extends Control
## Fenetre de question : un titre (qui pose la question), la question, un bouton par reponse ;
## puis « Bonne réponse ! » ou non, avec l'explication, et Continuer. Signal repondu a la fin.

signal repondu(juste: bool)

@export var main: NodePath = ^"../.."
@export var texte_juste := "Bonne réponse !"
@export var texte_faux := "Pas tout à fait…"
@export var couleur_juste := Color(0.5, 0.9, 0.45)
@export var couleur_faux := Color(1.0, 0.6, 0.45)

var question: Question
var juste := false
var _bloquees_avant := false
var _repondue := false


func _ready() -> void:
	visible = false
	var c := find_child("Continuer") as Button
	if c:
		c.pressed.connect(_continuer)


func poser(q: Question, titre := "") -> void:
	question = q
	_repondue = false
	var m := get_node_or_null(main)
	if not visible and m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	visible = true
	(find_child("Titre") as Label).text = tr(titre)
	(find_child("Texte") as Label).text = tr(q.texte)
	var res := find_child("Resultat") as Label
	res.visible = false
	(find_child("Explication") as Label).visible = false
	(find_child("Continuer") as Button).visible = false
	var l := find_child("Reponses") as Container
	for n in l.get_children():
		l.remove_child(n)
		n.queue_free()
	for i in q.reponses.size():
		var b := Button.new()
		b.text = tr(q.reponses[i])
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.x = 420
		b.pressed.connect(repondre.bind(i))
		l.add_child(b)
	if l.get_child_count() > 0:
		(l.get_child(0) as Button).grab_focus.call_deferred()


func repondre(i: int) -> void:
	if _repondue or question == null:
		return
	_repondue = true
	juste = i == question.bonne
	var l := find_child("Reponses") as Container
	for k in l.get_child_count():
		var b := l.get_child(k) as Button
		b.disabled = true
		if k == question.bonne:
			b.modulate = couleur_juste
		elif k == i:
			b.modulate = couleur_faux
	var res := find_child("Resultat") as Label
	res.text = tr(texte_juste) if juste else tr(texte_faux)
	res.add_theme_color_override(&"font_color", couleur_juste if juste else couleur_faux)
	res.visible = true
	var e := find_child("Explication") as Label
	e.text = tr(question.explication)
	e.visible = question.explication != ""
	var c := find_child("Continuer") as Button
	c.visible = true
	c.grab_focus.call_deferred()


func _continuer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant
	repondu.emit(juste)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		if _repondue:
			_continuer()
		else:
			visible = false
			var m := get_node_or_null(main)
			if m:
				m.commandes_bloquees = _bloquees_avant
		get_viewport().set_input_as_handled()
