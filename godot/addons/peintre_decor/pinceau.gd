@tool
class_name PinceauDecor
extends RefCounted
## Pose et efface les elements du decor sur le sol de la clairiere (decor/clairiere.tscn) :
## arbres et rochers sont des copies des scenes de decor/objets/, fleurs et herbe des touffes
## des MultiMesh Fleurs et Herbe. Utilise par le greffon « Peintre de decor » ; sans editeur, il
## sert aussi a des outils ou des tests.

## Par outil : ou poser, quels modeles, ecart minimum entre deux elements, echelle et nuance.
const OUTILS := {
	"Épicéas": {"groupe": "Arbres", "prefixe": "Epicea", "ecart": 2.8, "echelle": Vector2(0.75, 1.25), "nuance": 0.12,
		"modeles": ["res://decor/objets/epicea_1.tscn", "res://decor/objets/epicea_2.tscn", "res://decor/objets/epicea_3.tscn"]},
	"Feuillus": {"groupe": "Arbres", "prefixe": "Feuillu", "ecart": 2.8, "echelle": Vector2(0.75, 1.25), "nuance": 0.12,
		"modeles": ["res://decor/objets/feuillu_1.tscn", "res://decor/objets/feuillu_2.tscn"]},
	"Rochers": {"groupe": "Rochers", "prefixe": "Rocher", "ecart": 1.3, "echelle": Vector2(0.5, 1.4), "nuance": 0.1,
		"modeles": ["res://decor/objets/rocher_1.tscn", "res://decor/objets/rocher_2.tscn", "res://decor/objets/rocher_3.tscn"]},
	"Fleurs": {"multimesh": "Fleurs", "ecart": 0.3, "echelle": Vector2(0.15, 0.3),
		"couleurs": [Color(0.98, 0.85, 0.2), Color(0.97, 0.97, 0.94), Color(0.62, 0.45, 0.85), Color(0.95, 0.55, 0.7)]},
	"Herbe": {"multimesh": "Herbe", "ecart": 0.15, "echelle": Vector2(0.18, 0.42),
		"couleurs": [Color(0.3, 0.52, 0.14), Color(0.38, 0.56, 0.16), Color(0.45, 0.6, 0.18)]},
}

var racine: Node3D
var relief: Relief
var rng := RandomNumberGenerator.new()
## Groupe d'origine de chaque objet efface, pour le remettre en place a l'annulation.
var parents := {}


func _init(clairiere: Node3D) -> void:
	racine = clairiere
	relief = Relief.new(clairiere)
	rng.randomize()


## Point du sol vise par un rayon (camera), ou Vector3.INF s'il ne touche pas le terrain.
func toucher_sol(origine: Vector3, direction: Vector3) -> Vector3:
	var pas := 0.5
	var p := origine
	var avant := p
	for i in 800:
		p = origine + direction * pas * i
		if absf(p.x) > 60.0 or absf(p.z) > 60.0:
			if i > 0 and (absf(avant.x) <= 60.0 and absf(avant.z) <= 60.0):
				return Vector3.INF
			avant = p
			continue
		if p.y <= relief.hauteur(p.x, p.z):
			var a := avant
			var b := p
			for k in 12:  # affine entre le dernier point au-dessus et le premier en dessous
				var m := (a + b) / 2.0
				if m.y <= relief.hauteur(m.x, m.z):
					b = m
				else:
					a = m
			return Vector3(b.x, relief.hauteur(b.x, b.z), b.z)
		avant = p
	return Vector3.INF


func _points(centre: Vector3, rayon: float, nombre: int) -> Array[Vector2]:
	var r: Array[Vector2] = []
	for i in nombre:
		var a := rng.randf() * TAU
		r.append(Vector2(centre.x, centre.z) + Vector2(cos(a), sin(a)) * sqrt(rng.randf()) * rayon)
	return r


