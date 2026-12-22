extends Node3D
## Construction : avec l'action « construire » (B), Woinux choisit un objet obtenu au troc parmi
## les « constructibles » (jeu/constructions/*.tres) ; son apercu transparent le suit, pose au sol
## devant lui. « interagir » (E) le pose, « construire » passe a l'objet suivant, « fouiller » (F)
## range l'objet pose le plus proche, Echap arrete. Les objets poses sont enfants de ce noeud et
## gardes dans la sauvegarde (Partie.constructions : [nom, x, y, z, angle]).

@export var constructibles: Array[Constructible] = []
@export var main: NodePath = ^".."
@export var joueur: NodePath = ^"../Joueur"
## Etiquette d'aide pendant la construction.
@export var affichage: NodePath = ^"../Interface/Construction"
## Rayon ou l'on peut ranger un objet pose.
@export var rayon_rangement := 2.5
## On ne construit pas plus loin du centre de la clairiere.
@export var limite := 55.0
## Transparence de l'apercu (0 : opaque).
@export_range(0.0, 1.0) var transparence := 0.55

var actif := false
var choix := 0
var _apercu: Node3D


func _ready() -> void:
	_restaurer.call_deferred()
	_afficher()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


static func id(c: Constructible) -> String:
	return c.resource_path.get_file().get_basename()


## Les constructibles obtenus.
func disponibles() -> Array[Constructible]:
	var p := _partie()
	return constructibles.filter(func(c: Constructible): return c.scene and (c.objet == "" or p.objets.has(c.objet)))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("construire"):
		if not actif:
			commencer()
		else:
			suivant()
	elif actif and event.is_action_pressed("interagir"):
		poser()
	elif actif and event.is_action_pressed("fouiller"):
		ranger()
	elif actif and event.is_action_pressed("ui_cancel"):
		arreter()
	else:
		return
	get_viewport().set_input_as_handled()


func commencer() -> void:
	var m := get_node_or_null(main)
	if m and m.has_method("disponible") and not m.disponible():
		return
	if disponibles().is_empty():
		_partie().annoncer(tr("Rien à construire : échangez d'abord un banc, un cabanon, une lanterne ou un nichoir au village."))
		return
	actif = true
	choix = clampi(choix, 0, disponibles().size() - 1)
	_creer_apercu()


func suivant() -> void:
	var d := disponibles()
	if d.is_empty():
		return
	choix = (choix + 1) % d.size()
	_creer_apercu()


func arreter() -> void:
	actif = false
	if _apercu:
		_apercu.queue_free()
		_apercu = null
	_afficher()


func _creer_apercu() -> void:
	if _apercu:
		_apercu.queue_free()
	var c: Constructible = disponibles()[choix]
	_apercu = c.scene.instantiate()
	_apercu.name = "Apercu"
	_apercu.process_mode = Node.PROCESS_MODE_DISABLED
	for n in _apercu.find_children("*", "CollisionObject3D", true, false):
		n.queue_free()
	for n in _apercu.find_children("*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).transparency = transparence
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for n in _apercu.find_children("*", "Light3D", true, false):
		n.visible = false
	add_child(_apercu)
	_placer_apercu()
	_afficher()


## Ou poser : devant Woinux, au sol, tourne vers lui. Renvoie [position, angle, possible].
func emplacement() -> Array:
	var j := get_node_or_null(joueur) as Node3D
	if j == null:
		return [Vector3.ZERO, 0.0, false]
	var devant := Vector3(sin(j.rotation.y), 0, cos(j.rotation.y))
	var d := disponibles()
	var p := j.global_position + devant * (d[choix].distance if choix < d.size() else 2.2)
	var r := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 30.0, p + Vector3.DOWN * 30.0, 2)
	var i: Dictionary = get_world_3d().direct_space_state.intersect_ray(r)
	if i:
		p.y = i.position.y
	var ok: bool = not i.is_empty() and Vector2(p.x, p.z).length() < limite
	return [p, j.rotation.y + PI, ok]


func _placer_apercu() -> void:
	if _apercu:
		var e: Array = emplacement()
		_apercu.global_position = e[0]
		_apercu.rotation.y = e[1]


func _process(_delta: float) -> void:
	if actif:
		_placer_apercu()


## Pose l'objet choisi devant Woinux. Renvoie le noeud pose (null si impossible).
func poser() -> Node3D:
	var d := disponibles()
	if d.is_empty():
		return null
	var c: Constructible = d[choix]
	var e: Array = emplacement()
	if not e[2]:
		_partie().annoncer(tr("Impossible de construire ici."))
		return null
	var p := _partie()
	var deja: Array = p.constructions.filter(func(x): return x[0] == id(c))
	if deja.size() >= maxi(c.nombre_max, 1):  # on deplace le plus ancien
		var vieux = deja[0]
		p.constructions.erase(vieux)
	var pos: Vector3 = e[0]
	p.constructions.append([id(c), pos.x, pos.y, pos.z, e[1]])
	p.change.emit()
	_reconstruire()
	p.annoncer(tr("Posé : %s !") % tr(c.nom))
	return get_child(get_child_count() - 1) if get_child_count() else null


## Range l'objet pose le plus proche de Woinux (il pourra etre repose).
func ranger() -> bool:
	var j := get_node_or_null(joueur) as Node3D
	var p := _partie()
	var meilleur := -1
	var dmin := rayon_rangement
	for i in p.constructions.size():
		var x: Array = p.constructions[i]
		var dd := Vector2(x[1] - j.global_position.x, x[3] - j.global_position.z).length()
		if dd < dmin:
			dmin = dd
			meilleur = i
	if meilleur < 0:
		return false
	p.constructions.remove_at(meilleur)
	p.change.emit()
	_reconstruire()
	p.annoncer(tr("Objet rangé."))
	return true


func _restaurer() -> void:
	_reconstruire()


## Recree les objets poses d'apres Partie.constructions.
func _reconstruire() -> void:
	for n in get_children():
		if n != _apercu:
			remove_child(n)
			n.queue_free()
	var par_id := {}
	for c in constructibles:
		par_id[id(c)] = c
	var compte := {}
	for x in _partie().constructions:
		var c: Constructible = par_id.get(x[0])
		if c == null or c.scene == null:
			continue
		var n: Node3D = c.scene.instantiate()
		compte[x[0]] = compte.get(x[0], 0) + 1
		n.name = "%s%d" % [String(x[0]).to_pascal_case(), compte[x[0]]]
		add_child(n)
		n.global_position = Vector3(x[1], x[2], x[3])
		n.rotation.y = x[4]
	if _apercu:
		move_child(_apercu, -1)


func _afficher() -> void:
	var l := get_node_or_null(affichage) as Label
	if l == null:
		return
	if not actif or disponibles().is_empty():
		l.text = ""
		return
	var m := get_node_or_null(main)
	var t := func(a: String) -> String: return m._touche(a) if m and m.has_method("_touche") else a
	var c: Constructible = disponibles()[choix]
	l.text = tr("Construire : %s   %s poser   %s suivant   %s ranger   Échap finir") % [tr(c.nom), t.call("interagir"), t.call("construire"), t.call("fouiller")]
