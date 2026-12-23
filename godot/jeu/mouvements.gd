extends Node
## Nouveaux mouvements de Woinux, chacun prend la main (Main.pilote) le temps qu'il dure :
## - nager sous l'eau dans une eau profonde (groupe « eau_profonde », jeu/vasque.gd) : Z/S avancer
##   et reculer, Q/D tourner, Espace remonter, C plonger ; le souffle dure « souffle » secondes,
##   puis il remonte de lui-meme ; a la surface pres du bord, Espace le fait sortir ;
## - grimper aux echelles (groupe « echelles », jeu/echelle.gd) : face a l'une, Z le fait monter,
##   S descendre ; en haut il passe par-dessus ;
## - se suspendre aux branches (groupe « branches », jeu/branche.gd) : il en attrape une en sautant
##   dessous ; Q/D pour avancer le long, S pour lacher, Espace pour sauter en avant.

enum Etat { AUCUN, NAGE, ECHELLE, BRANCHE }
## Noms des gestes en cours (Main.geste), pour que les autres actions attendent.
const GESTES: Array[StringName] = [
	&"",
	&"Nager",
	&"Grimper",
	&"Suspendu",
]

@export var scene: NodePath = ^"../.."
@export var woinux: NodePath = ^"../Woinux"
@export var ecran_eau: NodePath = ^"../../Interface/SousLEau"
@export var patauger: NodePath = ^"../Patauger"
@export_group("Nage")
@export var vitesse_nage := 2.2
@export var vitesse_verticale := 1.6
## Il flotte doucement vers la surface quand on ne fait rien.
@export var flottaison := 0.35
@export var souffle := 14.0
@export var animation_nage := "Marcher"
## Inclinaison du corps sous l'eau, en degres.
@export var inclinaison := 65.0
@export var elan_sortie := 6.5
@export_group("Echelle")
@export var vitesse_echelle := 1.2
@export var animation_echelle := "Marcher"
@export_group("Branche")
@export var vitesse_branche := 1.1
## Distance entre le haut de la tete et la branche pour l'attraper.
@export var prise := 0.6
@export var taille := 1.9
@export var animation_branche := "Sauter"
@export var invite_nage := "Souffle %s   Espace remonter · C plonger"
@export var invite_surface := "Espace : sortir de l'eau · C plonger"
@export var invite_echelle := "Z monter · S descendre"
@export var invite_branche := "Q D avancer · S lâcher · Espace sauter"

var etat := Etat.AUCUN
var air := 0.0
var _eau: Node3D = null
var _echelle: Node3D = null
var _branche: Node3D = null
var _t_branche := 0.0
var _recharge := 0.0
@onready var _scene: Node = get_node(scene)
@onready var _corps: CharacterBody3D = get_parent()


func _ready() -> void:
	air = souffle
	_ecran(false)


func _physics_process(delta: float) -> void:
	_recharge = maxf(0.0, _recharge - delta)
	if etat == Etat.AUCUN:
		air = minf(souffle, air + delta * 3.0)
		if _scene.pilote == null and _scene.mode == 2 and not _scene.en_pause and _recharge <= 0.0:
			_detecter()
	_ecran(_camera_sous_l_eau())


func _detecter() -> void:
	var p := _corps.global_position
	for v in get_tree().get_nodes_in_group("eau_profonde"):
		if v.contient(p) and p.y + 0.9 < v.surface():
			_commencer(Etat.NAGE, v)
			return
	if _scene.saut != 0:
		for b in get_tree().get_nodes_in_group("branches"):
			var t: float = b.projeter(p)
			var q: Vector3 = b.point(t)
			var tete := p.y + taille
			if Vector2(q.x - p.x, q.z - p.z).length() < 0.7 and tete > q.y - prise and tete < q.y + 0.4:
				_commencer(Etat.BRANCHE, b)
				_t_branche = t
				return
	elif Input.is_action_pressed("avancer"):
		var devant := Vector3(sin(_corps.rotation.y), 0, cos(_corps.rotation.y))
		for e in get_tree().get_nodes_in_group("echelles"):
			var pied: Vector3 = e.pied()
			if Vector2(pied.x - p.x, pied.z - p.z).length() < 0.6 and absf(pied.y - p.y) < 0.8 and devant.dot(e.vers()) > 0.6:
				_commencer(Etat.ECHELLE, e)
				return


