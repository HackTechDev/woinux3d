extends Node3D
## Ecosysteme : la foret vit d'un jour a l'autre.
##   - Les glands oublies de la cueillette (enfants de « cueillette » dont le nom commence par
##     « prefixe_gland ») germent : chaque nouveau jour, chacun a « chance_germer » de devenir une
##     pousse de chene, qui grandit ensuite comme celles du jardin (jeu/jardin.gd).
##   - En automne, les ecureuils enterrent des reserves de glands pres de leur arbre (Partie.reserves).
##     L'hiver, une petite butte (scene « butte ») les trahit dans la neige : y fouiller (F) les
##     deterre. Le reste de l'annee, l'endroit sent seulement les glands.

@export var cueillette: NodePath = ^"../Cueillette"
@export var prefixe_gland := "Gland"
@export_range(0.0, 1.0) var chance_germer := 0.2
@export var jardin: NodePath = ^"../Jardin"
@export var saisons: NodePath = ^"../Saisons"
@export var fouille: NodePath = ^"../Fouille"
@export var ecureuils: Array[NodePath] = [^"../Animaux/Ecureuil"]
## Reserves enterrees par jour d'automne (par ecureuil), et au plus en tout.
@export var reserves_par_jour := 1
@export var reserves_max := 6
## Distance des reserves a l'arbre de l'ecureuil.
@export var distance_min := 1.5
@export var distance_max := 4.5
## Rayon de fouille autour d'une reserve, et glands qu'elle donne.
@export var rayon := 1.4
@export var glands := 3
@export var butte: PackedScene = preload("res://jeu/objets/butte_reserve.tscn")
@export var texte_germe := "Un gland oublié a germé : un jeune chêne pousse dans la clairière."
@export var texte_trouve := "Une réserve d'écureuil ! +%d glands."
@export var texte_pas_hiver := "Ça sent les glands enterrés… L'écureuil les garde pour l'hiver."
@export var titre_page := "Les réserves de l'écureuil"
@export_multiline var texte_page := "En automne, l'écureuil enterre des glands un peu partout pour l'hiver. Il en oublie beaucoup : au printemps, ils germent et deviennent de jeunes chênes. L'écureuil plante ainsi la forêt sans le savoir !"

var _jour := -2


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _ready() -> void:
	var f := get_node_or_null(fouille)
	if f and f.has_signal("fouille_finie"):
		f.fouille_finie.connect(func(_t): fouiller(f._devant()))
	_buttes.call_deferred()


func hiver() -> bool:
	var s := get_node_or_null(saisons)
	return s != null and s.saison() == 3  # Saison.HIVER


func automne() -> bool:
	var s := get_node_or_null(saisons)
	return s != null and s.saison() == 2  # Saison.AUTOMNE


func _process(_delta: float) -> void:
	var j: int = _partie().jour
	if _jour == -2:
		_jour = j
		return
	if j != _jour and j >= 0:
		_jour = j
		nouveau_jour()


## Ce qui change d'un jour a l'autre.
func nouveau_jour() -> void:
	_germer()
	if automne():
		_enterrer()
	_buttes()


func _germer() -> void:
	var c := get_node_or_null(cueillette)
	var ja := get_node_or_null(jardin)
	if c == null or ja == null:
		return
	var p := _partie()
	var germes := 0
	for g in c.get_children():
		if not (g is Node3D) or not String(g.name).begins_with(prefixe_gland) or g.is_queued_for_deletion():
			continue
		var de := rand_from_seed(hash(String(g.name)) + p.jour * 7919)[0] % 1000
		if de >= int(chance_germer * 1000.0):
			continue
		var pos: Vector3 = (g as Node3D).global_position
		if _trop_pres(ja, pos):
			continue
		p.ramasses.append(String(g.get_path()))
		p.plantations.append([pos.x, pos.y - 0.1, pos.z, 0.0])
		g.queue_free()
		germes += 1
	if germes:
		ja._reconstruire()
		p.change.emit()
		p.annoncer(tr(texte_germe))


func _trop_pres(ja: Node, pos: Vector3) -> bool:
	for groupe in [ja.get_node_or_null(ja.arbres), ja]:
		if groupe:
			for t in groupe.get_children():
				if t is Node3D and Vector2(t.global_position.x - pos.x, t.global_position.z - pos.z).length() < ja.ecart * 0.6:
					return true
	return false


func _enterrer() -> void:
	var p := _partie()
	for e in ecureuils:
		var ec := get_node_or_null(e) as Node3D
		if ec == null:
			continue
		var centre: Vector3 = ec.get("place") if ec.get("place") != null else ec.position
		centre = ec.get_parent().to_global(centre) if ec.get_parent() is Node3D else centre
		for k in reserves_par_jour:
			if p.reserves.size() >= reserves_max:
				return
			var r := rand_from_seed(p.jour * 104729 + k * 31 + p.reserves.size())
			var a := float(r[0] % 6283) / 1000.0
			var d := lerpf(distance_min, distance_max, float(rand_from_seed(r[1])[0] % 1000) / 1000.0)
			var pos := centre + Vector3(cos(a), 0, sin(a)) * d
			pos.y = _sol(pos)
			p.reserves.append([pos.x, pos.y, pos.z])
	p.change.emit()


func _sol(pos: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 30, pos + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(q)
	return i.position.y if i else pos.y


## Les buttes des reserves, visibles l'hiver.
func _buttes() -> void:
	for c in get_children():
		c.queue_free()
	if not hiver() or butte == null:
		return
	var i := 0
	for r in _partie().reserves:
		i += 1
		var b: Node3D = butte.instantiate()
		b.name = "Butte%d" % i
		add_child(b)
		b.global_position = Vector3(r[0], r[1], r[2])
		b.rotation.y = r[0] * 3.7


## Woinux a fouille en pos : une reserve est-elle la ? Renvoie true si elle est deterree.
func fouiller(pos: Vector3) -> bool:
	var p := _partie()
	for i in p.reserves.size():
		var r: Array = p.reserves[i]
		if Vector2(r[0] - pos.x, r[2] - pos.z).length() > rayon:
			continue
		if not hiver():
			p.annoncer(tr(texte_pas_hiver))
			return false
		p.reserves.remove_at(i)
		p.panier["gland"] = p.panier.get("gland", 0) + glands
		p.change.emit()
		p.annoncer(tr(texte_trouve) % glands)
		p.decouvrir("reserve_ecureuil", titre_page, texte_page)
		_buttes()
		return true
	return false
