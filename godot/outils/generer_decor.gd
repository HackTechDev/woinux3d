extends SceneTree
## Genere le decor de la clairiere des Ardennes dans res://decor/, en scenes Godot ordinaires :
## ensuite, tout se modifie dans l'editeur (deplacer, dupliquer, supprimer, teinter les objets).
##
##   godot --path godot -s outils/generer_decor.gd
##
## Sans --headless : une fenetre s'ouvre un instant, car sans moteur de rendu Godot enregistre
## l'herbe et les fleurs (MultiMesh) vides.
##
## Attention : relancer ce script ecrase decor/ et donc les retouches faites dans l'editeur.
## Relancer ensuite outils/decouper_sol.gd (sol en dalles) et outils/optimiser_decor.gd.
##
## decor/clairiere.tscn   la clairiere complete, instanciee par main.tscn
## decor/objets/*.tscn    un modele par objet (epiceas, feuillus, rochers, souche, panneau...) :
##                        le modifier change toutes ses copies
## decor/modeles/*.res    maillages et collision du sol, herbe et fleurs (MultiMesh)
## decor/materiaux/*.tres materiaux partages

const GRAINE := 1789
const CLAIRIERE := 11.0  # rayon du centre plat et degage
const TERRAIN := 60  # demi-cote du sol
const MARE := Vector3(5.0, -3.5, 1.8)  # x, z, rayon
const LIBRE := 4.5  # aucun obstacle a moins de cette distance du centre : place du Spectacle
const D := "res://decor/"

var rng := RandomNumberGenerator.new()
var bruit := FastNoiseLite.new()
var mat_bois: ShaderMaterial
var mat_feuillage: ShaderMaterial
var mat_pierre: ShaderMaterial


func _initialize() -> void:
	rng.seed = GRAINE
	bruit.seed = GRAINE
	bruit.frequency = 0.04
	for d in ["objets", "modeles", "materiaux"]:
		DirAccess.make_dir_recursive_absolute(D + d)
	_materiaux()
	var objets := _objets()
	var racine := Node3D.new()
	racine.name = "Clairiere"
	_sol(racine)
	_mare(racine)
	_arbres(racine, objets)
	_rochers(racine, objets)
	_bois_et_champignons(racine, objets)
	_herbe_et_fleurs(racine)
	_lucioles(racine)
	_enregistrer(racine, D + "clairiere.tscn")
	print("decor genere dans ", D)
	quit()


# --- outils -------------------------------------------------------------------

func _proprietaire(n: Node, racine: Node) -> void:
	for c in n.get_children():
		c.owner = racine
		if c.scene_file_path.is_empty():
			_proprietaire(c, racine)


func _enregistrer(racine: Node, chemin: String) -> PackedScene:
	_proprietaire(racine, racine)
	var p := PackedScene.new()
	var err := p.pack(racine)
	assert(err == OK)
	err = ResourceSaver.save(p, chemin)
	assert(err == OK, chemin)
	racine.free()
	_nettoyer(chemin)
	return load(chemin)


## Retire des copies d'objets la reference a leur maillage, que pack() recopie : sans elle,
## modifier le maillage d'un objet dans decor/objets/ change toutes ses copies.
func _nettoyer(chemin: String) -> void:
	var lignes := FileAccess.get_file_as_string(chemin).split("\n")
	var garde := PackedStringArray()
	var copie := false
	for l in lignes:
		if l.begins_with("[node"):
			copie = l.contains("instance=")
		if copie and l.begins_with("mesh = ExtResource("):
			continue
		garde.append(l)
	var texte := "\n".join(garde)
	garde = PackedStringArray()
	for l in texte.split("\n"):  # ressources externes devenues inutiles
		if l.begins_with("[ext_resource"):
			var id := l.get_slice("id=\"", 1).get_slice("\"", 0)
			if texte.count("ExtResource(\"%s\")" % id) == 0:
				continue
		garde.append(l)
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string("\n".join(garde))
	f.close()