func _commencer(e: Etat, objet: Node3D) -> void:
	etat = e
	_eau = objet if e == Etat.NAGE else null
	_echelle = objet if e == Etat.ECHELLE else null
	_branche = objet if e == Etat.BRANCHE else null
	_scene.pilote = self
	_scene.saut = 0
	_scene.allure = 0.0
	_corps.velocity = Vector3.ZERO
	match e:
		Etat.NAGE:
			_scene.geste = GESTES[Etat.NAGE]
			_scene.anim.speed_scale = 0.6
			_scene._jouer(animation_nage)
			var pt := get_node_or_null(patauger)
			if pt and "mouille" in pt:
				pt.mouille = 1.0
		Etat.ECHELLE:
			_scene.geste = GESTES[Etat.ECHELLE]
			_corps.rotation.y = atan2(objet.vers().x, objet.vers().z)
			var pied: Vector3 = objet.pied()
			_corps.global_position = Vector3(pied.x, _corps.global_position.y, pied.z)
			_scene._jouer(animation_echelle)
		Etat.BRANCHE:
			_scene.geste = GESTES[Etat.BRANCHE]
			_scene._jouer(animation_branche)
			_scene.anim.speed_scale = 0.0


func finir() -> void:
	if _scene.pilote != self:
		etat = Etat.AUCUN
		return
	etat = Etat.AUCUN
	_scene.pilote = null
	_scene.geste = ""
	_scene.allure = 0.0
	_scene.sens = 1.0
	_scene.anim.speed_scale = 1.0
	_scene._jouer(_scene.animation_arret)
	_pencher(0.0, 1.0)
	_recharge = 0.4


## Appele par Main a chaque image tant que Woinux est pilote.
func piloter(delta: float) -> void:
	if _scene.en_pause:
		return
	match etat:
		Etat.NAGE:
			_nager(delta)
		Etat.ECHELLE:
			_grimper(delta)
		Etat.BRANCHE:
			_suspendre(delta)
		_:
			finir()


func _nager(delta: float) -> void:
	var v := _eau
	var p := _corps.global_position
	var surface: float = v.surface()
	var tete_dehors := p.y + 1.2 >= surface
	var marche := Input.get_axis("reculer", "avancer")
	var tourne := Input.get_axis("tourner_droite", "tourner_gauche")
	_corps.rotation.y += tourne * 2.2 * delta
	var devant := Vector3(sin(_corps.rotation.y), 0, cos(_corps.rotation.y))
	var monte := 0.0
	if Input.is_action_pressed("sauter"):
		monte = 1.0
	if Input.is_action_pressed("glisser"):
		monte = -1.0
	air = minf(souffle, air + delta * 4.0) if tete_dehors else maxf(0.0, air - delta)
	if air <= 0.0:
		monte = 1.0  # a bout de souffle, il remonte
	var vy := monte * vitesse_verticale if monte != 0.0 else flottaison
	var vise := p + devant * marche * vitesse_nage * delta
	vise.y = clampf(p.y + vy * delta, v.global_position.y - 0.4, surface - 1.05)
	vise = v.retenir(vise, 0.55)
	# ne pas traverser le fond (relief)
	var q := PhysicsRayQueryParameters3D.create(vise + Vector3.UP * 3.0, vise + Vector3.DOWN * 3.0, 2)
	var i := _corps.get_world_3d().direct_space_state.intersect_ray(q)
	if i:
		vise.y = maxf(vise.y, i.position.y + 0.05)
	_corps.global_position = vise
	_pencher(inclinaison if not tete_dehors or marche != 0.0 else 15.0, 6.0 * delta)
	_scene.anim.speed_scale = 0.5 + absf(marche) * 0.5
	var bords: bool = Vector2(p.x - v.global_position.x, p.z - v.global_position.z).length() > v.rayon - 1.1
	if tete_dehors:
		_scene.invite.text = tr(invite_surface)
		if Input.is_action_just_pressed("sauter") and bords:
			# il se hisse sur le rebord
			var dehors: Vector3 = (Vector3(p.x, 0, p.z) - Vector3(v.global_position.x, 0, v.global_position.z)).normalized()
			_corps.rotation.y = atan2(dehors.x, dehors.z)
			finir()
			_corps.global_position.y = surface + v.rebord + 0.05
			_corps.global_position += dehors * 0.6
			_corps.velocity = dehors * 1.5 + Vector3.UP * 1.0
			return
	else:
		var n := ceili(air / souffle * 5.0)
		_scene.invite.text = tr(invite_nage) % ("●".repeat(n) + "○".repeat(5 - n))
	if not v.contient(_corps.global_position + Vector3.UP * 0.1):
		finir()