## Pose jusqu'a « nombre » elements de l'outil dans le cercle. Renvoie les noeuds crees (arbres,
## rochers), deja ajoutes a la scene ; pour fleurs et herbe, renvoie [] (le MultiMesh est modifie).
func peindre(outil: String, centre: Vector3, rayon: float, nombre: int) -> Array[Node3D]:
	var o: Dictionary = OUTILS[outil]
	if o.has("multimesh"):
		_peindre_touffes(o, centre, rayon, nombre)
		return []
	var groupe := racine.get_node(o.groupe) as Node3D
	var places: Array[Vector2] = []
	for g in ["Arbres", "Rochers"]:
		for n in racine.get_node(g).get_children():
			places.append(Vector2(n.position.x, n.position.z))
	var crees: Array[Node3D] = []
	for p in _points(centre, rayon, nombre):
		if places.any(func(q): return q.distance_to(p) < o.ecart):
			continue
		places.append(p)
		var modele: PackedScene = load(o.modeles[rng.randi() % o.modeles.size()])
		var n: GeometryInstance3D = modele.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
		n.name = _nom_libre(groupe, o.prefixe)
		var e := rng.randf_range(o.echelle.x, o.echelle.y)
		n.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * e), Vector3(p.x, relief.hauteur(p.x, p.y) - 0.08, p.y))
		var l := rng.randf_range(1.0 - o.nuance, 1.0 + o.nuance)
		var t := rng.randf_range(-0.04, 0.04)
		var nuance := Color(l * (1.0 + t), l, l * (1.0 - t))
		n.set_instance_shader_parameter("nuance", nuance)
		groupe.add_child(n)
		n.owner = racine
		var loin := n.get_node_or_null("Lointain") as GeometryInstance3D
		if loin:  # la version lointaine reprend la nuance (enfant d'instance : il doit etre editable)
			racine.set_editable_instance(n, true)
			loin.set_instance_shader_parameter("nuance", nuance)
		crees.append(n)
	return crees


func _nom_libre(groupe: Node, prefixe: String) -> String:
	var i := groupe.get_child_count() + 1
	while groupe.has_node(prefixe + str(i)):
		i += 1
	return prefixe + str(i)


## Etat d'un MultiMesh (nombre, transformations, couleurs), pour l'annulation.
static func etat(mm: MultiMesh) -> Dictionary:
	var xfs: Array[Transform3D] = []
	var cs: Array[Color] = []
	for i in mm.instance_count:
		xfs.append(mm.get_instance_transform(i))
		cs.append(mm.get_instance_color(i) if mm.use_colors else Color.WHITE)
	return {"xfs": xfs, "couleurs": cs}


static func retablir(mm: MultiMesh, e: Dictionary) -> void:
	var xfs: Array = e.xfs
	var cs: Array = e.couleurs
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i])
		if mm.use_colors:
			mm.set_instance_color(i, cs[i])


func multimesh(nom: String) -> MultiMesh:
	var n := racine.get_node_or_null(nom) as MultiMeshInstance3D
	return n.multimesh if n else null


func _peindre_touffes(o: Dictionary, centre: Vector3, rayon: float, nombre: int) -> void:
	var mm := multimesh(o.multimesh)
	if not mm:
		return
	var e := etat(mm)
	var xfs: Array = e.xfs
	var cs: Array = e.couleurs
	var proches: Array[Vector2] = []
	for x in xfs:
		var q := Vector2(x.origin.x, x.origin.z)
		if q.distance_to(Vector2(centre.x, centre.z)) < rayon + o.ecart:
			proches.append(q)
	var ajout := 0
	for p in _points(centre, rayon, nombre):
		if proches.any(func(q): return q.distance_to(p) < o.ecart):
			continue
		proches.append(p)
		var s := rng.randf_range(o.echelle.x, o.echelle.y)
		xfs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(p.x, relief.hauteur(p.x, p.y) - 0.02, p.y)))
		var c: Color = o.couleurs[rng.randi() % o.couleurs.size()]
		cs.append(c * rng.randf_range(0.92, 1.08))
		ajout += 1
	if ajout:
		retablir(mm, e)


## Efface dans le cercle : arbres, rochers et autres objets poses (noeuds retires de la scene et
## renvoyes, pour l'annulation), fleurs et herbe.
func effacer(centre: Vector3, rayon: float, objets := true, touffes := true) -> Array[Node3D]:
	var c := Vector2(centre.x, centre.z)
	var retires: Array[Node3D] = []
	if objets:
		for g in ["Arbres", "Rochers"]:
			for n in racine.get_node(g).get_children():
				if Vector2(n.position.x, n.position.z).distance_to(c) < rayon:
					parents[n] = n.get_parent()
					n.get_parent().remove_child(n)
					retires.append(n)
	if touffes:
		for nom in ["Fleurs", "Herbe"]:
			var mm := multimesh(nom)
			if not mm:
				continue
			var e := etat(mm)
			var garde := {"xfs": [] as Array[Transform3D], "couleurs": [] as Array[Color]}
			for i in e.xfs.size():
				var x: Transform3D = e.xfs[i]
				if Vector2(x.origin.x, x.origin.z).distance_to(c) >= rayon:
					garde.xfs.append(x)
					garde.couleurs.append(e.couleurs[i])
			if garde.xfs.size() != e.xfs.size():
				retablir(mm, garde)
	return retires