func _sauver(r: Resource, nom: String) -> Resource:
	var chemin := D + nom
	ResourceSaver.save(r, chemin)
	return load(chemin)


func _materiau(nom: String, vent: float, rugosite: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/feuillage.gdshader")
	m.set_shader_parameter("vent", vent)
	m.set_shader_parameter("rugosite", rugosite)
	return _sauver(m, "materiaux/%s.tres" % nom)


func _materiaux() -> void:
	mat_bois = _materiau("bois", 0.0, 0.9)
	mat_feuillage = _materiau("feuillage", 0.05, 0.85)
	mat_pierre = _materiau("pierre", 0.0, 0.95)


## Ajoute une primitive, deplacee par xf et coloree, a un SurfaceTool ; bosse > 0 la rend irreguliere.
func _ajouter(st: SurfaceTool, m: PrimitiveMesh, xf: Transform3D, c: Color, bosse := 0.0) -> void:
	var a := m.get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in idx:
		var p := v[i]
		if bosse > 0.0:
			p += n[i] * bosse * bruit.get_noise_3d(p.x * 40.0 + xf.origin.x * 9.0, p.y * 40.0, p.z * 40.0 + xf.origin.z * 9.0)
		st.set_color(c)
		st.set_normal((xf.basis * n[i]).normalized())
		st.add_vertex(xf * p)


func _surface(mesh: ArrayMesh, morceaux: Array, mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for m in morceaux:
		_ajouter(st, m[0], m[1], m[2], m[3] if m.size() > 3 else 0.0)
	st.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, mat)


func _xf(pos: Vector3, echelle: Vector3, lacet := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, lacet).scaled_local(echelle), pos)


func _cylindre(haut := 1.0, bas := 1.0, segments := 12) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = haut
	c.bottom_radius = bas
	c.height = 1.0
	c.radial_segments = segments
	c.rings = 1
	return c


func _sphere(segments := 14, anneaux := 8) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = segments
	s.rings = anneaux
	return s


## Scene d'objet : maillage a la racine (pour sa nuance d'instance) et, s'il bloque Woinux, un corps statique.
## couches : couches de collision ; les arbres sont aussi sur la couche 3, que la camera evite.
func _objet(nom: String, mesh: Mesh, forme: Shape3D = null, forme_xf := Transform3D.IDENTITY, enfants: Array = [], couches := 1) -> PackedScene:
	var o := MeshInstance3D.new()
	o.name = nom
	o.mesh = _sauver(mesh, "modeles/%s.res" % nom.to_snake_case())
	if forme:
		var corps := StaticBody3D.new()
		corps.name = "Collision"
		corps.collision_layer = couches
		var cs := CollisionShape3D.new()
		cs.name = "Forme"
		cs.shape = forme
		cs.transform = forme_xf
		corps.add_child(cs)
		o.add_child(corps)
	for e in enfants:
		o.add_child(e)
	return _enregistrer(o, D + "objets/%s.tscn" % nom.to_snake_case())


# --- zones de l'action « interagir » (interaction.gd) ---------------------------------

static func zone_souche() -> Interaction:
	var z := Interaction.creer("Assis", "s'asseoir sur la souche", 1.35)
	z.assise = true
	z.en_boucle = true
	return z


static func zone_amanite() -> Interaction:
	return Interaction.creer("Renifler", "renifler l'amanite", 0.9)


static func zone_panneau() -> Interaction:
	return Interaction.creer("Lire", "lire le panneau", 1.4)


static func zone_mare(eau: ShaderMaterial, rayon: float) -> Interaction:
	var z := Interaction.creer("Eclabousser", "faire des ronds dans l'eau", rayon + 0.9)
	z.eau = eau
	return z


func _poteau_forme(rayon: float, h := 2.0) -> CylinderShape3D:
	var f := CylinderShape3D.new()
	f.radius = rayon
	f.height = h
	return f


# --- relief -------------------------------------------------------------------

## Abscisse du chemin a la profondeur z : il part du fond de la clairiere et serpente vers -Z.
func chemin_x(z: float) -> float:
	return 2.4 * sin(-z * 0.13) + 0.6 * sin(-z * 0.37)


