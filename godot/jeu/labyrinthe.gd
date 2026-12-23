@tool
extends Node3D
## Labyrinthe de haies, pres du village : un labyrinthe parfait (un seul chemin entre deux cases)
## tire de « graine », de « colonnes » x « lignes » cases. Entrer (zone Entree) lance le chrono ;
## atteindre le coffre au centre l'arrete, garde le meilleur temps (Partie.records.labyrinthe) et,
## la premiere fois, ouvre le tresor. Changer la graine ou la taille dans l'inspecteur redessine
## le labyrinthe (aussi dans l'editeur). Les haies (MultiMesh « Haies » et leurs collisions) sont
## regenerees, pas enregistrees dans la scene.

@export var graine := 7:
	set(v):
		graine = v
		_dessiner()
@export_range(3, 15) var colonnes := 8:
	set(v):
		colonnes = v
		_dessiner()
@export_range(3, 15) var lignes := 6:
	set(v):
		lignes = v
		_dessiner()
@export var taille_case := 1.9:
	set(v):
		taille_case = v
		_dessiner()
@export var hauteur := 1.6
@export var epaisseur := 0.45
## Les haies s'enfoncent un peu dans le sol, pour suivre les bosses.
@export var enfoncement := 0.3
@export var affichage: NodePath = ^"../Interface/Labyrinthe"
@export var record := "labyrinthe"
## Tresor de la premiere fois.
@export var truffes := 2
@export var collection: NodePath = ^"../Cartes"
@export var texte_depart := "Le chrono tourne : trouve le coffre au centre du labyrinthe !"
@export var texte_record := "Le coffre ! Nouveau record : %s."
@export var texte_arrivee := "Le coffre ! %s (record %s)."
@export var texte_tresor := "Le coffre contient %d truffes et une carte !"

var en_cours := false
var chrono := 0.0
var murs: Array[Rect2] = []  # murs (dans le plan x, z local)


func _ready() -> void:
	_dessiner()
	if Engine.is_editor_hint():
		return
	var e := get_node_or_null("Entree") as Area3D
	if e:
		e.body_entered.connect(_entree)
	var c := get_node_or_null("Coffre/Zone") as Area3D
	if c:
		c.body_entered.connect(_coffre)
	_afficher()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


## Case (colonne, ligne) -> centre local.
func centre(c: int, l: int) -> Vector3:
	return Vector3((c - colonnes * 0.5 + 0.5) * taille_case, 0, (l - lignes * 0.5 + 0.5) * taille_case)


## Labyrinthe parfait par parcours en profondeur : murs restants.
func _generer() -> void:
	murs.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	# murs[x][y] : mur est (d) et sud (b) de chaque case
	var est := []
	var sud := []
	var vu := []
	for c in colonnes:
		est.append([]); sud.append([]); vu.append([])
		for l in lignes:
			est[c].append(true); sud[c].append(true); vu[c].append(false)
	var pile: Array[Vector2i] = [Vector2i(0, lignes / 2)]
	vu[0][lignes / 2] = true
	while pile:
		var p: Vector2i = pile.back()
		var voisins: Array[Vector2i] = []
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + d
			if q.x >= 0 and q.y >= 0 and q.x < colonnes and q.y < lignes and not vu[q.x][q.y]:
				voisins.append(q)
		if voisins.is_empty():
			pile.pop_back()
			continue
		var q: Vector2i = voisins[rng.randi() % voisins.size()]
		var d := q - p
		if d.x == 1: est[p.x][p.y] = false
		elif d.x == -1: est[q.x][q.y] = false
		elif d.y == 1: sud[p.x][p.y] = false
		else: sud[q.x][q.y] = false
		vu[q.x][q.y] = true
		pile.append(q)
	var s := taille_case
	var x0 := -colonnes * 0.5 * s
	var z0 := -lignes * 0.5 * s
	# bords (entree a l'ouest, sur la ligne du milieu)
	for c in colonnes:
		murs.append(Rect2(x0 + c * s, z0, s, 0))
		murs.append(Rect2(x0 + c * s, z0 + lignes * s, s, 0))
	for l in lignes:
		if l != lignes / 2:
			murs.append(Rect2(x0, z0 + l * s, 0, s))
		murs.append(Rect2(x0 + colonnes * s, z0 + l * s, 0, s))
	for c in colonnes:
		for l in lignes:
			if est[c][l] and c < colonnes - 1:
				murs.append(Rect2(x0 + (c + 1) * s, z0 + l * s, 0, s))
			if sud[c][l] and l < lignes - 1:
				murs.append(Rect2(x0 + c * s, z0 + (l + 1) * s, s, 0))


