extends Animal
## Papillon : volette de fleur en fleur autour de sa place, en battant des ailes.

@export var rayon := 3.0
@export var vitesse := 0.7
@export var hauteur_min := 0.25
@export var hauteur_max := 1.3
## Battements par seconde et amplitude, en degres.
@export var battements := 9.0
@export var amplitude := 65.0

var place := Vector3.ZERO
var _but := Vector3.ZERO
var _t := randf() * 10.0
var _sol := 0.0


func _ready() -> void:
	super()
	place = position
	_but = position


func _physics_process(delta: float) -> void:
	_t += delta
	if _t < 0.1 or position.distance_to(_but) < 0.15 or randf() < delta * 0.3:
		var a := randf() * TAU
		var p := place + Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * rayon
		_sol = sol(p.x, p.z, place.y)
		_but = Vector3(p.x, _sol + randf_range(hauteur_min, hauteur_max), p.z)
	var d := _but - position
	position += d.limit_length(vitesse * delta) + Vector3(0, sin(_t * 7.0) * 0.25 * delta, 0)
	tourner_vers(d, 4.0 * delta)
	var b := sin(_t * battements * TAU) * deg_to_rad(amplitude)
	var g := get_node_or_null("AileG") as Node3D
	var dr := get_node_or_null("AileD") as Node3D
	if g and dr:
		g.rotation.z = b
		dr.rotation.z = -b