func distance_chemin(x: float, z: float) -> float:
	if z > -3.0:
		return Vector2(x - chemin_x(-3.0), z + 3.0).length()
	return absf(x - chemin_x(z))


func distance_mare(x: float, z: float) -> float:
	return Vector2(x - MARE.x, z - MARE.y).length()


## Hauteur du sol : plat dans la clairiere, collines au-dela, creux de la mare.
func hauteur(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	var colline := smoothstep(CLAIRIERE, CLAIRIERE + 14.0, r) * maxf(0.0, 2.6 + 3.2 * bruit.get_noise_2d(x, z))
	var bosses := 0.12 * bruit.get_noise_2d(x * 4.0, z * 4.0) * smoothstep(CLAIRIERE - 2.0, CLAIRIERE + 2.0, r)
	var creux := 0.5 * smoothstep(MARE.z + 0.3, MARE.z - 0.7, distance_mare(x, z))
	var orniere := 0.04 * smoothstep(1.2, 0.3, distance_chemin(x, z))
	return colline + bosses - creux - orniere


func _sol(racine: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 160
	var pas := 2.0 * TERRAIN / n
	for j in n + 1:
		for i in n + 1:
			var x := -TERRAIN + i * pas
			var z := -TERRAIN + j * pas
			var r := Vector2(x, z).length()
			var v := 0.5 + 0.5 * bruit.get_noise_2d(x * 2.5, z * 2.5)
			var c := Color(0.25, 0.43, 0.13).lerp(Color(0.36, 0.53, 0.17), v)
			c = c.lerp(Color(0.18, 0.3, 0.12), smoothstep(CLAIRIERE, CLAIRIERE + 8.0, r) * 0.8)  # sous-bois
			c = c.lerp(Color(0.52, 0.4, 0.27), smoothstep(1.3, 0.6, distance_chemin(x, z)))
			c = c.lerp(Color(0.32, 0.27, 0.18), smoothstep(MARE.z + 0.4, MARE.z - 0.2, distance_mare(x, z)))
			st.set_color(c)
			st.add_vertex(Vector3(x, hauteur(x, z), z))
	for j in n:
		for i in n:
			var a := j * (n + 1) + i
			for k in [a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1]:
				st.add_index(k)
	st.generate_normals()
	var m := ShaderMaterial.new()  # couleur des sommets, pluie et neige : shaders/sol.gdshader
	m.shader = load("res://shaders/sol.gdshader")
	var mesh := st.commit()
	mesh.surface_set_material(0, _sauver(m, "materiaux/sol.tres"))
	var sol := MeshInstance3D.new()
	sol.name = "Sol"
	sol.mesh = _sauver(mesh, "modeles/sol.res")
	racine.add_child(sol)
	# collision : une hauteur par unite ; couche 2 pour que la camera ne vise que le sol
	var hm := HeightMapShape3D.new()
	hm.map_width = 2 * TERRAIN + 1
	hm.map_depth = 2 * TERRAIN + 1
	var data := PackedFloat32Array()
	for z in range(-TERRAIN, TERRAIN + 1):
		for x in range(-TERRAIN, TERRAIN + 1):
			data.append(hauteur(x, z))
	hm.map_data = data
	var corps := StaticBody3D.new()
	corps.name = "Collision"
	corps.collision_layer = 1 | 2
	var cs := CollisionShape3D.new()
	cs.name = "Relief"
	cs.shape = _sauver(hm, "modeles/sol_collision.res")
	corps.add_child(cs)
	sol.add_child(corps)


# --- modeles ------------------------------------------------------------------

func _objets() -> Dictionary:
	var o := {}
	var tronc := _cylindre(0.7, 1.0, 10)
	var cone := _cylindre(0.0, 1.0, 12)
	var boule := _sphere()
	# epiceas : 7 m de haut, a l'echelle 1 ; leur nuance et leur taille varient a chaque copie
	for k in 3:
		var h := 7.0
		var m := ArrayMesh.new()
		_surface(m, [[tronc, _xf(Vector3(0, h * 0.15, 0), Vector3(0.22, h * 0.3, 0.22)), Color(0.33, 0.22, 0.14)]], mat_bois)
		var etages := []
		var vert: Color = [Color(0.09, 0.25, 0.1), Color(0.12, 0.28, 0.09), Color(0.08, 0.22, 0.11)][k]
		for e in 4 + k % 2:
			var rayon := h * (0.3 - 0.055 * e) * (1.0 + 0.08 * k)
			etages.append([cone, _xf(Vector3(0, h * (0.36 + 0.17 * e), 0), Vector3(rayon, h * 0.32, rayon), e), vert.lightened(e * 0.04), 0.03])
		_surface(m, etages, mat_feuillage)
		o["epicea_%d" % (k + 1)] = _objet("Epicea%d" % (k + 1), m, _poteau_forme(0.4), Transform3D(Basis(), Vector3(0, 1, 0)), [], 5)
	# feuillus : 5 m de haut
	for k in 2:
		var h := 5.0
		var m := ArrayMesh.new()
		_surface(m, [[tronc, _xf(Vector3(0, h * 0.3, 0), Vector3(0.28, h * 0.6, 0.28)), Color(0.36, 0.27, 0.19)]], mat_bois)
		var vert: Color = [Color(0.24, 0.45, 0.1), Color(0.36, 0.5, 0.1)][k]
		var touffes := []
		for e in 5:
			var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 0.6), rng.randf_range(-1, 1)) * h * 0.2
			var s := h * rng.randf_range(0.24, 0.33)
			touffes.append([boule, _xf(Vector3(0, h * 0.78, 0) + d, Vector3(s, s * 0.85, s)), vert.lightened(rng.randf() * 0.12), 0.08])
		_surface(m, touffes, mat_feuillage)
		o["feuillu_%d" % (k + 1)] = _objet("Feuillu%d" % (k + 1), m, _poteau_forme(0.45), Transform3D(Basis(), Vector3(0, 1, 0)), [], 5)
	# rochers : 1 m de large
	var caillou := _sphere(12, 7)
	for k in 3:
		var m := ArrayMesh.new()
		var e: Vector3 = [Vector3(0.5, 0.32, 0.4), Vector3(0.5, 0.25, 0.45), Vector3(0.45, 0.38, 0.42)][k]
		_surface(m, [[caillou, _xf(Vector3(0, e.y * 0.6, 0), e), Color(0.52, 0.52, 0.5), 0.12]], mat_pierre)
		o["rocher_%d" % (k + 1)] = _objet("Rocher%d" % (k + 1), m, _poteau_forme(0.48), Transform3D(Basis(), Vector3(0, 1, 0)))
	# galet, sans collision
	var g := ArrayMesh.new()
	_surface(g, [[caillou, _xf(Vector3(0, 0.03, 0), Vector3(0.2, 0.09, 0.15)), Color(0.6, 0.58, 0.54), 0.05]], mat_pierre)
	o["galet"] = _objet("Galet", g)
	# tronc couche : 3,4 m de long, selon X
	var cyl := _cylindre(1.0, 1.0, 14)
	var couche := Basis(Vector3(0, 0, 1), PI / 2)
	var t := ArrayMesh.new()
	_surface(t, [[cyl, Transform3D(couche.scaled_local(Vector3(0.38, 3.4, 0.38)), Vector3(0, 0.34, 0)), Color(0.4, 0.3, 0.2)],
		[cyl, Transform3D(couche.scaled_local(Vector3(0.33, 0.02, 0.33)), Vector3(1.7, 0.34, 0)), Color(0.78, 0.64, 0.45)],
		[cyl, Transform3D(couche.scaled_local(Vector3(0.33, 0.02, 0.33)), Vector3(-1.7, 0.34, 0)), Color(0.78, 0.64, 0.45)]], mat_bois)
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 3.6
	o["tronc"] = _objet("TroncCouche", t, capsule, Transform3D(couche, Vector3(0, 0.34, 0)))
	# souche
	var s := ArrayMesh.new()
	_surface(s, [[cyl, _xf(Vector3(0, 0.25, 0), Vector3(0.55, 0.5, 0.55)), Color(0.42, 0.31, 0.2)],
		[cyl, _xf(Vector3(0, 0.505, 0), Vector3(0.5, 0.01, 0.5)), Color(0.8, 0.66, 0.46)]], mat_bois)
	o["souche"] = _objet("Souche", s, _poteau_forme(0.6), Transform3D(Basis(), Vector3(0, 1, 0)), [zone_souche()])
	# amanite tue-mouches : rouge a points blancs, 20 cm
	var pied := _cylindre(0.8, 1.0, 8)
	var chapeau := SphereMesh.new()
	chapeau.is_hemisphere = true
	chapeau.radial_segments = 16
	chapeau.rings = 6
	var point := _sphere(6, 3)
	var morceaux := [[pied, _xf(Vector3(0, 0.11, 0), Vector3(0.035, 0.22, 0.035)), Color(0.95, 0.93, 0.86)],
		[chapeau, _xf(Vector3(0, 0.2, 0), Vector3(0.13, 0.18, 0.13)), Color(0.82, 0.12, 0.08)]]
	for k in 9:
		var a := TAU * k / 9.0 + rng.randf()
		var hp := rng.randf_range(0.3, 0.8)
		var rp := sqrt(1.0 - hp * hp)
		morceaux.append([point, _xf(Vector3(0, 0.2, 0) + Vector3(cos(a) * rp * 0.13, hp * 0.09, sin(a) * rp * 0.13), Vector3.ONE * 0.013), Color(1, 1, 0.97)])
	var am := ArrayMesh.new()
	_surface(am, morceaux, mat_bois)
	o["champignon"] = _objet("Amanite", am, null, Transform3D.IDENTITY, [zone_amanite()])
	# nenuphar et sa fleur
	var feuille := _cylindre(1.0, 1.0, 16)
	var nm := ArrayMesh.new()
	_surface(nm, [[feuille, _xf(Vector3(0, 0, 0), Vector3(0.3, 0.01, 0.3)), Color(0.28, 0.5, 0.2)]], mat_bois)
	o["nenuphar"] = _objet("Nenuphar", nm)
	# panneau indicateur : poteau, trois planches et leurs textes, modifiables dans panneau.tscn
	o["panneau"] = _panneau()
	return o


