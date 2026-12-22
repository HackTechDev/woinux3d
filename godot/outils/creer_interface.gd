extends SceneTree
## Cree les menus du jeu, a retoucher ensuite dans l'editeur :
##   interface/theme.tres       le theme commun (panneaux, boutons, textes) ;
##   interface/garde_robe.tscn  la garde-robe (touche G) : tenues gagnees et chapeaux ;
##   interface/menu.tscn        le menu de depart (Jouer, Nouvelle partie, Spectacle, Commandes, Reglages,
##                              Quitter ; Echap).
##
##   godot --headless --path godot -s outils/creer_interface.gd
##
## Attention : le relancer ecrase ces fichiers et donc les retouches faites dans l'editeur.

const D := "res://interface/"
const BOIS := Color(0.24, 0.17, 0.11, 0.92)
const CREME := Color(0.98, 0.94, 0.84)
const OR := Color(0.95, 0.75, 0.3)


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(D)
	var theme := _theme()
	print("theme -> ", ResourceSaver.save(theme, D + "theme.tres"))
	_enregistrer(_garde_robe(load(D + "theme.tres")), "garde_robe.tscn")
	_enregistrer(_menu(load(D + "theme.tres")), "menu.tscn")
	quit()


func _enregistrer(racine: Node, nom: String) -> void:
	_proprietaire(racine, racine)
	var ps := PackedScene.new()
	ps.pack(racine)
	print(nom, " -> ", ResourceSaver.save(ps, D + nom))
	racine.free()


func _proprietaire(n: Node, r: Node) -> void:
	for c in n.get_children():
		c.owner = r
		_proprietaire(c, r)


func _boite(fond: Color, bord := Color.TRANSPARENT, epaisseur := 0, rayon := 10, marge := 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.border_color = bord
	s.set_border_width_all(epaisseur)
	s.set_corner_radius_all(rayon)
	s.set_content_margin_all(marge)
	return s


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 20
	t.set_stylebox("panel", "PanelContainer", _boite(BOIS, OR.darkened(0.3), 3, 16, 20.0))
	t.set_stylebox("normal", "Button", _boite(Color(0.36, 0.26, 0.16), Color.TRANSPARENT, 0, 8, 7.0))
	t.set_stylebox("hover", "Button", _boite(Color(0.46, 0.33, 0.2), OR, 2, 8, 7.0))
	t.set_stylebox("pressed", "Button", _boite(Color(0.55, 0.4, 0.18), OR, 3, 8, 7.0))
	t.set_stylebox("hover_pressed", "Button", _boite(Color(0.6, 0.44, 0.2), OR, 3, 8, 7.0))
	t.set_stylebox("focus", "Button", _boite(Color.TRANSPARENT, CREME, 2, 8, 7.0))
	t.set_stylebox("disabled", "Button", _boite(Color(0.2, 0.15, 0.1, 0.8), Color.TRANSPARENT, 0, 8, 7.0))
	t.set_color("font_color", "Button", CREME)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", OR.lightened(0.3))
	t.set_color("font_hover_pressed_color", "Button", OR.lightened(0.4))
	t.set_color("font_disabled_color", "Button", Color(0.6, 0.55, 0.48))
	t.set_color("font_color", "Label", CREME)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.6))
	t.set_constant("outline_size", "Label", 0)
	# titres : Label avec la variation « Titre »
	t.add_type("Titre")
	t.set_type_variation("Titre", "Label")
	t.set_font_size("font_size", "Titre", 34)
	t.set_color("font_color", "Titre", OR)
	t.add_type("GrandTitre")
	t.set_type_variation("GrandTitre", "Label")
	t.set_font_size("font_size", "GrandTitre", 72)
	t.set_color("font_color", "GrandTitre", OR)
	t.set_color("font_outline_color", "GrandTitre", Color(0.15, 0.08, 0.03))
	t.set_constant("outline_size", "GrandTitre", 10)
	t.add_type("Discret")
	t.set_type_variation("Discret", "Label")
	t.set_font_size("font_size", "Discret", 17)
	t.set_color("font_color", "Discret", Color(0.85, 0.8, 0.7))
	t.set_constant("separation", "VBoxContainer", 8)
	t.set_constant("separation", "HBoxContainer", 24)
	return t


func _label(parent: Node, nom: String, texte: String, variation := "") -> Label:
	var l := Label.new()
	l.name = nom
	l.text = texte
	l.theme_type_variation = variation
	parent.add_child(l)
	return l


