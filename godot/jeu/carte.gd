extends Control
## Carte de la foret (action carte, Tab) : vue de dessus, le nord (+Z) en haut. Elle se devoile
## en marchant : les cases vues sont gardees dans Partie.carte (et dans la sauvegarde).
## On y voit la mare, le ruisseau, les chemins, les arbres, les lieux et Woinux.

@export var joueur: NodePath = ^"../../Joueur"
@export var main: NodePath = ^"../.."
@export var lieux: NodePath = ^"../../Lieux"
@export var arbres: NodePath = ^"../../Clairiere/Arbres"
@export var sentiers: NodePath = ^"../../Sentiers"
@export var noms: Dictionary[String, String] = {"Ruisseau": "Ruisseau", "Cabane": "Cabane", "Rochers": "Rochers", "Grotte": "Grotte", "Village": "Village", "Cascade": "Cascade", "Tourbiere": "Tourbière", "Tour": "Tour de guet"}
## Etendue de la carte (metres, de -etendue a +etendue), taille d'une case, rayon devoile autour
## de Woinux.
@export var etendue := 64.0
@export var case := 2.0
@export var rayon_vue := 11.0
@export var mare := Vector3(5, -3.5, 2.2)  # x, z, rayon
@export_group("Couleurs")
@export var couleur_papier := Color(0.86, 0.78, 0.6)
@export var couleur_brume := Color(0.42, 0.36, 0.28, 0.96)
@export var couleur_eau := Color(0.3, 0.5, 0.75)
@export var couleur_chemin := Color(0.55, 0.38, 0.22)
## Croix des reperes (tresor...), noeuds du groupe « repere_carte ».
@export var couleur_croix := Color(0.8, 0.1, 0.05)
@export var couleur_arbre := Color(0.3, 0.45, 0.22)

var _image: Image
var _texture: ImageTexture
var _chemin := PackedVector2Array()
var _arbres := PackedVector2Array()
var _t := 0.0


func _ready() -> void:
	add_to_group("carte")
	visible = false
	var n := int(etendue * 2.0 / case)
	_image = Image.create(n, n, false, Image.FORMAT_LA8)
	_lire_decor.call_deferred()
	_charger.call_deferred()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _n() -> int:
	return int(etendue * 2.0 / case)


## Remplit l'image de brume d'apres Partie.carte.
func _charger() -> void:
	var n := _n()
	var vu: PackedByteArray = _partie().carte
	for y in n:
		for x in n:
			var i := y * n + x
			var v := i < vu.size() and vu[i] > 0
			_image.set_pixel(x, y, Color(1, 1, 1, 0.0 if v else 1.0))
	_texture = ImageTexture.create_from_image(_image)


func _lire_decor() -> void:
	var s := get_node_or_null(sentiers)
	if s:
		for mi in s.find_children("*", "MeshInstance3D", true, false):
			var mesh := (mi as MeshInstance3D).mesh
			if mesh:
				var v: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				for i in range(0, v.size() - 1, 2):
					var w: Vector3 = mi.global_transform * ((v[i] + v[i + 1]) * 0.5)
					_chemin.append(Vector2(w.x, w.z))
	var z := -3.0
	while z > -48.0:  # le chemin de la clairiere jusqu'au village
		_chemin.append(Vector2(Traces_chemin_x(z), z))
		z -= 1.0
	var a := get_node_or_null(arbres)
	if a:
		for t in a.get_children():
			if t is Node3D:
				_arbres.append(Vector2(t.global_position.x, t.global_position.z))


static func Traces_chemin_x(z: float) -> float:
	return preload("res://jeu/traces.gd").chemin_x(z)


func _process(delta: float) -> void:
	_t += delta
	if _t >= 0.5:
		_t = 0.0
		_devoiler()
	if visible:
		queue_redraw()


## Devoile les cases autour de Woinux.
func _devoiler() -> void:
	var j := get_node_or_null(joueur) as Node3D
	if j:
		devoiler(j.global_position, rayon_vue)


