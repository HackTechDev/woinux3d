extends Control
## Ciel etoile, ouvert depuis la pierre plate la nuit (jeu/pierre_etoiles.gd) : relier les etoiles
## pour retrouver les constellations (ressources Constellation). Souris : cliquer une etoile puis une
## autre ; clavier ou manette : fleches pour choisir, E ou Entree pour relier, Echap pour revenir.
## Les liens trouves sont gardes dans Partie.constellations (nom du fichier -> liens traces).

@export var constellations: Array[Constellation] = []
@export var main: NodePath = ^"../.."
## Etoiles du fond (decor, qu'on ne relie pas).
@export var etoiles_fond := 160
## Aide : les etoiles d'une meme constellation ont sa teinte, et ses partenaires brillent.
@export var aide := true
@export var couleur_ciel_haut := Color(0.02, 0.03, 0.1, 0.96)
@export var couleur_ciel_bas := Color(0.07, 0.08, 0.2, 0.96)
@export var couleur_lien := Color(0.75, 0.85, 1.0, 0.85)
@export var distance_clic := 28.0

## Etoiles reliables : [constellation, indice].
var _etoiles: Array = []
var _premier := -1
var _curseur := 0
var _survol := -1
var _message := ""
var _fond: PackedVector3Array = []


func _ready() -> void:
	add_to_group("ciel_etoile")
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var r := RandomNumberGenerator.new()
	r.seed = 42
	for i in etoiles_fond:
		_fond.append(Vector3(r.randf(), r.randf(), r.randf_range(0.6, 1.8)))
	for ci in constellations.size():
		for i in constellations[ci].etoiles.size():
			_etoiles.append([ci, i])


func _id(c: Constellation) -> String:
	return c.resource_path.get_file().get_basename()


func traces(c: Constellation) -> Array:
	return Partie.constellations.get(_id(c), [])


func finie(c: Constellation) -> bool:
	return traces(c).size() >= c.liens.size() / 2


func ouvrir() -> void:
	visible = true
	_premier = -1
	_message = tr("Relie les étoiles pour retrouver les constellations.")
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = true
	queue_redraw()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = false
		m._finir_interaction()


func _pos(k: int) -> Vector2:
	var e: Array = _etoiles[k]
	return constellations[e[0]].etoiles[e[1]] * size


## Indice du lien (dans c.liens, par paire) entre les etoiles a et b de c ; -1 s'il n'y en a pas.
func _lien(c: Constellation, a: int, b: int) -> int:
	for l in c.liens.size() / 2:
		var x := c.liens[2 * l]
		var y := c.liens[2 * l + 1]
		if (x == a and y == b) or (x == b and y == a):
			return l
	return -1


## Choisit l'etoile k : la premiere, ou la seconde d'un lien.
func choisir(k: int) -> void:
	if k < 0 or k >= _etoiles.size():
		return
	if _premier < 0 or _premier == k:
		_premier = -1 if _premier == k else k
		queue_redraw()
		return
	var a: Array = _etoiles[_premier]
	var b: Array = _etoiles[k]
	_premier = k
	if a[0] != b[0]:
		_message = tr("Ces deux étoiles ne font pas partie de la même constellation.")
		queue_redraw()
		return
	var c := constellations[a[0]]
	var l := _lien(c, a[1], b[1])
	var t := traces(c)
	if l < 0:
		_message = tr("Ces deux étoiles ne sont pas reliées.")
	elif l in t:
		_message = tr("Ce lien est déjà tracé.")
	else:
		t.append(l)
		Partie.constellations[_id(c)] = t
		_message = tr("Un lien de plus !")
		if finie(c):
			Partie.panier[c.recompense] = Partie.panier.get(c.recompense, 0) + c.recompense_nombre
			Partie.change.emit()
			_message = tr("Constellation retrouvée : %s ! %s") % [tr(c.nom), tr(c.fiche)]
			Partie.annoncer(tr("Constellation retrouvée : %s !") % tr(c.nom))
			Partie.decouvrir("constellation_" + _id(c), c.nom, c.fiche)
			_premier = -1
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_survol = _plus_proche(event.position)
		queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var k := _plus_proche(event.position)
		if k >= 0:
			_curseur = k
			choisir(k)
		accept_event()


func _plus_proche(p: Vector2) -> int:
	var meilleur := -1
	var d := distance_clic
	for k in _etoiles.size():
		var e := _pos(k).distance_to(p)
		if e < d:
			d = e
			meilleur = k
	return meilleur


