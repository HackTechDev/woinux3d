extends Animal
## Libellule : au-dessus de l'eau, elle fait du sur-place puis file d'un coup vers un autre point,
## en battant tres vite de ses quatre ailes ; elle s'ecarte quand Woinux arrive trop pres.

@export var rayon := 2.2
@export var hauteur_min := 0.25
@export var hauteur_max := 0.9
@export var vitesse := 3.0
## Secondes de sur-place entre deux elans.
@export var pause_min := 0.6
@export var pause_max := 2.5
@export var distance_fuite := 1.2
@export var battements := 30.0

var place := Vector3.ZERO
var _but := Vector3.ZERO
var _pause := 0.0
var _t := randf() * 10.0


func _ready() -> void:
	super()
	place = position
	_but = _point()
	position = _but


func _point() -> Vector3:
	var a := randf() * TAU
	var p := place + Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * rayon
	p.y = place.y + randf_range(hauteur_min, hauteur_max)
	return p


func _physics_process(delta: float) -> void:
	_t += delta
	var d := _but - position
	if d.length() < 0.05:
		_pause -= delta
		if _pause <= 0.0 or distance_joueur() < distance_fuite:
			_but = _point()
			_pause = randf_range(pause_min, pause_max)
		position += Vector3(sin(_t * 3.1), sin(_t * 4.3), cos(_t * 2.7)) * 0.03 * delta
	else:
		position += d.limit_length(vitesse * delta * clampf(d.length() * 3.0, 0.3, 1.0))
		tourner_vers(d, 12.0 * delta)
	var b := sin(_t * battements * TAU) * 0.45
	for n in ["AileAvG", "AileArG"]:
		var g := get_node_or_null(n) as Node3D
		if g:
			g.rotation.z = b if n == "AileAvG" else -b
	for n in ["AileAvD", "AileArD"]:
		var g := get_node_or_null(n) as Node3D
		if g:
			g.rotation.z = -b if n == "AileAvD" else b
