class_name Evenement
extends Node3D
## Evenement de saison (fete des chataignes, marche de Noel, chasse aux oeufs...) : ses enfants
## (decor, objets, etals) ne se montrent qu'a sa « saison » (noeud Saisons). Quand elle arrive,
## Woinux l'apprend par une annonce. Ce qu'il y fait est garde dans Partie.evenements, remis a
## zero chaque annee (annee()).

## 0 printemps, 1 ete, 2 automne, 3 hiver.
@export_range(0, 3) var saison := 2
@export var titre := ""
## Annonce a l'arrivee de la saison (vide : aucune).
@export_multiline var annonce := ""
@export var saisons: NodePath = ^"../../Saisons"
## Enfants poses sur le relief au lancement (debut de leur nom) : le terrain n'est pas plat.
@export var poser: PackedStringArray = [&"Poteau", &"Brasero", &"Table", &"Chataigne", &"Chalet", &"Sapin", &"Etal", &"Panneau"]

var actif := false


func _ready() -> void:
	_verifier(true)
	_au_sol.call_deferred()


func _au_sol() -> void:
	var espace := get_world_3d().direct_space_state
	for c in get_children():
		if not c is Node3D or not Array(poser).any(func(p): return String(c.name).begins_with(p)):
			continue
		var n := c as Node3D
		var o := n.global_position
		var r := PhysicsRayQueryParameters3D.create(Vector3(o.x, o.y + 30, o.z), Vector3(o.x, o.y - 30, o.z), 2)
		var i := espace.intersect_ray(r)
		if i:
			n.global_position.y = i.position.y + o.y - global_position.y  # meme hauteur au-dessus du sol


func _saisons() -> Node:
	return get_node_or_null(saisons)


## Numero de l'annee en cours (une annee = quatre saisons).
func annee() -> int:
	var s := _saisons()
	var j: int = maxi(Partie.jour, 0)
	return j / maxi(4 * (s.jours_par_saison if s else 2), 1)


## Etat de l'evenement pour cette annee (dictionnaire garde dans Partie.evenements).
func etat() -> Dictionary:
	var e: Dictionary = Partie.evenements.get(name, {})
	if e.get("annee", -1) != annee():
		e = {"annee": annee()}
		Partie.evenements[name] = e
	return e


func _process(_delta: float) -> void:
	_verifier(false)


func _verifier(debut: bool) -> void:
	var s := _saisons()
	var a: bool = s != null and s.saison() == saison
	if a == actif and not debut:
		return
	actif = a
	visible = a
	for c in get_children():  # hors saison, plus d'interactions ni d'objets a ramasser
		c.process_mode = Node.PROCESS_MODE_INHERIT if a else Node.PROCESS_MODE_DISABLED
		_activer(c, a)
	if a and not debut and annonce != "":
		Partie.annoncer(tr(annonce))
	_change(a)


func _activer(n: Node, a: bool) -> void:
	if n is Area3D:
		n.set_deferred("monitoring", a)
	elif n is CollisionShape3D:
		n.set_deferred("disabled", not a)
	for c in n.get_children():
		_activer(c, a)


## A redefinir : l'evenement commence (a = true) ou finit.
func _change(_a: bool) -> void:
	pass