func _panneau() -> PackedScene:
	var m := ArrayMesh.new()
	var poteau := _cylindre(0.06 / 0.07, 1.0, 10)
	var planche := BoxMesh.new()
	planche.size = Vector3.ONE
	var morceaux := [[poteau, _xf(Vector3(0, 0.95, 0), Vector3(0.07, 1.9, 0.07)), Color(0.45, 0.33, 0.2)]]
	var textes := []
	for d in [["Arch Linux", -24.0, 1.62, 1.0], ["FreeBSD", 18.0, 1.32, -1.0], ["NetHack", -10.0, 1.02, 1.0]]:
		var lacet := deg_to_rad(d[1])
		var centre: Vector3 = Vector3(0, d[2], 0) + Vector3(cos(lacet), 0, -sin(lacet)) * 0.5 * d[3]
		morceaux.append([planche, Transform3D(Basis(Vector3.UP, lacet).scaled_local(Vector3(1.15, 0.24, 0.05)), centre), Color(0.66, 0.5, 0.32)])
		var l := Label3D.new()
		l.name = d[0].replace(" ", "")
		l.text = d[0]
		l.font_size = 40
		l.pixel_size = 0.004
		l.modulate = Color(0.24, 0.15, 0.08)
		l.outline_size = 0
		l.double_sided = false
		l.transform = Transform3D(Basis(Vector3.UP, lacet), centre + Basis(Vector3.UP, lacet) * Vector3(0, 0, 0.03))
		textes.append(l)
	_surface(m, morceaux, mat_bois)
	return _objet("Panneau", m, _poteau_forme(0.2), Transform3D(Basis(), Vector3(0, 1, 0)), textes + [zone_panneau()])


