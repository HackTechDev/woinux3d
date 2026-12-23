extends Node3D
## Tux, rival de course : enfant d'une course (jeu/course.gd : parcours de fanions, ou piste de
## luge). Il attend pres du depart ; avec E (son Interaction), Woinux accepte son defi. Des que
## Woinux passe le fanion Depart, Tux court de fanion en fanion (a plat ventre sur la neige pour la
## luge). Il va un peu plus vite quand il est distance, un peu moins quand il mene : la course reste
## serree. Battre Tux rapporte des glands.

@export var vitesse := 2.4
## Ecart de vitesse (en part de « vitesse ») selon qu'il est derriere ou devant Woinux.
@export_range(0.0, 1.0) var elastique := 0.25
## A plat ventre (course de luge) plutot que debout.
@export var a_plat := false
## Recul derriere le fanion Depart, ou il attend.
@export var attente := Vector3(1.6, 0, -1.2)
@export var masque_sol := 3
@export var glands := 3
@export var joueur: NodePath = ^"../../Joueur"
@export var texte_defi := "Tux te défie ! Passe le fanion Départ quand tu es prêt."
@export var texte_tux_gagne := "Tux est arrivé le premier ! Revanche ?"
@export var texte_victoire := "Tu as battu Tux ! +%d glands."
@export var texte_tux_premier := "Tux franchit l'arrivée…"

enum Etat { REPOS, DEFI, COURSE, ARRIVE }
var etat := Etat.REPOS
var cible := 0  # fanion vise
var tux_premier := false
var _t := 0.0
var _course: Node


func _ready() -> void:
	add_to_group("regardable")
	_course = get_parent()
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): defier())
	_revenir.call_deferred()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _fanions() -> Array:
	return _course.fanions if _course and "fanions" in _course else []


func defier() -> void:
	if etat == Etat.COURSE:
		return
	etat = Etat.DEFI
	tux_premier = false
	_revenir()
	_partie().annoncer(tr(texte_defi))


func _revenir() -> void:
	var f := _fanions()
	if f.is_empty():
		return
	var d: Node3D = f[0]
	var vers: Vector3 = (f[1] as Node3D).global_position - d.global_position if f.size() > 1 else Vector3.FORWARD
	vers.y = 0.0
	var b := Basis.looking_at(vers.normalized() if vers.length() > 0.01 else Vector3.FORWARD, Vector3.UP)
	global_position = d.global_position + b * attente
	_au_sol()
	rotation.y = atan2(vers.x, vers.z)


func _au_sol() -> void:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 4, global_position + Vector3.DOWN * 30, masque_sol)
	var j := get_node_or_null(joueur) as CollisionObject3D
	if j:
		q.exclude = [j.get_rid()]
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if r:
		global_position.y = r.position.y


func _process(delta: float) -> void:
	_t += delta
	var ouverte: bool = _course == null or not ("ouverte" in _course) or _course.ouverte
	visible = ouverte
	if not ouverte:
		etat = Etat.REPOS
		return
	var c := get_node_or_null("Manchot") as Node3D
	if c:
		if a_plat and etat == Etat.COURSE:
			c.rotation = Vector3(-1.35, 0, sin(_t * 8.0) * 0.08)
			c.position.y = 0.15
		else:
			var cadence := 9.0 if etat == Etat.COURSE else 2.2
			c.rotation = Vector3(0, 0, sin(_t * cadence) * (0.14 if etat == Etat.COURSE else 0.06))
			c.position.y = absf(sin(_t * cadence)) * (0.05 if etat == Etat.COURSE else 0.02)
	match etat:
		Etat.DEFI:
			if _course.en_course:
				etat = Etat.COURSE
				cible = 1
		Etat.COURSE:
			_courir(delta)
		Etat.ARRIVE:
			if not _course.en_course:
				_fin()


func _courir(delta: float) -> void:
	var f := _fanions()
	if not _course.en_course:
		_fin()
		return
	if cible >= f.size():
		etat = Etat.ARRIVE
		tux_premier = true
		_partie().annoncer(tr(texte_tux_premier))
		return
	# elastique : Tux compare son avance a celle de Woinux (fanions passes)
	var ecart: int = (cible - 1) - (_course.prochain - 1)
	var v := vitesse * (1.0 - elastique * clampf(ecart, -1, 1))
	var but: Vector3 = (f[cible] as Node3D).global_position
	var d := but - global_position
	d.y = 0.0
	var pas := v * delta
	if d.length() <= pas:
		global_position.x = but.x
		global_position.z = but.z
		cible += 1
	else:
		global_position += d.normalized() * pas
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, delta * 8.0))
	_au_sol()


func _fin() -> void:
	var f := _fanions()
	var woinux_arrive: bool = _course.prochain >= f.size()
	if woinux_arrive:
		if tux_premier:
			_partie().annoncer(tr(texte_tux_gagne))
		else:
			var p := _partie()
			p.panier["gland"] = p.panier.get("gland", 0) + glands
			p.change.emit()
			p.annoncer(tr(texte_victoire) % glands)
	etat = Etat.REPOS
	_revenir()
