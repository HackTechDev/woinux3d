extends SceneTree
## Cree les lieux de la foret autour de la clairiere, et les sentiers qui y menent :
##   lieux/ruisseau.tscn  un ruisseau d'est en ouest, et son pont de bois au bout du sentier nord ;
##   lieux/cabane.tscn    une cabane de bucheron et son tas de bois ;
##   lieux/rochers.tscn   des rochers de schiste dresses, comme ceux des Ardennes ;
##   lieux/village.tscn   un hameau d'ardoise au bout du chemin, avec sa chapelle et son puits ;
##   lieux/sentiers.tscn  les sentiers, toujours charges.
## Les quatre lieux sont charges a la demande par les noeuds Lieu de la scene principale.
## Les arbres et rochers du decor qui genent sont retires de decor/clairiere.tscn.
##
##   godot --headless --path godot -s outils/generer_lieux.gd
##
## Attention : le relancer ecrase lieux/ et donc les retouches faites dans l'editeur.

const D := "res://lieux/"
## Centres des lieux (x, z) ; le village est au bout du chemin de la clairiere.
const RUISSEAU := Vector2(3.0, 43.0)
const CABANE := Vector2(-38.0, -22.0)
const ROCHERS := Vector2(40.0, -23.0)
var VILLAGE := Vector2(chemin_x(-47.0), -47.0)

var relief: Relief
var clairiere: Node3D
var mats := {}
var rng := RandomNumberGenerator.new()


func chemin_x(z: float) -> float:
	return 2.4 * sin(-z * 0.13) + 0.6 * sin(-z * 0.37)


func ruisseau_z(x: float) -> float:
	return RUISSEAU.y + 2.5 * sin((x - RUISSEAU.x) * 0.09)


func h(x: float, z: float) -> float:
	return relief.hauteur(x, z)


func _initialize() -> void:
	rng.seed = 1914
	clairiere = load("res://decor/clairiere.tscn").instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	relief = Relief.new(clairiere)
	DirAccess.make_dir_recursive_absolute(D)
	var sentiers := [
		[Vector2(1, 10.5), Vector2(-1, 20), Vector2(2.5, 30), Vector2(RUISSEAU.x, ruisseau_z(RUISSEAU.x) - 3.2)],
		[Vector2(-9.5, -4.5), Vector2(-20, -9), Vector2(-29, -17), Vector2(CABANE.x + 4, CABANE.y + 3.5)],
		[Vector2(10, -5), Vector2(20, -11), Vector2(30, -15), Vector2(ROCHERS.x - 6, ROCHERS.y + 3)],
		[Vector2(RUISSEAU.x, ruisseau_z(RUISSEAU.x) + 3.2), Vector2(4, 52), Vector2(1, 57)],
	]
	_enregistrer(_sentiers(sentiers), "sentiers.tscn")
	_enregistrer(_ruisseau(), "ruisseau.tscn")
	_enregistrer(_cabane(), "cabane.tscn")
	_enregistrer(_rochers(), "rochers.tscn")
	_enregistrer(_village(), "village.tscn")
	_degager(sentiers)
	clairiere.free()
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


# --- briques ------------------------------------------------------------------

func mat(c: Color, rugosite := 0.85) -> StandardMaterial3D:
	var k := "%s_%s" % [c.to_html(), rugosite]
	if not mats.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = rugosite
		mats[k] = m
	return mats[k]


## Maillage simple, avec un materiau ; collision : une forme de boite ou de cylindre a sa mesure.
func piece(parent: Node3D, nom: String, m: PrimitiveMesh, couleur: Color, xf: Transform3D, collision := false) -> MeshInstance3D:
	m.material = mat(couleur)
	var mi := MeshInstance3D.new()
	mi.name = nom
	mi.mesh = m
	mi.transform = xf
	parent.add_child(mi)
	if collision:
		var corps := StaticBody3D.new()
		corps.name = "Collision"
		var cs := CollisionShape3D.new()
		cs.name = "Forme"
		if m is BoxMesh:
			var b := BoxShape3D.new()
			b.size = m.size
			cs.shape = b
		elif m is CylinderMesh:
			var c := CylinderShape3D.new()
			c.radius = maxf(m.top_radius, m.bottom_radius)
			c.height = m.height
			cs.shape = c
		corps.add_child(cs)
		mi.add_child(corps)
	return mi


