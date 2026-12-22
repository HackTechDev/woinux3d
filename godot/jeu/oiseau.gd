extends Animal
## Oiseau pose au sol : il sautille et picore, puis s'envole quand Woinux approche et se repose
## plus loin, un moment apres.

## Distance a laquelle il s'envole, vitesse de vol, et secondes en l'air avant de se reposer.
@export var distance_fuite := 3.5
@export var vitesse_vol := 5.0
@export var duree_vol := 6.0
## Il se repose a cette distance au plus de sa place de depart.
@export var rayon := 9.0

## Emis quand il s'envole.
signal envole

enum Etat { SOL, VOL, RETOUR }
var etat := Etat.SOL
var place := Vector3.ZERO
var _t := 0.0
var _dir := Vector3.ZERO
var _but := Vector3.ZERO


func _ready() -> void:
	super()
	add_to_group("oiseau")
	place = position
	_t = randf() * 3.0


func _physics_process(delta: float) -> void:
	_t += delta
	var c := get_node_or_null("Corps3D") as Node3D
	match etat:
		Etat.SOL:
			if c:  # picore par a-coups
				c.rotation.x = 0.6 * maxf(0.0, sin(_t * 5.0)) * float(fmod(_t, 3.0) < 1.2)
			_ailes(0.0)
			if fmod(_t, 2.5) < delta:  # petit saut
				rotation.y += randf_range(-1.2, 1.2)
				var pas := Vector3(sin(rotation.y), 0, cos(rotation.y)) * 0.15
				position += pas
				position.y = sol(position.x, position.z, position.y)
			if distance_joueur() < distance_fuite:
				etat = Etat.VOL
				_t = 0.0
				envole.emit()
				var loin := global_position - (_joueur.global_position if _joueur else global_position)
				loin.y = 0.0
				_dir = (loin.normalized() + Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4))).normalized()
		Etat.VOL:
			position += (_dir * vitesse_vol + Vector3.UP * vitesse_vol * 0.6) * delta
			tourner_vers(_dir, 8.0 * delta)
			_ailes(_t)
			if c:
				c.rotation.x = -0.3
			if _t > duree_vol:  # il revient se poser ailleurs
				etat = Etat.RETOUR
				var a := randf() * TAU
				_but = place + Vector3(cos(a), 0, sin(a)) * randf_range(1.0, rayon)
				_but.y = sol(_but.x, _but.z, place.y)
				position = _but + Vector3(-_dir.x * 8.0, 7.0, -_dir.z * 8.0)
				_t = 0.0
		Etat.RETOUR:
			var d := _but - position
			position += d.limit_length(vitesse_vol * 0.8 * delta)
			tourner_vers(d, 8.0 * delta)
			_ailes(_t)
			if d.length() < 0.05:
				etat = Etat.SOL
				_t = 0.0


func _ailes(t: float) -> void:
	var b := sin(t * 14.0 * TAU) * 1.1 if t > 0.0 else 0.0
	var g := get_node_or_null("Corps3D/AileG") as Node3D
	var d := get_node_or_null("Corps3D/AileD") as Node3D
	if g and d:
		g.rotation.z = b
		d.rotation.z = -b
