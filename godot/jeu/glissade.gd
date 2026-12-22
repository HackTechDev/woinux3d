extends Node
## Glissade sur le ventre, comme un manchot : l'action « glisser » jette Woinux a plat ventre
## (animation Glisser) ; il file alors en suivant la pente, tres loin sur la neige, peu sur l'herbe,
## et se dirige avec les touches pour tourner. Il se releve quand il s'arrete, quand il bute, ou
## avec « glisser » ou « reculer ».

@export var scene: Node
@export var corps: CharacterBody3D
## Noeud Meteo : la neige fait glisser.
@export var meteo: Node
@export var animation := "Glisser"
## Elan en se jetant sur le ventre, en unites par seconde (au moins).
@export var elan := 2.4
## Frottement : part de la pesanteur qui freine, sur la neige et ailleurs.
@export var frottement_neige := 0.03
@export var frottement := 0.45
## Vitesse maximale, et vitesse sous laquelle il se releve.
@export var vitesse_max := 7.0
@export var vitesse_fin := 0.25
## Degres par seconde quand on tourne en glissant.
@export var virage := 70.0

## Distance parcourue depuis le debut de la glissade en cours (ou de la derniere).
var distance := 0.0
var _v := Vector3.ZERO
var _lent := 0.0


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("glisser") or event.is_echo():
		return
	if scene.pilote == self:
		finir()
	elif scene.mode == 2 and scene.disponible() and corps.is_on_floor():
		commencer()
	else:
		return
	get_viewport().set_input_as_handled()


func sur_la_neige() -> bool:
	return meteo != null and meteo.temps == 3


func commencer() -> void:
	var devant := Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y))
	_v = devant * maxf(elan, absf(scene.allure))
	_lent = 0.0
	distance = 0.0
	scene.pilote = self
	scene.geste = animation
	scene.anim.speed_scale = 1.0
	scene._jouer(animation)


func finir() -> void:
	if scene.pilote != self:
		return
	scene.pilote = null
	scene.geste = ""
	scene.allure = 0.0
	scene.sens = 1.0
	scene._jouer(scene.animation_arret)


func piloter(delta: float) -> void:
	if scene.en_pause:
		return
	if Input.is_action_just_pressed("reculer"):
		finir()
		return
	var g: float = scene.gravite
	var n := corps.get_floor_normal() if corps.is_on_floor() else Vector3.UP
	# la pente entraine, le frottement freine
	var pente := Vector3(0, -g, 0) - n * (-g * n.y)
	_v += Vector3(pente.x, 0, pente.z) * delta
	var mu := frottement_neige if sur_la_neige() else frottement
	var vitesse := _v.length()
	vitesse = maxf(0.0, vitesse - mu * g * delta)
	var tourne := Input.get_axis("tourner_droite", "tourner_gauche")
	var dir := _v.normalized() if _v.length() > 0.01 else Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y))
	dir = dir.rotated(Vector3.UP, tourne * deg_to_rad(virage) * delta)
	_v = dir * minf(vitesse, vitesse_max)
	corps.rotation.y = lerp_angle(corps.rotation.y, atan2(dir.x, dir.z), minf(1.0, 6.0 * delta))
	corps.velocity = Vector3(_v.x, corps.velocity.y - g * delta, _v.z)
	if corps.is_on_floor():
		corps.velocity.y = minf(corps.velocity.y, 0.0)
	var avant := corps.global_position
	corps.move_and_slide()
	distance += Vector2(corps.global_position.x - avant.x, corps.global_position.z - avant.z).length()
	# contre un obstacle, il perd son elan
	var reelle := Vector3(corps.get_real_velocity().x, 0, corps.get_real_velocity().z)
	if reelle.length() < _v.length() * 0.5:
		_v = reelle
	_lent = _lent + delta if _v.length() < vitesse_fin else 0.0
	if _lent > 0.3:
		finir()