func _unhandled_input(event: InputEvent) -> void:
	if not visible or event.is_echo():
		return
	var dirs := {"ui_left": Vector2.LEFT, "ui_right": Vector2.RIGHT, "ui_up": Vector2.UP, "ui_down": Vector2.DOWN,
		"tourner_gauche": Vector2.LEFT, "tourner_droite": Vector2.RIGHT, "avancer": Vector2.UP, "reculer": Vector2.DOWN}
	for a in dirs:
		if InputMap.has_action(a) and event.is_action_pressed(a):
			_deplacer(dirs[a])
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept"):
		choisir(_curseur)
	elif event.is_action_pressed("ui_cancel"):
		fermer()
	else:
		return
	get_viewport().set_input_as_handled()


## Le curseur va a l'etoile la plus proche dans cette direction.
func _deplacer(dir: Vector2) -> void:
	var o := _pos(_curseur)
	var meilleur := -1
	var score := INF
	for k in _etoiles.size():
		var d := _pos(k) - o
		if k == _curseur or d.dot(dir) <= 0.0:
			continue
		var s := d.length() * (2.0 - d.normalized().dot(dir))
		if s < score:
			score = s
			meilleur = k
	if meilleur >= 0:
		_curseur = meilleur
	queue_redraw()


func _draw() -> void:
	var police := ThemeDB.fallback_font
	draw_polygon([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)], [couleur_ciel_haut, couleur_ciel_haut, couleur_ciel_bas, couleur_ciel_bas])
	for f in _fond:
		draw_circle(Vector2(f.x, f.y) * size, f.z * 0.8, Color(1, 1, 1, 0.35 + 0.25 * sin(Time.get_ticks_msec() * 0.001 * f.z + f.x * 20.0)))
	# liens traces, et noms des constellations finies
	for c in constellations:
		for l in traces(c):
			draw_line(c.etoiles[c.liens[2 * l]] * size, c.etoiles[c.liens[2 * l + 1]] * size, couleur_lien, 2.0, true)
		if finie(c):
			var centre := Vector2.ZERO
			var bas := 0.0
			for e in c.etoiles:
				centre += e
				bas = maxf(bas, e.y)
			centre = centre / c.etoiles.size() * size
			draw_string_outline(police, Vector2(centre.x - 150, bas * size.y + 32), tr(c.nom), HORIZONTAL_ALIGNMENT_CENTER, 300, 20, 5, Color(0, 0, 0, 0.6))
			draw_string(police, Vector2(centre.x - 150, bas * size.y + 32), tr(c.nom), HORIZONTAL_ALIGNMENT_CENTER, 300, 20, c.couleur)
	# partenaires possibles de l'etoile choisie
	if aide and _premier >= 0:
		var a: Array = _etoiles[_premier]
		var c := constellations[a[0]]
		for l in c.liens.size() / 2:
			if l in traces(c):
				continue
			var x := c.liens[2 * l]
			var y := c.liens[2 * l + 1]
			if x == a[1] or y == a[1]:
				draw_arc(c.etoiles[y if x == a[1] else x] * size, 14.0, 0, TAU, 24, Color(c.couleur, 0.35), 2.0)
	for k in _etoiles.size():
		var e: Array = _etoiles[k]
		var c := constellations[e[0]]
		var p := _pos(k)
		var col := c.couleur if aide else Color(1, 0.97, 0.85)
		draw_circle(p, 9.0, Color(col, 0.15))
		draw_circle(p, 4.0, col)
		if k == _premier:
			draw_arc(p, 12.0, 0, TAU, 24, Color(1, 0.85, 0.3), 3.0)
		if k == _curseur or k == _survol:
			draw_arc(p, 17.0, 0, TAU, 24, Color(1, 1, 1, 0.8), 2.0)
	# titre, aide, liste des constellations, message
	var titre := tr("Ciel étoilé")
	draw_string_outline(police, Vector2(0, 40), titre, HORIZONTAL_ALIGNMENT_CENTER, size.x, 30, 6, Color(0, 0, 0, 0.6))
	draw_string(police, Vector2(0, 40), titre, HORIZONTAL_ALIGNMENT_CENTER, size.x, 30)
	var y := size.y - 36.0 - 24.0 * constellations.size()
	for c in constellations:
		var t := "%s   %d/%d" % [tr(c.nom), traces(c).size(), c.liens.size() / 2]
		draw_string(police, Vector2(20, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, c.couleur if finie(c) else Color(1, 1, 1, 0.7))
		y += 24.0
	draw_string(police, Vector2(0, size.y - 60), _message, HORIZONTAL_ALIGNMENT_CENTER, size.x, 20)
	draw_string(police, Vector2(0, size.y - 22), tr("Clic ou flèches et E : relier deux étoiles   Échap : revenir"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Color(1, 1, 1, 0.6))


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()  # les etoiles du fond scintillent
