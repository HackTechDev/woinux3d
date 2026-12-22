extends Node3D
## Tir aux pommes de pin, au village : au stand (Interaction enfant Stand), E lance une partie.
## Woinux se place au pas de tir (enfant PasDeTir), vise avec les touches pour tourner et lance des
## pommes de pin (« lancer », X, ou E) sur les cibles de bois (enfants de Cibles, des RigidBody3D)
## posees sur l'etagere. Une cible penchee de plus de « inclinaison » est renversee. Toutes a terre :
## le nombre de lancers est compare au record (Partie.records.tir, le plus petit gagne).

@export var main: NodePath = ^".."
@export var pomme: PackedScene = preload("res://jeu/objets/pomme_de_pin.tscn")
@export var affichage: NodePath = ^"../Interface/Tir"
## Pommes de pin par partie, et duree maximale.
@export var lancers := 10
@export var duree := 60.0
## Vitesse du lancer, angle vers le haut (degres), et vitesse de visee (degres par seconde).
@export var vitesse_lancer := 9.0
@export var angle_lancer := 18.0
@export var virage := 50.0
## Masse d'une pomme lancee (kg), assez lourde pour renverser une cible.
@export var masse_pomme := 0.4
## Ou la pomme part, dans le repere de Woinux.
@export var depart_pomme := Vector3(0, 1.1, 0.6)
## Une cible est renversee au-dela de cette inclinaison (degres).
@export var inclinaison := 40.0
## Geste de Woinux en lancant (dans personnage/animations/).
@export var animation_lancer := "Saluer"

var en_cours := false
var restants := 0
var temps := 0.0
var _attente := -1.0  # apres le dernier lancer, le temps que les cibles tombent
var _cibles: Array[RigidBody3D] = []
var _places: Array[Transform3D] = []
var _pommes: Array[Node3D] = []


func _ready() -> void:
	for c in get_node("Cibles").get_children():
		if c is RigidBody3D:
			_cibles.append(c)
			_places.append(c.global_transform)
			c.freeze = true
	var s := get_node_or_null("Stand")
	if s:
		s.declenchee.connect(func(_j): commencer())
	_afficher()


func _main() -> Node:
	return get_node_or_null(main)


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func renversees() -> int:
	var n := 0
	for i in _cibles.size():
		var c := _cibles[i]
		if rad_to_deg(c.global_basis.y.angle_to(Vector3.UP)) > inclinaison or c.global_position.y < _places[i].origin.y - 0.4:
			n += 1
	return n


func commencer() -> void:
	var m := _main()
	if en_cours or m == null:
		return
	m._finir_interaction()
	for i in _cibles.size():  # les cibles reviennent sur l'etagere
		var c := _cibles[i]
		c.freeze = true
		c.global_transform = _places[i]
		c.linear_velocity = Vector3.ZERO
		c.angular_velocity = Vector3.ZERO
		c.set_deferred("freeze", false)
	for p in _pommes:
		if is_instance_valid(p):
			p.queue_free()
	_pommes.clear()
	var pas := get_node_or_null("PasDeTir") as Node3D
	if pas:
		m.joueur.global_position = pas.global_position
		m.joueur.rotation.y = pas.global_rotation.y
		m.joueur.velocity = Vector3.ZERO
	m.camera_angle = m.joueur.rotation.y + PI  # la camera derriere Woinux
	m.commandes_bloquees = true
	en_cours = true
	restants = lancers
	temps = 0.0
	_attente = -1.0
	_partie().annoncer(tr("Renverse les %d cibles avec %d pommes de pin (%s) !") % [_cibles.size(), lancers, m._touche("lancer")])
	_afficher()


func _unhandled_input(event: InputEvent) -> void:
	if not en_cours or event.is_echo():
		return
	if event.is_action_pressed("lancer") or event.is_action_pressed("interagir"):
		lancer()
	elif event.is_action_pressed("ui_cancel"):
		finir()
	else:
		return
	get_viewport().set_input_as_handled()


## Lance une pomme de pin devant Woinux. Renvoie la pomme (null s'il n'en reste plus).
func lancer() -> RigidBody3D:
	var m := _main()
	if not en_cours or restants <= 0 or m == null:
		return null
	restants -= 1
	var j: CharacterBody3D = m.joueur
	var p: RigidBody3D = pomme.instantiate()
	p.name = "Pomme%d" % (lancers - restants)
	add_child(p)
	p.mass = masse_pomme
	p.global_position = j.global_transform * depart_pomme
	p.add_collision_exception_with(j)
	var devant := Vector3(sin(j.rotation.y), 0, cos(j.rotation.y))
	var a := deg_to_rad(angle_lancer)
	p.linear_velocity = (devant * cos(a) + Vector3.UP * sin(a)) * vitesse_lancer
	p.angular_velocity = devant.cross(Vector3.UP) * -8.0
	_pommes.append(p)
	m._jouer(animation_lancer)
	if restants == 0:
		_attente = 2.5
	_afficher()
	return p


func _process(delta: float) -> void:
	if not en_cours:
		return
	var m := _main()
	temps += delta
	if m:  # viser : Woinux tourne sur place
		m.joueur.rotation.y += Input.get_axis("tourner_droite", "tourner_gauche") * deg_to_rad(virage) * delta
		m.camera_angle = lerp_angle(m.camera_angle, m.joueur.rotation.y + PI, minf(1.0, 4.0 * delta))
	if _attente >= 0.0:
		_attente -= delta
	if renversees() >= _cibles.size() or temps >= duree or (_attente >= 0.0 and _attente < 0.01) or (restants == 0 and _attente < 0.0):
		finir()
	_afficher()


func finir() -> void:
	if not en_cours:
		return
	en_cours = false
	var m := _main()
	if m:
		m.commandes_bloquees = false
		m._jouer(m.animation_arret)
	var n := renversees()
	var utilises := lancers - restants
	var p := _partie()
	if n >= _cibles.size():
		var ancien: float = p.records.get("tir", 0.0)
		if p.battre_record("tir", utilises):
			p.annoncer(tr("Toutes les cibles à terre en %d lancers : nouveau record !") % utilises)
		else:
			p.annoncer(tr("Toutes les cibles à terre en %d lancers (record : %d).") % [utilises, int(ancien)])
	else:
		p.annoncer(tr("Tir terminé : %d cibles sur %d.") % [n, _cibles.size()])
	_afficher()


func _afficher() -> void:
	var l := get_node_or_null(affichage) as Label
	if l == null:
		return
	if not en_cours:
		l.text = ""
		return
	l.text = tr("Tir : %d/%d cibles   %d pommes   %d s") % [renversees(), _cibles.size(), restants, maxi(0, ceili(duree - temps))]