# --- placement ----------------------------------------------------------------

func _placer(parent: Node3D, scene: PackedScene, nom: String, pos: Vector3, echelle: float, lacet: float, nuance := Color.WHITE) -> Node3D:
	var o: MeshInstance3D = scene.instantiate()
	o.name = nom
	o.transform = Transform3D(Basis(Vector3.UP, lacet).scaled(Vector3.ONE * echelle), pos)
	if nuance != Color.WHITE:
		o.set_instance_shader_parameter("nuance", nuance)
	parent.add_child(o)
	return o


func _groupe(racine: Node3D, nom: String) -> Node3D:
	var g := Node3D.new()
	g.name = nom
	racine.add_child(g)
	return g


## Nuance d'une copie : surtout plus claire ou plus sombre, a peine plus chaude ou plus froide.
func _nuance(ecart: float) -> Color:
	var l := rng.randf_range(1.0 - ecart, 1.0 + ecart)
	var t := rng.randf_range(-0.04, 0.04)
	return Color(l * (1.0 + t), l, l * (1.0 - t))


func _arbres(racine: Node3D, o: Dictionary) -> void:
	var g := _groupe(racine, "Arbres")
	var places: Array[Vector2] = []
	var essais := 0
	while places.size() < 110 and essais < 6000:
		essais += 1
		var r := CLAIRIERE + 0.8 + pow(rng.randf(), 1.5) * 40.0
		var a := rng.randf() * TAU
		var p := Vector2(cos(a), sin(a)) * r
		if distance_chemin(p.x, p.y) < 2.2 or distance_mare(p.x, p.y) < MARE.z + 1.5:
			continue
		if places.any(func(q): return q.distance_to(p) < 2.8):
			continue
		places.append(p)
		var sapin := rng.randf() < 0.6
		var modele: PackedScene = o["epicea_%d" % rng.randi_range(1, 3)] if sapin else o["feuillu_%d" % rng.randi_range(1, 2)]
		var nom := ("Epicea" if sapin else "Feuillu") + str(places.size())
		_placer(g, modele, nom, Vector3(p.x, hauteur(p.x, p.y) - 0.1, p.y), rng.randf_range(0.75, 1.25), rng.randf() * TAU, _nuance(0.12))


