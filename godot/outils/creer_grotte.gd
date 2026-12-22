extends SceneTree
## Cree lieux/grotte.tscn : une grotte de schiste a l'est des rochers des Ardennes. C'est une voute
## creuse posee sur le relief, ouverte vers les rochers ; dedans, des stalagmites, des cristaux et
## un vieux coffre. Elle est chargee par le noeud Lieux/Grotte de la scene principale, et le script
## jeu/grotte.gd y fait la nuit (les lucioles attrapees eclairent alors Woinux).
##
##   godot --headless --path godot -s outils/creer_grotte.gd
##
## Attention : le relancer ecrase lieux/grotte.tscn et donc les retouches faites dans l'editeur.

const CENTRE := Vector2(50.0, -28.0)
## Demi-largeurs de la voute (x, z) et hauteur ; direction de l'entree (vers les rochers).
const RX := 6.2
const RZ := 7.2
const RY := 4.2
const ENTREE := Vector2(-10.0, 5.0)
## Demi-ouverture de l'entree (radians) et hauteur (part de la voute, 0..1).
const LARGEUR_ENTREE := 0.27
const HAUTEUR_ENTREE := 0.68

var relief: Relief
var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	rng.seed = 1830
	var clairiere: Node = load("res://decor/clairiere.tscn").instantiate()
	relief = Relief.new(clairiere)
	var r := Node3D.new()
	r.name = "Grotte"
	r.set_script(load("res://jeu/grotte.gd"))
	var voute := MeshInstance3D.new()
	voute.name = "Voute"
	voute.mesh = _voute()
	ResourceSaver.save(voute.mesh, "res://lieux/modeles/grotte_voute.res")
	voute.mesh = load("res://lieux/modeles/grotte_voute.res")
	r.add_child(voute)
	var corps := StaticBody3D.new()
	corps.name = "Collision"
	corps.collision_layer = 5  # comme les arbres : la camera ne traverse pas la paroi
	voute.add_child(corps)
	var cs := CollisionShape3D.new()
	cs.name = "Forme"
	cs.shape = voute.mesh.create_trimesh_shape()
	(cs.shape as ConcavePolygonShape3D).backface_collision = true  # on la heurte aussi du dedans
	corps.add_child(cs)
	var y0 := relief.hauteur(CENTRE.x, CENTRE.y)
	# interieur : la zone ou il fait noir
	var zone := Area3D.new()
	zone.name = "Interieur"
	zone.monitorable = false
	zone.position = Vector3(CENTRE.x, y0, CENTRE.y)
	r.add_child(zone)
	var f := CollisionShape3D.new()
	f.name = "Forme"
	var cy := CylinderShape3D.new()
	cy.radius = RX - 0.9
	cy.height = RY
	f.shape = cy
	f.position.y = RY / 2.0
	f.scale = Vector3(1, 1, RZ / RX)
	zone.add_child(f)
	var schiste := _mat(Color(0.33, 0.34, 0.38), 0.9)
	for i in 7:  # stalagmites, le long des parois
		var a := rng.randf() * TAU
		if absf(wrapf(a - atan2(ENTREE.x, ENTREE.y), -PI, PI)) < 0.8:
			continue
		var p := CENTRE + Vector2(sin(a) * RX, cos(a) * RZ) * rng.randf_range(0.55, 0.75)
		var hh := rng.randf_range(0.5, 1.4)
		var m := CylinderMesh.new()
		m.top_radius = 0.02
		m.bottom_radius = hh * 0.22
		m.height = hh
		m.radial_segments = 7
		m.rings = 1
		m.material = schiste
		var s := MeshInstance3D.new()
		s.name = "Stalagmite%d" % (i + 1)
		s.mesh = m
		s.position = Vector3(p.x, relief.hauteur(p.x, p.y) + hh / 2.0 - 0.05, p.y)
		r.add_child(s)
	for i in 5:  # stalactites, au plafond
		var p := CENTRE + Vector2(rng.randf_range(-0.5, 0.5) * RX, rng.randf_range(-0.5, 0.5) * RZ)
		var hh := rng.randf_range(0.4, 0.9)
		var m := CylinderMesh.new()
		m.top_radius = hh * 0.18
		m.bottom_radius = 0.02
		m.height = hh
		m.radial_segments = 7
		m.rings = 1
		m.material = schiste
		var s := MeshInstance3D.new()
		s.name = "Stalactite%d" % (i + 1)
		s.mesh = m
		var k := 1.0 - Vector2((p.x - CENTRE.x) / RX, (p.y - CENTRE.y) / RZ).length_squared()
		s.position = Vector3(p.x, y0 + RY * sqrt(maxf(k, 0.0)) - hh / 2.0 - 0.15, p.y)
		r.add_child(s)
	# cristaux qui luisent au fond
	var fond := CENTRE - ENTREE.normalized() * RZ * 0.6
	var cristaux := Node3D.new()
	cristaux.name = "Cristaux"
	cristaux.position = Vector3(fond.x, relief.hauteur(fond.x, fond.y), fond.y)
	r.add_child(cristaux)
	var mc := _mat(Color(0.55, 0.4, 0.95), 0.2)
	mc.emission_enabled = true
	mc.emission = Color(0.45, 0.3, 1.0)
	mc.emission_energy_multiplier = 1.6
	for i in 6:
		var m := PrismMesh.new()
		var hh := rng.randf_range(0.25, 0.6)
		m.size = Vector3(0.14, hh, 0.14)
		m.material = mc
		var c := MeshInstance3D.new()
		c.name = "Cristal%d" % (i + 1)
		c.mesh = m
		c.position = Vector3(rng.randf_range(-0.5, 0.5), hh / 2.0 - 0.05, rng.randf_range(-0.4, 0.4))
		c.rotation = Vector3(rng.randf_range(-0.4, 0.4), rng.randf() * TAU, rng.randf_range(-0.4, 0.4))
		cristaux.add_child(c)
	var lueur := OmniLight3D.new()
	lueur.name = "Lueur"
	lueur.light_color = Color(0.6, 0.45, 1.0)
	lueur.light_energy = 0.6
	lueur.omni_range = 2.5
	lueur.position.y = 0.5
	cristaux.add_child(lueur)
	# le coffre, a cote des cristaux
	var cp := fond + Vector2(-ENTREE.y, ENTREE.x).normalized() * 1.3
	var coffre: Node3D = load("res://jeu/objets/coffre.tscn").instantiate()
	coffre.name = "Coffre"
	coffre.position = Vector3(cp.x, relief.hauteur(cp.x, cp.y), cp.y)
	coffre.rotation.y = atan2(ENTREE.x, ENTREE.y)
	r.add_child(coffre)
	_proprietaire(r, r)
	var ps := PackedScene.new()
	ps.pack(r)
	print("grotte -> ", ResourceSaver.save(ps, "res://lieux/grotte.tscn"), " (sol %.2f)" % y0)
	r.free()
	clairiere.free()
	quit()


