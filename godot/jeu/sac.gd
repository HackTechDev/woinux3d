extends Node
## Sac d'objets de Woinux : la lanterne qu'il tient la nuit, le parapluie qu'il ouvre sous la
## pluie, sa canne a peche quand il peche... Chaque objet est une ressource ObjetSac (« objets »,
## dans jeu/sac/) ; il le sort tout seul quand il en a besoin, s'il l'a et ne l'a pas range.
## Le panneau du sac (touche « sac », interface/sac.tscn) montre les objets et permet de ranger
## ou de ressortir chacun. Sous le parapluie, la pluie ne le lave ni ne l'attriste (jeu/boue.gd,
## jeu/humeur.gd) ; avec sa canne, la zone verte de la peche est plus large (jeu/menu_peche.gd).

@export var objets: Array[ObjetSac] = []
@export var squelette: NodePath = ^"../Woinux/Squelette/Skeleton3D"
@export var scene: NodePath = ^"../.."
@export var meteo: NodePath = ^"../../Meteo"
@export var menu_peche: NodePath = ^"../../Interface/Peche"
## Zone verte de la peche multipliee par ce facteur avec sa canne.
@export var bonus_canne := 1.3

var en_main: ObjetSac = null
var _modeles := {}  # id -> Node3D


func _ready() -> void:
	add_to_group("sac")
	_accrocher.call_deferred()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _accrocher() -> void:
	var sq := get_node_or_null(squelette) as Skeleton3D
	if sq == null:
		return
	for o in objets:
		if o.modele == null or _modeles.has(o.id):
			continue
		var b := BoneAttachment3D.new()
		b.name = "Sac_" + o.id
		b.bone_name = o.os
		sq.add_child(b)
		var m := o.modele.instantiate() as Node3D
		m.position = o.position
		b.add_child(m)
		m.visible = false
		_modeles[o.id] = m


func a(o: ObjetSac) -> bool:
	return _partie().objets.has(o.id)


func est_range(o: ObjetSac) -> bool:
	return _partie().sac_ranges.has(o.id)


func utilisable(id: String) -> bool:
	for o in objets:
		if o.id == id:
			return a(o) and not est_range(o)
	return false


## Ranger un objet dans le sac (il ne le sort plus), ou le ressortir.
func basculer(o: ObjetSac) -> void:
	var p := _partie()
	if est_range(o):
		p.sac_ranges.remove_at(p.sac_ranges.find(o.id))
	else:
		p.sac_ranges.append(o.id)
	p.change.emit()


func besoin(o: ObjetSac) -> bool:
	match o.quand:
		"nuit":
			var h: float = _partie().heure
			return h >= o.debut or h < o.fin
		"pluie":
			var m := get_node_or_null(meteo)
			return m != null and m.temps == 1
		"peche":
			var mp := get_node_or_null(menu_peche) as CanvasItem
			return mp != null and mp.visible
	return false


## Sous le parapluie ouvert.
func abrite() -> bool:
	return en_main != null and en_main.quand == "pluie"


func peche_avec_canne() -> bool:
	return en_main != null and en_main.quand == "peche"


func _process(_delta: float) -> void:
	var choisi: ObjetSac = null
	for o in objets:  # le premier qui sert, dans l'ordre de la liste
		if a(o) and not est_range(o) and besoin(o):
			choisi = o
			break
	en_main = choisi
	for id in _modeles:
		_modeles[id].visible = choisi != null and choisi.id == id
	if choisi and _modeles.has(choisi.id):
		# l'objet suit la main mais reste droit (la lanterne pend, le parapluie se tient debout),
		# tourne seulement comme Woinux, puis incline de « rotation_degres »
		var m: Node3D = _modeles[choisi.id]
		var corps := get_parent() as Node3D
		var cap := Basis(Vector3.UP, corps.global_rotation.y) if corps else Basis()
		m.global_basis = cap * Basis.from_euler(choisi.rotation_degres * PI / 180.0)