## Panneau du menu, sur le cote droit de l'ecran pour laisser voir Woinux.
func _garde_robe(theme: Theme) -> Control:
	var r := Control.new()
	r.name = "GardeRobe"
	r.theme = theme
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_script(load("res://jeu/menu_garde_robe.gd"))
	var p := PanelContainer.new()
	p.name = "Panneau"
	r.add_child(p)
	p.set_anchors_preset(Control.PRESET_RIGHT_WIDE)  # toute la hauteur, a droite
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.offset_left = -24.0
	p.offset_right = -24.0
	p.offset_top = 16.0
	p.offset_bottom = -16.0
	var v := VBoxContainer.new()
	v.name = "Contenu"
	p.add_child(v)
	_label(v, "Titre", "Garde-robe", "Titre")
	var defil := ScrollContainer.new()  # les listes defilent si l'ecran est trop bas
	defil.name = "Defilement"
	defil.size_flags_vertical = Control.SIZE_EXPAND_FILL
	defil.follow_focus = true
	defil.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(defil)
	var h := VBoxContainer.new()  # les listes l'une sous l'autre : panneau etroit, Woinux reste visible
	h.name = "Colonnes"
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defil.add_child(h)
	for c in [["Tenues", "Tenue"], ["Chapeaux", "Chapeau"]]:
		var col := VBoxContainer.new()
		col.name = c[0]
		col.custom_minimum_size.x = 300
		h.add_child(col)
		_label(col, "Entete", c[1], "")
		var liste := VBoxContainer.new()
		liste.name = "Liste"
		col.add_child(liste)
	var cc := VBoxContainer.new()  # pastilles de couleur (pelage, groin, defenses), remplies par le menu
	cc.name = "Couleurs"
	cc.custom_minimum_size.x = 300
	h.add_child(cc)
	_label(cc, "Entete", "Couleurs", "")
	var g := GridContainer.new()
	g.name = "Grille"
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 6)
	cc.add_child(g)
	_label(v, "Indice", "Les tenues se gagnent en trouvant leurs pièces dans la forêt.", "Discret").autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(v.get_node("Indice") as Label).custom_minimum_size.x = 300
	var a := Button.new()
	a.name = "MesTenues"
	a.text = "Mes tenues (dossier)"
	a.tooltip_text = "Ouvre le dossier où ajouter ses tenues (.glb, .gltf, .tscn) et les recharge."
	v.add_child(a)
	var f := Button.new()
	f.name = "Fermer"
	f.text = "Fermer"
	v.add_child(f)
	return r


func _bouton(parent: Node, nom: String, texte: String) -> Button:
	var b := Button.new()
	b.name = nom
	b.text = texte
	parent.add_child(b)
	return b