## Devoile les cases a moins de « rayon » metres de « centre » (la tour de guet devoile tout).
func devoiler(centre: Vector3, rayon: float) -> void:
	if _texture == null:
		return
	var n := _n()
	var p: PackedByteArray = _partie().carte
	if p.size() != n * n:
		p.resize(n * n)
	var change := false
	var cx := (centre.x + etendue) / case
	var cz := (etendue - centre.z) / case
	var r := rayon / case
	for y in range(maxi(0, int(cz - r)), mini(n, int(cz + r) + 1)):
		for x in range(maxi(0, int(cx - r)), mini(n, int(cx + r) + 1)):
			if x < 0 or y < 0 or x >= n or y >= n:
				continue
			if Vector2(x + 0.5 - cx, y + 0.5 - cz).length() <= r and p[y * n + x] == 0:
				p[y * n + x] = 1
				_image.set_pixel(x, y, Color(1, 1, 1, 0))
				change = true
	_partie().carte = p
	if change:
		_texture.update(_image)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("carte") or (visible and event.is_action_pressed("ui_cancel")):
		var m := get_node_or_null(main)
		if not visible and m and (m.commandes_bloquees or not m.disponible()):
			return
		basculer()
		get_viewport().set_input_as_handled()


func basculer() -> void:
	visible = not visible
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = visible
	if visible:
		_devoiler()


## Point du monde (x, z) -> point de l'ecran, dans le carre de la carte.
func _ecran(p: Vector2, r: Rect2) -> Vector2:
	return r.position + Vector2((p.x + etendue) / (etendue * 2.0), (etendue - p.y) / (etendue * 2.0)) * r.size


func _draw() -> void:
	var cote := minf(size.x, size.y) * 0.86
	var r := Rect2((size - Vector2(cote, cote)) * 0.5, Vector2(cote, cote))
	var police := get_theme_default_font()
	var t := get_theme_default_font_size()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.5))
	draw_rect(r.grow(10), Color(0.35, 0.24, 0.13))
	draw_rect(r, couleur_papier)
	var k := cote / (etendue * 2.0)
	for a in _arbres:
		draw_circle(_ecran(a, r), maxf(1.5, 1.2 * k), couleur_arbre)
	var ruisseau := PackedVector2Array()
	var x := -etendue
	while x <= etendue:
		ruisseau.append(_ecran(Vector2(x, 43.0 + 2.5 * sin((x - 3.0) * 0.09)), r))
		x += 2.0
	draw_polyline(ruisseau, couleur_eau, maxf(2.0, 2.4 * k))
	draw_circle(_ecran(Vector2(mare.x, mare.y), r), mare.z * k, couleur_eau)
	for c in _chemin:
		draw_circle(_ecran(c, r), maxf(1.5, 0.7 * k), couleur_chemin)
	var l := get_node_or_null(lieux)
	if l:
		for c in l.get_children():
			if c is Node3D and noms.has(String(c.name)):
				var p := _ecran(Vector2(c.global_position.x, c.global_position.z), r)
				draw_circle(p, 6.0, Color(0.45, 0.2, 0.1))
				draw_string(police, p + Vector2(9, 5), noms[String(c.name)], HORIZONTAL_ALIGNMENT_LEFT, -1, t - 2, Color(0.25, 0.14, 0.06))
	if _texture:  # la brume sur ce qui n'a pas ete vu
		draw_texture_rect(_texture, r, false, couleur_brume)
	for n in get_tree().get_nodes_in_group("repere_carte"):  # croix (tresor...), par-dessus la brume
		var d: Dictionary = n.repere_carte() if n.has_method("repere_carte") else {}
		if d.has("position"):
			var q := _ecran(Vector2(d.position.x, d.position.z), r)
			draw_line(q + Vector2(-8, -8), q + Vector2(8, 8), couleur_croix, 4.0)
			draw_line(q + Vector2(-8, 8), q + Vector2(8, -8), couleur_croix, 4.0)
			draw_string(police, q + Vector2(11, 5), d.get("texte", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, t - 2, couleur_croix)
	var j := get_node_or_null(joueur) as Node3D
	if j:
		var p := _ecran(Vector2(j.global_position.x, j.global_position.z), r)
		var f := j.global_basis.z  # Woinux regarde vers +Z local
		var d := Vector2(f.x, -f.z).normalized()
		var g := Vector2(-d.y, d.x)
		draw_colored_polygon(PackedVector2Array([p + d * 11.0, p - d * 6.0 + g * 7.0, p - d * 3.0, p - d * 6.0 - g * 7.0]), Color(0.85, 0.15, 0.1))
	draw_string(police, r.position + Vector2(0, -16), "Carte de la forêt", HORIZONTAL_ALIGNMENT_LEFT, -1, t + 4, Color(1, 0.9, 0.7))
	draw_string(police, r.position + Vector2(cote - 20, 24), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, t + 2, Color(0.5, 0.1, 0.05))
	draw_string(police, r.position + Vector2(0, cote + 30), "Tab ou Échap : fermer", HORIZONTAL_ALIGNMENT_LEFT, -1, t - 2, Color(1, 0.9, 0.7))