func _rochers(racine: Node3D, o: Dictionary) -> void:
	var g := _groupe(racine, "Rochers")
	var n := 0
	for i in 70:
		var gros := i < 10
		var r := rng.randf_range(7.5, 10.5) if gros else rng.randf_range(CLAIRIERE, 45.0)
		var a := rng.randf() * TAU
		var p := Vector2(cos(a), sin(a)) * r
		if distance_chemin(p.x, p.y) < 1.6 or distance_mare(p.x, p.y) < MARE.z + 0.6:
			continue
		n += 1
		var s := rng.randf_range(0.7, 1.5) if gros else rng.randf_range(0.4, 2.0)
		_placer(g, o["rocher_%d" % rng.randi_range(1, 3)], "Rocher%d" % n, Vector3(p.x, hauteur(p.x, p.y) - 0.05, p.y), s, rng.randf() * TAU, _nuance(0.1))


func _mare(racine: Node3D) -> void:
	var mare := _groupe(racine, "Mare")
	mare.position = Vector3(MARE.x, 0, MARE.y)
	var eau := MeshInstance3D.new()
	eau.name = "Eau"
	var plan := PlaneMesh.new()
	plan.size = Vector2.ONE * (MARE.z + 0.5) * 2.0
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/eau.gdshader")
	plan.material = _sauver(m, "materiaux/eau.tres")
	eau.mesh = plan
	eau.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eau.position.y = -0.13
	mare.add_child(eau)
	# Woinux peut y patauger (jeu/patauger.gd)
	var corps := Area3D.new()
	corps.name = "ZoneEau"
	corps.set_script(load("res://jeu/zone_eau.gd"))
	corps.set("surface", eau)
	corps.set("rides", plan.material)
	var cs := CollisionShape3D.new()
	cs.name = "Bord"
	cs.shape = _poteau_forme(MARE.z + 0.2)
	cs.position.y = 1.0
	corps.add_child(cs)
	mare.add_child(corps)
	mare.add_child(zone_mare(m, MARE.z))


