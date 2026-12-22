extends SceneTree
## Cree les menus du jeu, a retoucher ensuite dans l'editeur :
##   interface/theme.tres       le theme commun (panneaux, boutons, textes) ;
##   interface/garde_robe.tscn  la garde-robe (touche G) : tenues gagnees et chapeaux.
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
	p.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.offset_left = -24.0
	p.offset_right = -24.0
	var v := VBoxContainer.new()
	v.name = "Contenu"
	p.add_child(v)
	_label(v, "Titre", "Garde-robe", "Titre")
	var h := VBoxContainer.new()  # les deux listes l'une sous l'autre : panneau etroit, Woinux reste visible
	h.name = "Colonnes"
	v.add_child(h)
	for c in [["Tenues", "Tenue"], ["Chapeaux", "Chapeau"]]:
		var col := VBoxContainer.new()
		col.name = c[0]
		col.custom_minimum_size.x = 300
		h.add_child(col)
		_label(col, "Entete", c[1], "")
		var liste := VBoxContainer.new()
		liste.name = "Liste"
		col.add_child(liste)
	_label(v, "Indice", "Les tenues se gagnent en trouvant leurs pièces dans la forêt.", "Discret").autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(v.get_node("Indice") as Label).custom_minimum_size.x = 300
	var f := Button.new()
	f.name = "Fermer"
	f.text = "Fermer"
	v.add_child(f)
	return r
