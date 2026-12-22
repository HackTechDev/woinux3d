extends SceneTree
## Allege le decor pour les petites cartes graphiques :
## - arbres simplifies au loin : chaque arbre de decor/objets/ recoit un enfant « Lointain »,
##   quelques facettes de la meme couleur, dessine au-dela de « proche » metres a la place
##   du modele complet (visibility_range_begin / end, reglables dans l'inspecteur) ;
## - distance d'affichage de chaque sorte d'objet (visibility_range_end), au-dela de laquelle il
##   n'est plus dessine du tout, cache par la brume.
## L'herbe et les fleurs s'estompent au loin : distances dans decor/materiaux/herbe.tres et fleurs.tres.
## Woinux a deja ses niveaux de detail, crees a l'import de woinux.glb.
##
##   godot --headless --path godot -s outils/optimiser_decor.gd
##
## A relancer apres outils/generer_decor.gd, qui ecrase modeles et objets.

## Distance d'affichage (en metres), par objet.
const DISTANCES := {
	"epicea_1": 85.0, "epicea_2": 85.0, "epicea_3": 85.0, "feuillu_1": 75.0, "feuillu_2": 75.0,
	"rocher_1": 50.0, "rocher_2": 50.0, "rocher_3": 50.0, "souche": 45.0, "tronc_couche": 50.0,
	"panneau": 45.0, "nenuphar": 30.0, "amanite": 22.0, "galet": 18.0,
}
## Au-dela de cette distance, les arbres passent a leur version simplifiee.
const PROCHE := 30.0
const MARGE := 3.0


func _initialize() -> void:
	for nom in DISTANCES:
		var chemin := "res://decor/objets/%s.tscn" % nom
		var ps: PackedScene = load(chemin)
		var o: MeshInstance3D = ps.instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
		var loin := o.get_node_or_null("Lointain") as MeshInstance3D
		if loin:
			o.remove_child(loin)
			loin.free()
		o.visibility_range_end = DISTANCES[nom]
		o.visibility_range_end_margin = MARGE
		if nom.begins_with("epicea") or nom.begins_with("feuillu"):
			var simple := _simplifier(o.mesh, nom.begins_with("epicea"))
			simple = _sauver(simple, "res://decor/modeles/%s_lointain.res" % nom)
			o.visibility_range_end = PROCHE
			var l := MeshInstance3D.new()
			l.name = "Lointain"
			l.mesh = simple
			l.visibility_range_begin = PROCHE
			l.visibility_range_begin_margin = MARGE
			l.visibility_range_end = DISTANCES[nom]
			l.visibility_range_end_margin = MARGE
			o.add_child(l)
			l.owner = o
		if nom.begins_with("feuillu"):  # feuilles caduques : jaunissent et tombent (noeud Saisons)
			o.material_override = load("res://decor/materiaux/feuillage_caduc.tres")
			if o.has_node("Lointain"):
				(o.get_node("Lointain") as MeshInstance3D).material_override = o.material_override
		var n := PackedScene.new()
		n.pack(o)
		print("%-12s jusqu'a %3.0f m%s -> %s" % [nom, DISTANCES[nom], " (simplifie au-dela de %.0f m)" % PROCHE if o.has_node("Lointain") else "", ResourceSaver.save(n, chemin)])
		o.free()
	_nuancer()
	quit()


func _sauver(r: Resource, chemin: String) -> Resource:
	ResourceSaver.save(r, chemin)
	return load(chemin)


## Couleur moyenne des sommets d'une surface.
func _couleur(m: Mesh, s: int) -> Color:
	var c: PackedColorArray = m.surface_get_arrays(s)[Mesh.ARRAY_COLOR]
	var t := Color(0, 0, 0, 0)
	for x in c:
		t += x
	return t / maxf(c.size(), 1.0)


## Version a quelques facettes : boite englobante de chaque surface (tronc, feuillage),
## en cone pour les epiceas, en boule grossiere pour les feuillus.
func _simplifier(m: Mesh, cone: bool) -> ArrayMesh:
	var r := ArrayMesh.new()
	for s in m.get_surface_count():
		var v: PackedVector3Array = m.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
		var b := AABB(v[0], Vector3.ZERO)
		for p in v:
			b = b.expand(p)
		var feuillage := s > 0
		var forme: PrimitiveMesh
		if feuillage and cone:
			var c := CylinderMesh.new()
			c.top_radius = 0.0
			c.bottom_radius = maxf(b.size.x, b.size.z) * 0.5
			c.height = b.size.y
			c.radial_segments = 6
			c.rings = 1
			forme = c
		elif feuillage:
			var sp := SphereMesh.new()
			sp.radius = maxf(b.size.x, b.size.z) * 0.45
			sp.height = b.size.y * 0.95
			sp.radial_segments = 7
			sp.rings = 4
			forme = sp
		else:
			var c := CylinderMesh.new()
			c.top_radius = b.size.x * 0.35
			c.bottom_radius = b.size.x * 0.5
			c.height = b.size.y
			c.radial_segments = 5
			c.rings = 1
			forme = c
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var morceaux := [[forme, Transform3D(Basis(), b.get_center())]]
		if feuillage and cone:  # trois etages, du plus large au plus etroit, comme le sapin proche
			morceaux = []
			for e in 3:
				var c := CylinderMesh.new()
				c.top_radius = 0.0
				c.bottom_radius = maxf(b.size.x, b.size.z) * 0.5 * (1.0 - 0.25 * e)
				c.height = b.size.y * 0.5
				c.radial_segments = 6
				c.rings = 1
				morceaux.append([c, Transform3D(Basis(Vector3.UP, e * 0.5), Vector3(b.get_center().x, b.position.y + b.size.y * (0.25 + 0.25 * e), b.get_center().z))])
		for mo in morceaux:
			var a: Array = (mo[0] as PrimitiveMesh).get_mesh_arrays()
			var xf: Transform3D = mo[1]
			var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			var pts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var nrm: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			for i in idx:
				st.set_normal(xf.basis * nrm[i])
				st.set_color(_couleur(m, s))
				st.add_vertex(xf * pts[i])
		st.commit(r)
		r.surface_set_material(r.get_surface_count() - 1, m.surface_get_material(s))
	return r


## Les arbres places dans la clairiere ont chacun leur nuance : leur version lointaine la reprend.
func _nuancer() -> void:
	var ps: PackedScene = load("res://decor/clairiere.tscn")
	var c: Node3D = ps.instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var n := 0
	for a in c.get_node("Arbres").get_children():
		var l := a.get_node_or_null("Lointain") as GeometryInstance3D
		if l:
			c.set_editable_instance(a, true)  # sans quoi la retouche d'un enfant d'instance n'est pas gardee
			l.set_instance_shader_parameter("nuance", (a as GeometryInstance3D).get_instance_shader_parameter("nuance"))
			n += 1
	var nouveau := PackedScene.new()
	nouveau.pack(c)
	print("nuances reprises sur %d arbres -> %s" % [n, ResourceSaver.save(nouveau, "res://decor/clairiere.tscn")])
	c.free()
