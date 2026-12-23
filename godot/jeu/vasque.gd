@tool
extends Node3D
## Vasque de rochers au pied de la cascade : une eau profonde ou Woinux nage sous l'eau
## (Joueur/Mouvements). Le muret de rochers (« Rochers », MultiMesh et collisions sous « Muret »)
## est genere en anneau autour du centre ; l'echelle enfant permet d'y monter, et un galet nacre
## (« Tresor ») attend au fond. Rayon, hauteur et profondeur se reglent dans l'inspecteur.

@export var rayon := 2.8:
	set(v):
		rayon = v
		_construire()
## Hauteur de l'eau au-dessus du sol (le fond est le relief).
@export var profondeur := 2.6:
	set(v):
		profondeur = v
		_construire()
@export var epaisseur := 0.9:
	set(v):
		epaisseur = v
		_construire()
## Hauteur du muret au-dessus de l'eau.
@export var rebord := 0.35:
	set(v):
		rebord = v
		_construire()
@export var graine := 3:
	set(v):
		graine = v
		_construire()
@export var poser := true
@export_group("Tresor")
@export var cle := "vasque:tresor"
@export var truffes := 3
@export var titre := "La vasque de la cascade"
@export var texte := "Au fond de la vasque, Woinux a trouvé un galet nacré. Retenir son souffle, c'est un peu comme un logiciel libre qu'on lit en profondeur : plus on plonge, plus on découvre."
@export var texte_trouve := "Un galet nacré au fond de l'eau ! +%d truffes"


func _ready() -> void:
	add_to_group("eau_profonde")
	_construire()
	if not Engine.is_editor_hint():
		if poser:
			_poser.call_deferred()
		var t := get_node_or_null("Tresor/Zone") as Area3D
		if t:
			t.body_entered.connect(_tresor)


func _poser() -> void:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(q)
	if i:
		global_position.y = i.position.y
	var t := get_node_or_null("Tresor") as Node3D
	if t:
		var q2 := PhysicsRayQueryParameters3D.create(t.global_position + Vector3.UP * 5, t.global_position + Vector3.DOWN * 10, 2)
		var j := get_world_3d().direct_space_state.intersect_ray(q2)
		if j:
			t.global_position.y = j.position.y + 0.08
	var p := _partie()
	if t and p and p.ramasses.has(cle):
		t.visible = false


func _partie() -> Node:
	return get_tree().root.get_node_or_null("Partie") if is_inside_tree() else null


## Hauteur (globale) de la surface de l'eau.
func surface() -> float:
	return global_position.y + profondeur


## Le point est-il dans l'eau de la vasque ?
func contient(p: Vector3) -> bool:
	var d := Vector2(p.x - global_position.x, p.z - global_position.z).length()
	return d < rayon - 0.2 and p.y < surface() and p.y > global_position.y - 1.0


## Ramene un point a l'interieur de la vasque (sans traverser le muret).
func retenir(p: Vector3, marge: float) -> Vector3:
	var d := Vector2(p.x - global_position.x, p.z - global_position.z)
	var r := rayon - marge
	if d.length() > r:
		d = d.normalized() * r
		p.x = global_position.x + d.x
		p.z = global_position.z + d.y
	return p


func _tresor(corps: Node3D) -> void:
	var p := _partie()
	var t := get_node_or_null("Tresor") as Node3D
	if not corps is CharacterBody3D or p == null or p.ramasses.has(cle) or t == null or not t.visible:
		return
	p.ramasses.append(cle)
	t.visible = false
	p.panier["truffe"] = p.panier.get("truffe", 0) + truffes
	p.change.emit()
	p.annoncer(tr(texte_trouve) % truffes)
	p.decouvrir("vasque", titre, texte)


func _construire() -> void:
	if not is_inside_tree():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	var h := profondeur + rebord
	var tour := TAU * (rayon + epaisseur * 0.5)
	var n := maxi(8, int(tour / 0.9))
	var mm := get_node_or_null("Rochers") as MultiMeshInstance3D
	if mm and mm.multimesh:
		var couches := maxi(1, int(ceil(h / 0.7)))
		mm.multimesh.instance_count = 0
		mm.multimesh.use_colors = true
		mm.multimesh.instance_count = n * couches
		for c in couches:
			for i in n:
				var a := TAU * (i + 0.5 * (c % 2)) / n
				var r := rayon + epaisseur * 0.5 + rng.randf_range(-0.08, 0.08)
				var y := minf((c + 0.5) * h / couches, h - 0.3)
				var s := Vector3(rng.randf_range(0.55, 0.7), h / couches * 0.75 + 0.15, rng.randf_range(0.5, 0.65))
				var b := Basis(Vector3.UP, -a + rng.randf_range(-0.3, 0.3)).scaled(s)
				mm.multimesh.set_instance_transform(c * n + i, Transform3D(b, Vector3(cos(a) * r, y, sin(a) * r)))
				var g := rng.randf_range(0.42, 0.6)
				mm.multimesh.set_instance_color(c * n + i, Color(g, g * 0.97, g * 0.9))
	var murs := get_node_or_null("Muret") as StaticBody3D
	if murs == null:
		return
	for c in murs.get_children():
		murs.remove_child(c)
		c.free()
	for i in n:
		var a := TAU * i / n
		var r := rayon + epaisseur * 0.5
		var f := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(epaisseur, h + 1.0, tour / n + 0.12)
		f.shape = bx
		f.transform = Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * r, (h - 1.0) * 0.5, sin(a) * r))
		murs.add_child(f)
	var eau := get_node_or_null("Eau") as MeshInstance3D
	if eau:
		eau.position.y = profondeur
		if eau.mesh is CylinderMesh:
			(eau.mesh as CylinderMesh).top_radius = rayon + 0.05
			(eau.mesh as CylinderMesh).bottom_radius = rayon + 0.05
	var vol := get_node_or_null("Volume") as MeshInstance3D
	if vol and vol.mesh is CylinderMesh:
		vol.position.y = profondeur * 0.5 - 0.5
		(vol.mesh as CylinderMesh).height = profondeur + 1.0
		(vol.mesh as CylinderMesh).top_radius = rayon + 0.04
		(vol.mesh as CylinderMesh).bottom_radius = rayon + 0.04
	var e := get_node_or_null("Echelle") as Node3D
	if e:
		e.position = Vector3(rayon + epaisseur + 0.25, 0, 0)
		e.rotation.y = PI / 2  # dos au muret, tournee vers l'exterieur
		if "hauteur" in e:
			e.hauteur = h
