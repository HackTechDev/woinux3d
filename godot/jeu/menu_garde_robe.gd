extends Control
## Menu de la garde-robe (touche garde_robe) : Woinux porte une des tenues gagnees, ou aucune,
## et un chapeau, ou aucun. Les listes viennent du noeud GardeRobe ; une tenue pas encore
## gagnee apparait grisee. Le jeu ne repond plus aux commandes tant que le menu est ouvert.

@export var garde_robe: NodePath = ^"../../Joueur/GardeRobe"
@export var main: NodePath = ^"../.."
@export var sans_tenue := "Sans tenue"
@export var sans_chapeau := "Sans chapeau"
## Noeud du pelage (palettes de couleurs), et parties du corps a teindre, avec leur nom affiche.
@export var pelage: NodePath = ^"../../Joueur/Pelage"
@export var parties_teintes: Dictionary[String, String] = {"pelage": "Pelage", "groin": "Groin", "defenses": "Défenses"}

@onready var _tenues: VBoxContainer = $Panneau/Contenu/Defilement/Colonnes/Tenues/Liste
@onready var _chapeaux: VBoxContainer = $Panneau/Contenu/Defilement/Colonnes/Chapeaux/Liste
@onready var _couleurs: GridContainer = $Panneau/Contenu/Defilement/Colonnes/Couleurs/Grille


func _ready() -> void:
	visible = false
	$Panneau/Contenu/Fermer.pressed.connect(fermer)
	$Panneau/Contenu/MesTenues.pressed.connect(_mes_tenues)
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


## Ouvre le dossier des tenues des joueurs et les recharge (pour voir tout de suite un ajout).
func _mes_tenues() -> void:
	var g := get_node_or_null(garde_robe)
	if g == null or g.dossier == "":
		return
	g.charger_ajoutees()
	_remplir()
	var chemin := ProjectSettings.globalize_path(g.dossier)
	OS.shell_open(chemin)
	Partie.annoncer(tr("%d tenue(s) ajoutée(s), dans %s") % [g.ajoutees.size(), chemin])


func _remplir() -> void:
	var g := get_node_or_null(garde_robe)
	if not g:
		return
	var focus := get_viewport().gui_get_focus_owner()
	var garder := focus.name if focus and is_ancestor_of(focus) else &""
	for l in [_tenues, _chapeaux, _couleurs]:
		for c in l.get_children():
			l.remove_child(c)
			c.queue_free()
	_bouton(_tenues, "", sans_tenue, Partie.tenue == "", true, func(): Partie.porter(""))
	for t in g.tenues:
		var gagnee: bool = g.tenue_permise(t) if g.has_method("tenue_permise") else t in Partie.tenues_gagnees
		var texte: String = tr(t) if gagnee else (tr("%s  (%s)") % [tr(t), tr(g.indices[t])] if t in g.indices else tr("%s  (à trouver)") % tr(t))
		_bouton(_tenues, t, texte, Partie.tenue == t, gagnee, func(): Partie.porter(t))
	_bouton(_chapeaux, "", sans_chapeau, Partie.chapeau == "", true, func(): Partie.coiffer(""))
	for c in g.chapeaux:
		var permis: bool = g.chapeau_permis(c) if g.has_method("chapeau_permis") else true
		var indice: String = tr("%s  (%s)") % [tr(c), tr(g.indices[c])] if c in g.indices else tr("%s  (au troc)") % tr(c)
		_bouton(_chapeaux, c, tr(c) if permis else indice, Partie.chapeau == c, permis, func(): Partie.coiffer(c))
	var pe := get_node_or_null(pelage)
	if pe:
		for pc in parties_teintes:
			var titre := Label.new()
			titre.text = tr(parties_teintes[pc])
			_couleurs.add_child(titre)
			var ligne := HBoxContainer.new()
			ligne.add_theme_constant_override("separation", 6)
			_couleurs.add_child(ligne)
			var choisie: String = pe.couleur_choisie(pc)
			var pal: Dictionary = pe.palette(pc)
			for nom in pal:
				ligne.add_child(_pastille(pc, nom, pal[nom], nom == choisie))
	if garder != &"":
		var b := find_child(garder, true, false) as Control
		if b:
			b.grab_focus()


## Bouton rond de couleur ; la couleur portee est entouree.
func _pastille(pc: String, nom: String, c: Color, choisie: bool) -> Button:
	var b := Button.new()
	b.name = "Couleur_%s_%s" % [pc, nom.validate_node_name()]
	b.tooltip_text = nom
	b.custom_minimum_size = Vector2(30, 30)
	b.toggle_mode = true
	b.button_pressed = choisie
	for etat in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		var s := StyleBoxFlat.new()
		s.bg_color = c
		s.set_corner_radius_all(15)
		var bord := 3 if choisie or etat in ["hover", "focus", "hover_pressed"] else 1
		s.set_border_width_all(bord)
		s.border_color = Color(1, 0.85, 0.4) if choisie else (Color.WHITE if bord > 1 else Color(0, 0, 0, 0.5))
		b.add_theme_stylebox_override(etat, s)
	b.pressed.connect(func(): Partie.teindre(pc, nom))
	return b


func _bouton(liste: Node, cle: String, texte: String, porte: bool, permis: bool, choisir: Callable) -> void:
	var b := Button.new()
	b.name = ("Choix_" + cle.validate_node_name()) if cle != "" else "Aucun"
	b.text = ("✓ " if porte else "    ") + tr(texte)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not permis
	b.toggle_mode = true
	b.button_pressed = porte
	b.pressed.connect(choisir)
	liste.add_child(b)
