extends Animal
## Tux de passage : un manchot sort de la foret de temps en temps, traverse la clairiere en se
## dandinant, salue Woinux de l'aileron s'il le croise, puis repart de l'autre cote.

## Chemin suivi (points au sol, x et z) ; il le parcourt d'un bout a l'autre.
@export var chemin: PackedVector2Array = [Vector2(-24, 6), Vector2(-9, 4), Vector2(-2, 7), Vector2(7, 6), Vector2(24, 10)]
@export var vitesse := 0.6
## Secondes entre deux passages.
@export var pause := 60.0
## Il salue quand Woinux est a moins de cette distance.
@export var distance_salut := 4.0

var _i := 0
var _attente := 5.0
var _t := 0.0
var _sens := 1
var _a_salue := false


func _ready() -> void:
	super()
	visible = false


func _physics_process(delta: float) -> void:
	if chemin.size() < 2:
		return
	if _attente > 0.0:
		_attente -= delta
		if _attente <= 0.0:  # depart : un coup dans un sens, le suivant dans l'autre
			_i = 0 if _sens > 0 else chemin.size() - 1
			var p := chemin[_i]
			position = Vector3(p.x, sol(p.x, p.y), p.y)
			visible = true
			_a_salue = false
		return
	_t += delta
	var j := _i + _sens
	if j < 0 or j >= chemin.size():
		visible = false
		_attente = pause
		_sens = -_sens
		return
	var but := Vector3(chemin[j].x, 0, chemin[j].y)
	var d := Vector3(but.x - position.x, 0, but.z - position.z)
	var salue := distance_joueur() < distance_salut
	if d.length() < 0.1:
		_i = j
	elif not salue:
		position += d.normalized() * minf(vitesse * delta, d.length())
	position.y = sol(position.x, position.z, position.y)
	var c := get_node_or_null("Corps3D") as Node3D
	var ad := get_node_or_null("Corps3D/AileronD") as Node3D
	if salue and not _a_salue:  # Woinux lui rend son salut
		_a_salue = true
		var m := get_tree().current_scene
		if m and "anim" in m and m.anim is Melange:
			m.anim.saluer_en_marchant()
	if salue and _joueur:
		tourner_vers(_joueur.global_position - global_position, 5.0 * delta)
		if c:
			c.rotation.z = lerpf(c.rotation.z, 0.0, 5.0 * delta)
		if ad:
			ad.rotation.z = -1.9 + 0.4 * sin(_t * 10.0)
	else:
		tourner_vers(d, 5.0 * delta)
		if c:  # dandinement
			c.rotation.z = sin(_t * 7.0) * 0.12
		if ad:
			ad.rotation.z = lerpf(ad.rotation.z, 0.0, 6.0 * delta)