func _grimper(delta: float) -> void:
	var e := _echelle
	var m := Input.get_axis("reculer", "avancer")
	_scene.invite.text = tr(invite_echelle)
	_scene.anim.speed_scale = absf(m) * 0.8
	var p := _corps.global_position
	p.y += m * vitesse_echelle * delta
	if m < 0.0:
		var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.0, p + Vector3.DOWN * 0.2, 1, [_corps.get_rid()])
		if _corps.get_world_3d().direct_space_state.intersect_ray(q):
			finir()  # au pied
			return
	_corps.global_position = p
	if p.y >= e.haut() - 0.05:
		# en haut : il passe par-dessus
		finir()
		_corps.global_position = Vector3(p.x, e.haut() + 0.05, p.z) + e.vers() * 0.9
		_corps.velocity = e.vers() * 1.0


func _suspendre(delta: float) -> void:
	var b := _branche
	var d := Input.get_axis("tourner_gauche", "tourner_droite")
	_scene.invite.text = tr(invite_branche)
	var long: float = (b.fin() - b.debut()).length()
	_t_branche = clampf(_t_branche + d * vitesse_branche * delta / long, 0.0, 1.0)
	var q: Vector3 = b.point(_t_branche)
	var cible := q - Vector3.UP * (taille + 0.15)
	_corps.global_position = _corps.global_position.lerp(cible, minf(1.0, 12.0 * delta))
	# il se balance un peu en avancant
	var w := get_node_or_null(woinux) as Node3D
	if w:
		w.rotation.x = lerpf(w.rotation.x, d * 0.15, 6.0 * delta)
	if Input.is_action_just_pressed("reculer"):
		finir()
		_corps.velocity = Vector3.ZERO
	elif Input.is_action_just_pressed("sauter"):
		finir()
		# il s'elance : en vol, Main garde son allure jusqu'a l'atterrissage
		_scene.saut = 2
		_scene.chrono_saut = _scene.debut_vol
		_scene.allure = 3.0
		_scene._jouer(_scene.animation_saut)
		_scene.anim.seek(_scene.debut_vol, true)
		_corps.velocity = Vector3.UP * 2.5


func _pencher(degres: float, poids: float) -> void:
	var w := get_node_or_null(woinux) as Node3D
	if w:
		w.rotation.x = lerp_angle(w.rotation.x, deg_to_rad(degres), clampf(poids, 0.0, 1.0))


func _camera_sous_l_eau() -> bool:
	var c := get_viewport().get_camera_3d()
	if c == null:
		return false
	for v in get_tree().get_nodes_in_group("eau_profonde"):
		if v.contient(c.global_position):
			return true
	return false


func _ecran(oui: bool) -> void:
	var r := get_node_or_null(ecran_eau) as CanvasItem
	if r:
		r.visible = oui