func _dessiner() -> void:
	if not is_inside_tree():
		return
	_generer()
	var mi := get_node_or_null("Haies") as MultiMeshInstance3D
	if mi and mi.multimesh:
		var mm := mi.multimesh
		mm.instance_count = 0
		mm.instance_count = murs.size()
		for i in murs.size():
			mm.set_instance_transform(i, _transformation(murs[i]))
	var corps := get_node_or_null("Murs") as StaticBody3D
	if corps:
		for c in corps.get_children():
			corps.remove_child(c)
			c.free()
		for r in murs:
			var f := CollisionShape3D.new()
			var b := BoxShape3D.new()
			b.size = Vector3(maxf(r.size.x, epaisseur), hauteur, maxf(r.size.y, epaisseur))
			f.shape = b
			f.transform = Transform3D(Basis(), _transformation(r).origin)
			corps.add_child(f)  # pas de proprietaire : regenere
	var co := get_node_or_null("Coffre") as Node3D
	if co:
		co.position = centre(colonnes / 2, lignes / 2)
	var e := get_node_or_null("Entree") as Node3D
	if e:
		e.position = centre(0, lignes / 2) + Vector3(-taille_case * 0.5, 0, 0)
	if not Engine.is_editor_hint():
		_au_sol.call_deferred()


## Pose chaque haie, le coffre et l'entree sur le relief (couche 2).
func _au_sol() -> void:
	var espace := get_world_3d().direct_space_state
	var sol := func(local: Vector3) -> float:
		var g := to_global(Vector3(local.x, 0, local.z))
		var q := PhysicsRayQueryParameters3D.create(g + Vector3.UP * 30, g + Vector3.DOWN * 30, 2)
		var r := espace.intersect_ray(q)
		return to_local(r.position).y if r else 0.0
	var mi := get_node_or_null("Haies") as MultiMeshInstance3D
	var corps := get_node_or_null("Murs") as StaticBody3D
	for i in murs.size():
		var t := _transformation(murs[i])
		t.origin.y += sol.call(t.origin) - enfoncement
		if mi and mi.multimesh and i < mi.multimesh.instance_count:
			mi.multimesh.set_instance_transform(i, t)
		if corps and i < corps.get_child_count():
			(corps.get_child(i) as Node3D).position = t.origin
	for n: NodePath in [^"Coffre", ^"Entree"]:
		var x := get_node_or_null(n) as Node3D
		if x:
			x.position.y = sol.call(x.position)


## Un mur (rectangle de largeur nulle) -> boite de haie (taille par l'echelle de la boite unite).
func _transformation(r: Rect2) -> Transform3D:
	var long := maxf(r.size.x, r.size.y) + epaisseur
	var dims := Vector3(long, hauteur, epaisseur) if r.size.x > 0.0 else Vector3(epaisseur, hauteur, long)
	var c := Vector3(r.position.x + r.size.x * 0.5, hauteur * 0.5, r.position.y + r.size.y * 0.5)
	return Transform3D(Basis().scaled(dims), c)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if en_cours and not get_tree().paused:
		chrono += delta
		_afficher()


func _entree(corps: Node3D) -> void:
	if not (corps is CharacterBody3D) or en_cours:
		return
	en_cours = true
	chrono = 0.0
	var co := get_node_or_null("Coffre")
	if co and co.has_method("fermer"):
		co.fermer()
	_partie().annoncer(tr(texte_depart))


func _coffre(corps: Node3D) -> void:
	if not (corps is CharacterBody3D) or not en_cours:
		return
	en_cours = false
	var p := _partie()
	var ancien: float = p.records.get(record, 0.0)
	var t := _temps(chrono)
	if p.battre_record(record, chrono):
		p.annoncer(tr(texte_record) % t)
	else:
		p.annoncer(tr(texte_arrivee) % [t, _temps(ancien)])
	var co := get_node_or_null("Coffre")
	if co and co.has_method("ouvrir"):
		co.ouvrir()
	if not p.ramasses.has("labyrinthe:tresor"):
		p.ramasses.append("labyrinthe:tresor")
		p.panier["truffe"] = p.panier.get("truffe", 0) + truffes
		var c := get_node_or_null(collection)
		if c and c.has_method("au_hasard"):
			var carte = c.au_hasard()
			if carte:
				c.donner(carte)
		p.change.emit()
		p.annoncer(tr(texte_tresor) % truffes)
	_afficher()


func _afficher() -> void:
	var l := get_node_or_null(affichage) as Label
	if l:
		l.text = (tr("Labyrinthe %s") % _temps(chrono)) if en_cours else ""


static func _temps(s: float) -> String:
	return "%d:%04.1f" % [int(s / 60.0), fmod(s, 60.0)]