## Menu de depart : le titre et les choix a gauche, le jeu qui continue derriere ; la liste des
## commandes, cachee, s'ouvre au milieu.
func _menu(theme: Theme) -> Control:
	var r := Control.new()
	r.name = "Menu"
	r.theme = theme
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.set_script(load("res://jeu/menu_depart.gd"))
	var voile := TextureRect.new()  # assombrit le cote gauche, derriere le menu
	voile.name = "Voile"
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.05, 0.03, 0.01, 0.75), Color(0.05, 0.03, 0.01, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(1, 0)
	gt.width = 256
	gt.height = 4
	voile.texture = gt
	voile.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	voile.stretch_mode = TextureRect.STRETCH_SCALE
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(voile)
	voile.anchor_right = 0.6
	voile.anchor_bottom = 1.0
	var v := VBoxContainer.new()
	v.name = "Choix"
	r.add_child(v)
	v.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	v.offset_left = 70.0
	v.offset_right = 70.0
	v.add_theme_constant_override("separation", 14)
	_label(v, "Titre", "Woinux", "GrandTitre")
	_label(v, "SousTitre", "Promenade dans la clairière", "Discret")
	var espace := Control.new()
	espace.name = "Espace"
	espace.custom_minimum_size.y = 20
	v.add_child(espace)
	for b in [["Jouer", "Jouer"], ["Nouvelle", "Nouvelle partie"], ["DeuxJoueurs", "Deux joueurs"], ["Spectacle", "Spectacle"], ["Commandes", "Commandes"], ["Succes", "Succès"], ["Reglages", "Réglages"], ["Quitter", "Quitter"]]:
		_bouton(v, b[0], b[1]).custom_minimum_size.x = 260
	var p := PanelContainer.new()
	p.name = "Commandes"
	p.visible = false
	r.add_child(p)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	var c := VBoxContainer.new()
	c.name = "Contenu"
	p.add_child(c)
	_label(c, "Titre", "Commandes", "Titre")
	var grille := GridContainer.new()
	grille.name = "Liste"
	grille.columns = 4
	grille.add_theme_constant_override("h_separation", 18)
	grille.add_theme_constant_override("v_separation", 4)
	var defil := ScrollContainer.new()  # la liste defile : elle ne tient pas toujours a l'ecran
	defil.name = "Defilement"
	defil.custom_minimum_size.y = 400
	defil.follow_focus = true
	defil.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	c.add_child(defil)
	defil.add_child(grille)
	_label(c, "Note", "Cliquez sur une touche puis appuyez sur la nouvelle (Échap : annuler).\nCelles d'origine sont dans Projet > Paramètres du projet > Contrôles.", "Discret")
	_bouton(c, "Retablir", "Rétablir les touches")
	_bouton(c, "Retour", "Retour")
	_succes(r)
	_reglages(r)
	return r


## Panneau des succes : la liste est remplie par jeu/menu_depart.gd.
func _succes(r: Control) -> void:
	var p := PanelContainer.new()
	p.name = "Succes"
	p.visible = false
	r.add_child(p)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	var c := VBoxContainer.new()
	c.name = "Contenu"
	p.add_child(c)
	_label(c, "Titre", "Succès", "Titre")
	var liste := VBoxContainer.new()
	liste.name = "Liste"
	c.add_child(liste)
	_bouton(c, "Retour", "Retour")


func _reglages(r: Control) -> void:
	var p := PanelContainer.new()
	p.name = "Reglages"
	p.visible = false
	r.add_child(p)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	var c := VBoxContainer.new()
	c.name = "Contenu"
	p.add_child(c)
	_label(c, "Titre", "Réglages", "Titre")
	var g := GridContainer.new()
	g.name = "Grille"
	g.columns = 2
	g.add_theme_constant_override("h_separation", 24)
	g.add_theme_constant_override("v_separation", 14)
	c.add_child(g)
	var curseur := func(nom: String, texte: String, mini: float, maxi: float, pas: float) -> void:
		_label(g, "Texte" + nom, texte)
		var s := HSlider.new()
		s.name = nom
		s.min_value = mini
		s.max_value = maxi
		s.step = pas
		s.custom_minimum_size = Vector2(280, 28)
		s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		g.add_child(s)
	curseur.call("Volume", "Volume", 0.0, 1.0, 0.05)
	curseur.call("Musique", "Musique", 0.0, 1.0, 0.05)
	curseur.call("Ambiance", "Bruits de la forêt", 0.0, 1.0, 0.05)
	_label(g, "TexteQualite", "Qualité de l'image")
	var o := OptionButton.new()
	o.name = "Qualite"
	for q in ["Basse", "Moyenne", "Haute"]:
		o.add_item(q)
	g.add_child(o)
	curseur.call("Sensibilite", "Sensibilité de la caméra", 0.25, 3.0, 0.05)
	_label(g, "TextePleinEcran", "Plein écran")
	var b := CheckButton.new()
	b.name = "PleinEcran"
	g.add_child(b)
	_label(g, "TexteTailleTexte", "Taille du texte")
	var t := OptionButton.new()
	t.name = "TailleTexte"
	for q in ["Normale", "Grande", "Très grande"]:
		t.add_item(q)
	g.add_child(t)
	_label(g, "TexteLangue", "Langue")
	var la := OptionButton.new()
	la.name = "Langue"
	for q in ["Automatique", "Français", "English"]:
		la.add_item(q)
	for i in [1, 2]:  # les noms des langues restent dans leur langue
		la.set_item_auto_translate_mode(i, Node.AUTO_TRANSLATE_MODE_DISABLED)
	g.add_child(la)
	for c2 in [["SousTitres", "Sous-titres des bruits"], ["Daltoniens", "Couleurs pour daltoniens"]]:
		_label(g, "Texte" + c2[0], c2[1])
		var cb := CheckButton.new()
		cb.name = c2[0]
		g.add_child(cb)
	_label(c, "Note", "Les réglages sont gardés pour les prochaines parties.", "Discret")
	_bouton(c, "Retour", "Retour")