func boite(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b


func cylindre(haut: float, bas: float, hauteur: float, segments := 10) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = haut
	c.bottom_radius = bas
	c.height = hauteur
	c.radial_segments = segments
	c.rings = 1
	return c


func toit(x: float, y: float, z: float) -> PrismMesh:
	var p := PrismMesh.new()
	p.size = Vector3(x, y, z)
	return p


func groupe(parent: Node3D, nom: String, pos := Vector3.ZERO, lacet := 0.0) -> Node3D:
	var g := Node3D.new()
	g.name = nom
	g.position = pos
	g.rotation.y = lacet
	parent.add_child(g)
	return g


## Ruban pose sur le sol le long d'une ligne (sentier, berge, eau) ; couleur des sommets.
func ruban(points: Array, largeur: float, couleur: Color, dessus: float, materiau: Material, variation := 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var longueur := 0.0
	for i in points.size():
		var p: Vector2 = points[i]
		var t: Vector2 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var n := Vector2(-t.y, t.x) * largeur / 2.0
		if i > 0:
			longueur += p.distance_to(points[i - 1])
		for s in [-1.0, 1.0]:
			var q: Vector2 = p + n * s
			var c := couleur * (1.0 + rng.randf_range(-variation, variation))
			c.a = 1.0
			st.set_color(c)
			st.set_uv(Vector2(longueur, (s + 1.0) / 2.0))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(q.x, h(q.x, q.y) + dessus, q.y))
	for i in points.size() - 1:
		var a := i * 2
		for k in [a, a + 2, a + 1, a + 1, a + 2, a + 3]:
			st.add_index(k)
	st.set_material(materiau)
	return st.commit()


## Points tous les « pas » metres le long d'une ligne brisee lissee.
func echantillonner(ligne: Array, pas := 0.5) -> Array:
	var c := Curve2D.new()
	for i in ligne.size():
		var p: Vector2 = ligne[i]
		var prev: Vector2 = ligne[maxi(i - 1, 0)]
		var suiv: Vector2 = ligne[mini(i + 1, ligne.size() - 1)]
		var t := (suiv - prev) * 0.25
		c.add_point(p, -t, t)
	c.bake_interval = pas
	return Array(c.get_baked_points())


# --- sentiers -------------------------------------------------------------------

func _sentiers(lignes: Array) -> Node3D:
	var r := Node3D.new()
	r.name = "Sentiers"
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/sol.gdshader")
	for i in lignes.size():
		var mi := MeshInstance3D.new()
		mi.name = "Sentier%d" % (i + 1)
		mi.mesh = ruban(echantillonner(lignes[i]), 1.3, Color(0.5, 0.38, 0.25), 0.05, m, 0.08)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.add_child(mi)
	return r


# --- ruisseau et pont -------------------------------------------------------------

func _ruisseau() -> Node3D:
	var r := Node3D.new()
	r.name = "Ruisseau"
	var ligne := []
	var x := -58.0
	while x <= 58.0:
		ligne.append(Vector2(x, ruisseau_z(x)))
		x += 2.0
	var pts := echantillonner(ligne, 0.7)
	var berge := ShaderMaterial.new()
	berge.shader = load("res://shaders/sol.gdshader")
	var b := MeshInstance3D.new()
	b.name = "Berges"
	b.mesh = ruban(pts, 4.4, Color(0.36, 0.3, 0.2), 0.03, berge, 0.1)
	r.add_child(b)
	var eau := ShaderMaterial.new()
	eau.shader = load("res://shaders/riviere.gdshader")
	var e := MeshInstance3D.new()
	e.name = "Eau"
	e.mesh = ruban(pts, 3.0, Color.WHITE, 0.09, eau)
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.add_child(e)
	# zone ou Woinux patauge (jeu/patauger.gd) ; le pont l'enjambe
	var bords := Area3D.new()
	bords.name = "ZoneEau"
	bords.set_script(load("res://jeu/zone_eau.gd"))
	r.add_child(bords)
	for i in ligne.size() - 1:
		var a: Vector2 = ligne[i]
		var c: Vector2 = ligne[i + 1]
		var mil := (a + c) / 2.0
		if absf(mil.x - RUISSEAU.x) < 2.2:
			continue
		var cs := CollisionShape3D.new()
		cs.name = "Eau%d" % i
		var f := BoxShape3D.new()
		f.size = Vector3(a.distance_to(c) + 0.2, 2.0, 2.6)
		cs.shape = f
		cs.position = Vector3(mil.x, h(mil.x, mil.y) + 1.0, mil.y)
		cs.rotation.y = -atan2(c.y - a.y, c.x - a.x)
		bords.add_child(cs)
	# pont en dos d'ane : trois travees de planches, garde-corps
	var pont := groupe(r, "Pont")
	var z0 := ruisseau_z(RUISSEAU.x)
	var bois := Color(0.5, 0.36, 0.22)
	var pts_pont := [Vector3(RUISSEAU.x, h(RUISSEAU.x, z0 - 3.0) + 0.02, z0 - 3.0), Vector3(RUISSEAU.x, 0, z0 - 1.0),
		Vector3(RUISSEAU.x, 0, z0 + 1.0), Vector3(RUISSEAU.x, h(RUISSEAU.x, z0 + 3.0) + 0.02, z0 + 3.0)]
	var haut := maxf(pts_pont[0].y, pts_pont[3].y) + 0.32
	pts_pont[1].y = haut
	pts_pont[2].y = haut
	for i in 3:
		var a: Vector3 = pts_pont[i]
		var c: Vector3 = pts_pont[i + 1]
		var l := a.distance_to(c)
		var xf := Transform3D(Basis.looking_at(c - a, Vector3.UP), (a + c) / 2.0 + Vector3(0, -0.06, 0))
		piece(pont, "Tablier%d" % (i + 1), boite(1.7, 0.12, l + 0.05), bois, xf, true)
		for s in [-1.0, 1.0]:
			piece(pont, "Rampe%d%s" % [i + 1, "G" if s > 0 else "D"], boite(0.07, 0.07, l + 0.05), bois.darkened(0.15),
				Transform3D(Basis.looking_at(c - a, Vector3.UP), (a + c) / 2.0 + Vector3(0.8 * s, 0.75, 0)), true)
			piece(pont, "Poteau%d%s" % [i + 1, "G" if s > 0 else "D"], boite(0.09, 0.8, 0.09), bois.darkened(0.15),
				Transform3D(Basis(), a + Vector3(0.8 * s, 0.38, 0)))
	return r


# --- cabane -----------------------------------------------------------------------

func _socle(parent: Node3D, nom: String, c: Vector2, l: float, p: float, lacet: float, couleur: Color) -> float:
	## Soubassement de pierre sous un batiment en pente ; renvoie la hauteur du plancher.
	var bas := INF
	var sommet := -INF
	for dx in [-l / 2, l / 2]:
		for dz in [-p / 2, p / 2]:
			var q := c + Vector2(dx, dz).rotated(-lacet)
			bas = minf(bas, h(q.x, q.y))
			sommet = maxf(sommet, h(q.x, q.y))
	var plancher := sommet + 0.15
	var haut := plancher - bas + 0.4
	piece(parent, nom, boite(l + 0.2, haut, p + 0.2), couleur, Transform3D(Basis(Vector3.UP, lacet), Vector3(c.x, plancher - haut / 2.0, c.y)), true)
	return plancher


func _maison(parent: Node3D, nom: String, c: Vector2, l: float, p: float, lacet: float, murs: Color, ardoise: Color, hauteur := 2.6) -> Node3D:
	var plancher := _socle(parent, nom + "Socle", c, l, p, lacet, Color(0.4, 0.4, 0.42))
	var g := groupe(parent, nom, Vector3(c.x, plancher, c.y), lacet)
	piece(g, "Murs", boite(l, hauteur, p), murs, Transform3D(Basis(), Vector3(0, hauteur / 2.0, 0)), true)
	piece(g, "Toit", toit(l + 0.5, 1.6, p + 0.5), ardoise, Transform3D(Basis(Vector3.UP, PI / 2.0).scaled(Vector3(1, 1, 1)), Vector3(0, hauteur + 0.8, 0)))
	piece(g, "Porte", boite(0.9, 1.8, 0.06), Color(0.36, 0.22, 0.12), Transform3D(Basis(), Vector3(0, 0.9, p / 2.0 + 0.02)))
	for s in [-1.0, 1.0]:
		piece(g, "Fenetre" + ("G" if s > 0 else "D"), boite(0.7, 0.7, 0.06), Color(0.15, 0.2, 0.26), Transform3D(Basis(), Vector3(s * l * 0.3, 1.6, p / 2.0 + 0.02)))
	piece(g, "Cheminee", boite(0.45, 1.2, 0.45), Color(0.42, 0.42, 0.44), Transform3D(Basis(), Vector3(l * 0.3, hauteur + 1.4, -p * 0.15)))
	return g


func _cabane() -> Node3D:
	var r := Node3D.new()
	r.name = "Cabane"
	var lacet := atan2(-CABANE.x, -CABANE.y)  # porte tournee vers la clairiere
	var g := _maison(r, "Cabane", CABANE, 4.0, 3.2, lacet, Color(0.45, 0.3, 0.18), Color(0.3, 0.22, 0.15), 2.2)
	var devant := Vector2(sin(lacet), cos(lacet))
	var cote := Vector2(cos(lacet), -sin(lacet))
	var tas := CABANE + cote * 3.4 + devant * 0.5
	var bois := groupe(r, "TasDeBois", Vector3(tas.x, h(tas.x, tas.y), tas.y), lacet + PI / 2.0)
	for rang in 3:
		for k in 5 - rang:
			piece(bois, "Buche%d%d" % [rang, k], cylindre(0.13, 0.13, 1.1, 8), Color(0.55, 0.4, 0.25),
				Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3((k - (4 - rang) / 2.0) * 0.27, 0.13 + rang * 0.23, 0)))
	var banc := CABANE + devant * 2.6 - cote * 1.2
	var b := groupe(r, "Banc", Vector3(banc.x, h(banc.x, banc.y), banc.y), lacet)
	piece(b, "Assise", boite(1.4, 0.08, 0.35), Color(0.5, 0.36, 0.22), Transform3D(Basis(), Vector3(0, 0.45, 0)), true)
	for s in [-1.0, 1.0]:
		piece(b, "Pied" + ("G" if s > 0 else "D"), boite(0.08, 0.45, 0.3), Color(0.42, 0.3, 0.18), Transform3D(Basis(), Vector3(s * 0.55, 0.22, 0)))
	var billot := CABANE + devant * 2.2 + cote * 1.8
	var bi := piece(r, "Billot", cylindre(0.3, 0.33, 0.5, 12), Color(0.5, 0.36, 0.22), Transform3D(Basis(), Vector3(billot.x, h(billot.x, billot.y) + 0.25, billot.y)), true)
	piece(bi, "Hache", boite(0.05, 0.7, 0.05), Color(0.55, 0.4, 0.25), Transform3D(Basis(Vector3.FORWARD, 0.5), Vector3(0.1, 0.5, 0)))
	return r


