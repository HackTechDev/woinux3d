extends Control
## Menu de la garde-robe (touche garde_robe) : Woinux porte une des tenues gagnees, ou aucune,
## et un chapeau, ou aucun. Les listes viennent du noeud GardeRobe ; une tenue pas encore
## gagnee apparait grisee. Le jeu ne repond plus aux commandes tant que le menu est ouvert.

@export var garde_robe: NodePath = ^"../../Joueur/GardeRobe"
@export var main: NodePath = ^"../.."
@export var sans_tenue := "Sans tenue"
@export var sans_chapeau := "Sans chapeau"

@onready var _tenues: VBoxContainer = $Panneau/Contenu/Colonnes/Tenues/Liste
@onready var _chapeaux: VBoxContainer = $Panneau/Contenu/Colonnes/Chapeaux/Liste


func _ready() -> void:
	visible = false
	$Panneau/Contenu/Fermer.pressed.connect(fermer)
	Partie.change.connect(func(): if visible: _remplir())


func ouvert() -> bool:
	return visible


func ouvrir() -> void:
	var m := get_node_or_null(main)
	if m and m.has_method("disponible") and not m.disponible():
		return
	visible = true
	if m:
		m.commandes_bloquees = true
	_remplir()
	var premier := _tenues.get_child(0) as Button if _tenues.get_child_count() else null
	if premier:
		premier.grab_focus()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("garde_robe"):
		if visible:
			fermer()
		else:
			ouvrir()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed("ui_cancel"):
		fermer()
		get_viewport().set_input_as_handled()


func _remplir() -> void:
	var g := get_node_or_null(garde_robe)
	if not g:
		return
	var focus := get_viewport().gui_get_focus_owner()
	var garder := focus.name if focus and is_ancestor_of(focus) else &""
	for l in [_tenues, _chapeaux]:
		for c in l.get_children():
			l.remove_child(c)
			c.queue_free()
	_bouton(_tenues, "", sans_tenue, Partie.tenue == "", true, func(): Partie.porter(""))
	for t in g.tenues:
		var gagnee: bool = t in Partie.tenues_gagnees
		var texte: String = t if gagnee else "%s  (à trouver)" % t
		_bouton(_tenues, t, texte, Partie.tenue == t, gagnee, func(): Partie.porter(t))
	_bouton(_chapeaux, "", sans_chapeau, Partie.chapeau == "", true, func(): Partie.coiffer(""))
	for c in g.chapeaux:
		var permis: bool = g.chapeau_permis(c) if g.has_method("chapeau_permis") else true
		_bouton(_chapeaux, c, c if permis else "%s  (au troc)" % c, Partie.chapeau == c, permis, func(): Partie.coiffer(c))
	if garder != &"":
		var b := find_child(garder, true, false) as Control
		if b:
			b.grab_focus()


func _bouton(liste: Node, cle: String, texte: String, porte: bool, permis: bool, choisir: Callable) -> void:
	var b := Button.new()
	b.name = ("Choix_" + cle.validate_node_name()) if cle != "" else "Aucun"
	b.text = ("✓ " if porte else "    ") + texte
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not permis
	b.toggle_mode = true
	b.button_pressed = porte
	b.pressed.connect(choisir)
	liste.add_child(b)