func _bois_et_champignons(racine: Node3D, o: Dictionary) -> void:
	var mare: Node3D = racine.get_node("Mare")
	for d in [Vector3(-0.7, 0.3, 1.0), Vector3(0.4, -0.6, 0.85), Vector3(0.6, 0.5, 0.75), Vector3(-0.2, -0.2, 0.6)]:
		_placer(mare, o["nenuphar"], "Nenuphar%d" % (mare.get_child_count() - 1), Vector3(d.x, -0.115, d.y), d.z, rng.randf() * TAU)
	for i in 22:
		var a := TAU * i / 22.0 + rng.randf_range(-0.1, 0.1)
		var p := Vector2(cos(a), sin(a)) * (MARE.z + rng.randf_range(0.0, 0.35))
		_placer(mare, o["galet"], "Galet%d" % (i + 1), Vector3(p.x, hauteur(MARE.x + p.x, MARE.y + p.y), p.y), rng.randf_range(0.7, 1.3), rng.randf() * TAU, _nuance(0.08))
	_placer(racine, o["tronc"], "TroncCouche", Vector3(-5.6, 0, -2.4), 1.0, deg_to_rad(28.0))
	var souche := Vector3(-3.0, 0, -6.2)
	_placer(racine, o["souche"], "Souche", souche, 1.0, 0.4)
	_placer(racine, o["panneau"], "Panneau", Vector3(1.9, 0, -6.4), 1.0, 0.0)
	var g := _groupe(racine, "Champignons")
	for c in [Vector3(0.75, 0.3, 1.0), Vector3(0.95, -0.15, 0.7), Vector3(-0.7, 0.45, 0.8), Vector3(0.3, 0.8, 0.55), Vector3(4.0, 2.5, 0.9), Vector3(4.4, 2.2, 0.6), Vector3(-4.8, 4.6, 0.85)]:
		_placer(g, o["champignon"], "Amanite%d" % (g.get_child_count() + 1), souche + Vector3(c.x, 0, c.y), c.z, rng.randf() * TAU)


func _multimesh(racine: Node3D, nom: String, mesh: Mesh, mat: Material, xfs: Array, couleurs: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i])
		mm.set_instance_color(i, couleurs[i])
	var o := MultiMeshInstance3D.new()
	o.name = nom
	o.multimesh = _sauver(mm, "modeles/%s.res" % nom.to_snake_case())
	o.material_override = mat
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	racine.add_child(o)