# --- rochers ------------------------------------------------------------------------

func _rochers() -> Node3D:
	var r := Node3D.new()
	r.name = "Rochers"
	var schiste := Color(0.4, 0.43, 0.48)
	var aiguilles := [[0.0, 0.0, 8.5, 1.6], [3.2, 1.5, 6.0, 1.3], [-2.8, 2.2, 5.0, 1.2], [1.5, -3.0, 7.0, 1.4], [5.5, -1.5, 4.2, 1.1], [-4.5, -2.0, 3.5, 1.0]]
	for i in aiguilles.size():
		var a: Array = aiguilles[i]
		var p := ROCHERS + Vector2(a[0], a[1])
		var y := h(p.x, p.y)
		var c := schiste * rng.randf_range(0.88, 1.08)
		c.a = 1.0
		var m := cylindre(a[3] * 0.55, a[3], a[2], 6)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.08, 0.08)), Vector3(p.x, y + a[2] / 2.0 - 0.3, p.y))
		piece(r, "Aiguille%d" % (i + 1), m, c, xf, true)
	for i in 5:
		var a := rng.randf() * TAU
		var p := ROCHERS + Vector2(cos(a), sin(a)) * rng.randf_range(5.0, 8.0)
		var s := rng.randf_range(0.6, 1.3)
		piece(r, "Bloc%d" % (i + 1), boite(s * 1.4, s * 0.8, s), schiste * 0.95, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(p.x, h(p.x, p.y) + s * 0.3, p.y)), true)
	return r


