extends Control
## Boussole en haut a gauche de l'ecran, sous le titre : les points cardinaux (le nord vers le ruisseau, +Z) et des reperes
## vers les lieux de la foret et la piece de tenue la plus proche, selon la direction de la camera.

@export var camera: NodePath = ^"../../Camera3D"
@export var joueur: NodePath = ^"../../Joueur"
## Noeud des lieux (chaque enfant est un repere, a son nom), et des pieces de tenue.
@export var lieux: NodePath = ^"../../Lieux"
@export var quetes: NodePath = ^"../../Quetes"
## Noms affiches des lieux (nom du noeud -> texte ; absent : le nom du noeud).
@export var noms: Dictionary[String, String] = {"Ruisseau": "Ruisseau", "Cabane": "Cabane", "Rochers": "Rochers", "Grotte": "Grotte", "Village": "Village", "Cascade": "Cascade", "Tourbiere": "Tourbière", "Tour": "Tour de guet"}
## Angle couvert par la bande, en degres.
@export var champ := 160.0
@export var couleur_lieu := Color(1.0, 0.92, 0.7)
@export var couleur_quete := Color(1.0, 0.72, 0.2)
@export var couleur_fond := Color(0.15, 0.1, 0.06, 0.55)


func _process(_delta: float) -> void:
	queue_redraw()


## Angle (radians) de la direction d vu depuis la camera : 0 devant, positif a droite.
func _angle(cam: Camera3D, d: Vector3) -> float:
	var avant := -cam.global_basis.z
	avant.y = 0.0
	d.y = 0.0
	if avant.length() < 0.001 or d.length() < 0.001:
		return 0.0
	avant = avant.normalized()
	d = d.normalized()
	var droite := avant.cross(Vector3.UP)
	return atan2(d.dot(droite), d.dot(avant))


func _x(a: float) -> float:
	return size.x * 0.5 + a / deg_to_rad(champ * 0.5) * size.x * 0.5


func _draw() -> void:
	var cam := get_node_or_null(camera) as Camera3D
	var j := get_node_or_null(joueur) as Node3D
	if cam == null or j == null:
		return
	var police := get_theme_default_font()
	var t := get_theme_default_font_size()
	draw_rect(Rect2(Vector2.ZERO, size), couleur_fond)
	draw_line(Vector2(size.x * 0.5, 0), Vector2(size.x * 0.5, 6), Color.WHITE, 2.0)
	# graduations et points cardinaux (nord : +Z, est : +X)
	for i in 24:
		var dir := Vector3(sin(i * TAU / 24.0), 0, cos(i * TAU / 24.0))
		var a := _angle(cam, dir)
		if absf(a) > deg_to_rad(champ * 0.5):
			continue
		var x := _x(a)
		if i % 6 == 0:
			var lettre: String = tr(["N", "E", "S", "O"][i / 6], "boussole")
			var l := police.get_string_size(lettre, HORIZONTAL_ALIGNMENT_LEFT, -1, t).x
			draw_string(police, Vector2(x - l * 0.5, size.y * 0.5 + t * 0.35), lettre, HORIZONTAL_ALIGNMENT_LEFT, -1, t, Color.WHITE if i else Color(1, 0.45, 0.35))
		else:
			draw_line(Vector2(x, size.y - 6), Vector2(x, size.y), Color(1, 1, 1, 0.6), 1.0)
	# reperes : lieux, puis la piece de tenue la plus proche
	var reperes := []
	var l := get_node_or_null(lieux)
	if l:
		for c in l.get_children():
			if c is Node3D and noms.has(String(c.name)):
				reperes.append([c.global_position, noms[String(c.name)], couleur_lieu])
	var q := get_node_or_null(quetes)
	if q:
		var meilleur: Node3D = null
		for p in q.find_children("*", "Area3D", true, false):
			if p is PieceTenue and p.is_inside_tree() and not p.is_queued_for_deletion():
				if meilleur == null or p.global_position.distance_to(j.global_position) < meilleur.global_position.distance_to(j.global_position):
					meilleur = p
		if meilleur:
			reperes.append([meilleur.global_position, "★", couleur_quete])
	for o in get_tree().get_nodes_in_group("objectif"):  # but du parcours de decouverte...
		if o is Node3D and o.is_visible_in_tree():
			reperes.append([o.global_position, "★", couleur_quete])
	for r in reperes:
		var d: Vector3 = r[0] - j.global_position
		var a := _angle(cam, d)
		if absf(a) > deg_to_rad(champ * 0.5):
			continue
		var x := _x(a)
		var dist := Vector2(d.x, d.z).length()
		var texte := "%s %d m" % [tr(r[1]), roundi(dist)] if r[1] != "★" else "★ %d m" % roundi(dist)
		var ts := t - 4
		var w := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, ts).x
		draw_circle(Vector2(x, size.y - 3), 3.0, r[2])
		draw_string(police, Vector2(x - w * 0.5, size.y + ts + 2), texte, HORIZONTAL_ALIGNMENT_LEFT, -1, ts, r[2])