func _mat(c: Color, rugosite: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rugosite
	return m


func _proprietaire(n: Node, r: Node) -> void:
	for c in n.get_children():
		c.owner = r
		_proprietaire(c, r)


## La voute : une demi-ellipsoide bosselee, posee sur le relief, avec une entree vers les rochers.
## Les deux faces sont dessinees (on la voit du dehors et du dedans).
## L'herbe et les fleurs sous la voute ont ete retirees du decor (outils/peintre : PinceauDecor).
func _voute() -> ArrayMesh:
	var na := 40
	var nb := 12
	var bruit := FastNoiseLite.new()
	bruit.seed = 7
	bruit.frequency = 0.45
	var dir_entree := atan2(ENTREE.x, ENTREE.y)
	var pts := []
	for j in nb + 1:
		var ligne := []
		var phi := lerpf(-0.12, PI / 2.0, float(j) / nb)
		for i in na:
			var th := TAU * i / na
			var x := CENTRE.x + sin(th) * RX * cos(phi)
			var z := CENTRE.y + cos(th) * RZ * cos(phi)
			var b := 1.0 + 0.12 * bruit.get_noise_3d(sin(th) * 3.0, phi * 3.0, cos(th) * 3.0)
			x = CENTRE.x + (x - CENTRE.x) * b
			z = CENTRE.y + (z - CENTRE.y) * b
			var sol := relief.hauteur(x, z) - 0.4
			var y := sol + (RY + 0.4) * maxf(sin(phi), 0.0) * b
			if j == nb:  # le sommet : un seul point
				x = CENTRE.x
				z = CENTRE.y
				y = relief.hauteur(CENTRE.x, CENTRE.y) + RY
			ligne.append(Vector3(x, y, z))
		pts.append(ligne)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in nb:
		var phi := lerpf(-0.12, PI / 2.0, (j + 0.5) / nb)
		for i in na:
			var th := TAU * (i + 0.5) / na
			if absf(wrapf(th - dir_entree, -PI, PI)) < LARGEUR_ENTREE and sin(phi) < HAUTEUR_ENTREE * cos(absf(wrapf(th - dir_entree, -PI, PI)) / LARGEUR_ENTREE * 0.9):
				continue  # l'entree
			var a: Vector3 = pts[j][i]
			var b: Vector3 = pts[j][(i + 1) % na]
			var c: Vector3 = pts[j + 1][(i + 1) % na]
			var d: Vector3 = pts[j + 1][i]
			var teinte := Color(0.34, 0.33, 0.33) * rng.randf_range(0.85, 1.1)
			teinte.a = 1.0
			for t in [[a, c, b], [a, d, c]]:
				if (t[1] - t[0]).cross(t[2] - t[0]).length() < 0.0001:
					continue
				st.set_color(teinte)
				for v in t:
					st.add_vertex(v)
	st.generate_normals()
	var m := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.92
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.surface_set_material(0, mat)
	return m