# --- village --------------------------------------------------------------------------

func _village() -> Node3D:
	var r := Node3D.new()
	r.name = "Village"
	var murs := [Color(0.5, 0.52, 0.55), Color(0.78, 0.72, 0.6), Color(0.46, 0.48, 0.52), Color(0.82, 0.78, 0.7)]
	var ardoise := Color(0.2, 0.22, 0.26)
	var maisons := [Vector2(-7, 4), Vector2(7, 4), Vector2(-7, -5), Vector2(7, -5)]
	for i in maisons.size():
		var c: Vector2 = VILLAGE + maisons[i]
		var vers := VILLAGE - c
		_maison(r, "Maison%d" % (i + 1), c, 5.0, 4.0, atan2(vers.x, vers.y), murs[i], ardoise)
	# chapelle : nef et clocher pointu, au fond de la place
	var cc := VILLAGE + Vector2(0, -11)
	var g := _maison(r, "Chapelle", cc, 4.5, 7.0, 0.0, Color(0.55, 0.56, 0.58), ardoise, 3.4)
	piece(g, "Clocher", boite(1.8, 3.0, 1.8), Color(0.55, 0.56, 0.58), Transform3D(Basis(), Vector3(0, 4.9, 2.4)), true)
	piece(g, "Fleche", cylindre(0.0, 1.35, 3.2, 4), ardoise, Transform3D(Basis(Vector3.UP, PI / 4.0), Vector3(0, 8.0, 2.4)))
	piece(g, "Croix", boite(0.08, 0.6, 0.08), Color(0.3, 0.3, 0.3), Transform3D(Basis(), Vector3(0, 9.9, 2.4)))
	# puits au milieu de la place
	var y := h(VILLAGE.x, VILLAGE.y)
	var puits := groupe(r, "Puits", Vector3(VILLAGE.x, y, VILLAGE.y))
	piece(puits, "Margelle", cylindre(0.8, 0.85, 0.8, 16), Color(0.5, 0.5, 0.52), Transform3D(Basis(), Vector3(0, 0.4, 0)), true)
	for s in [-1.0, 1.0]:
		piece(puits, "Montant" + ("G" if s > 0 else "D"), boite(0.12, 1.6, 0.12), Color(0.4, 0.28, 0.16), Transform3D(Basis(), Vector3(s * 0.7, 1.2, 0)))
	piece(puits, "Toit", toit(1.9, 0.6, 1.2), ardoise, Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(0, 2.25, 0)))
	return r


# --- arbres et rochers du decor qui genent ------------------------------------------------

func _degager(lignes: Array) -> void:
	var zones := [[CABANE, 7.5], [ROCHERS, 9.5], [VILLAGE, 16.0], [Vector2(RUISSEAU.x, ruisseau_z(RUISSEAU.x)), 5.0]]
	var points := []
	for l in lignes:
		points += echantillonner(l, 1.0)
	var x := -58.0
	while x <= 58.0:  # le long du ruisseau
		points.append(Vector2(x, ruisseau_z(x)))
		x += 1.0
	var retires := 0
	for groupe_nom in ["Arbres", "Rochers"]:
		for a in clairiere.get_node(groupe_nom).get_children():
			var p := Vector2(a.position.x, a.position.z)
			var gene := false
			for z in zones:
				if p.distance_to(z[0]) < z[1]:
					gene = true
			for q in points:
				if p.distance_to(q) < 2.2:
					gene = true
			if gene:
				a.get_parent().remove_child(a)
				a.free()
				retires += 1
	var ps := PackedScene.new()
	ps.pack(clairiere)
	print("decor : %d arbres et rochers retires -> %s" % [retires, ResourceSaver.save(ps, "res://decor/clairiere.tscn")])