func _herbe_et_fleurs(racine: Node3D) -> void:
	# une touffe : trois brins croises ; UV.y donne la hauteur au shader
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		var a := TAU * k / 3.0 + 0.3
		var d := Vector3(cos(a), 0, sin(a))
		var pli := Vector3(-sin(a), 0, cos(a)) * 0.25
		for s in [-1.0, 1.0]:
			var base: Vector3 = d * 0.12 * s
			st.set_uv(Vector2(0, 0))
			st.add_vertex(base - d * 0.05)
			st.set_uv(Vector2(1, 0))
			st.add_vertex(base + d * 0.05)
			st.set_uv(Vector2(0.5, 1))
			st.add_vertex(base * 1.6 + Vector3(0, 1, 0) + pli)
	var herbe := ShaderMaterial.new()
	herbe.shader = load("res://shaders/herbe.gdshader")
	var xfs := []
	var couleurs := []
	while xfs.size() < 9000:
		var r := sqrt(rng.randf()) * 24.0
		var a := rng.randf() * TAU
		var p := Vector2(cos(a), sin(a)) * r
		if distance_chemin(p.x, p.y) < 0.7 or distance_mare(p.x, p.y) < MARE.z + 0.15:
			continue
		var h := rng.randf_range(0.18, 0.42)
		var c := Color(0.3, 0.52, 0.14).lerp(Color(0.45, 0.6, 0.18), 0.5 + 0.5 * bruit.get_noise_2d(p.x * 2.5, p.y * 2.5))
		xfs.append(_xf(Vector3(p.x, hauteur(p.x, p.y) - 0.02, p.y), Vector3.ONE * h, rng.randf() * TAU))
		couleurs.append(c * rng.randf_range(0.9, 1.1))
	_multimesh(racine, "Herbe", st.commit(), _sauver(herbe, "materiaux/herbe.tres"), xfs, couleurs)
	# fleurs des pres : tige et corolle
	var fleur := ArrayMesh.new()
	_surface(fleur, [[_cylindre(1.0, 1.0, 4), _xf(Vector3(0, 0.5, 0), Vector3(0.03, 1.0, 0.03)), Color(0.3, 0.5, 0.18)],
		[_sphere(8, 4), _xf(Vector3(0, 1.0, 0), Vector3(0.18, 0.12, 0.18)), Color.WHITE]], mat_bois)
	var teintes := [Color(0.98, 0.85, 0.2), Color(0.97, 0.97, 0.94), Color(0.62, 0.45, 0.85), Color(0.95, 0.55, 0.7)]
	var mat := ShaderMaterial.new()  # couleur, vent et passage de Woinux : shaders/fleur.gdshader
	mat.shader = load("res://shaders/fleur.gdshader")
	xfs = []
	couleurs = []
	while xfs.size() < 700:
		var r := sqrt(rng.randf()) * (CLAIRIERE + 2.0)
		var a := rng.randf() * TAU
		var p := Vector2(cos(a), sin(a)) * r
		if distance_chemin(p.x, p.y) < 1.0 or distance_mare(p.x, p.y) < MARE.z + 0.3:
			continue
		xfs.append(_xf(Vector3(p.x, hauteur(p.x, p.y), p.y), Vector3.ONE * rng.randf_range(0.15, 0.3), rng.randf() * TAU))
		couleurs.append(teintes[rng.randi() % teintes.size()])
	# la couleur d'instance teinte la corolle ; la tige, verte, est assombrie d'autant : on garde un vert lisible
	_multimesh(racine, "Fleurs", fleur, _sauver(mat, "materiaux/fleurs.tres"), xfs, couleurs)


func _lucioles(racine: Node3D) -> void:
	var p := GPUParticles3D.new()
	p.name = "Lucioles"
	p.amount = 60
	p.lifetime = 8.0
	p.preprocess = 8.0
	p.visibility_aabb = AABB(Vector3(-16, -2, -16), Vector3(32, 6, 32))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(13, 1.2, 13)
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.2
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 180.0
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.4
	pm.turbulence_noise_scale = 3.0
	var fondu := Gradient.new()
	fondu.set_color(0, Color(1, 1, 1, 0))
	fondu.set_color(1, Color(1, 1, 1, 0))
	fondu.add_point(0.25, Color(1, 1, 1, 1))
	fondu.add_point(0.75, Color(1, 1, 1, 1))
	var tex := GradientTexture1D.new()
	tex.gradient = fondu
	pm.color_ramp = tex
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	p.process_material = pm
	p.position = Vector3(0, 1.4, 0)
	var q := QuadMesh.new()
	q.size = Vector2(0.07, 0.07)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1.0, 0.9, 0.45)
	var halo := GradientTexture2D.new()  # point lumineux rond, au bord fondu
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(0.5, 0.5)
	halo.fill_to = Vector2(0.5, 0.0)
	halo.width = 32
	halo.height = 32
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	halo.gradient = g
	m.albedo_texture = halo
	m.emission_enabled = true
	m.emission = Color(1.0, 0.85, 0.35)
	m.emission_energy_multiplier = 3.0
	q.material = m
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	racine.add_child(p)
