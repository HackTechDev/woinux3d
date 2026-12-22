extends Animal
## Ecureuil au pied d'un feuillu : il fouille, puis grimpe dans l'arbre quand Woinux approche,
## et redescend plus tard.

@export var distance_fuite := 4.0
## Hauteur ou il disparait dans le feuillage, vitesse de grimpe, et attente la-haut.
@export var hauteur_cachette := 3.5
@export var vitesse := 2.5
@export var attente := 7.0

var place := Vector3.ZERO
var _haut := 0.0  # 0 au sol, hauteur_cachette tout en haut
var _monte := false
var _t := 0.0


func _ready() -> void:
	super()
	place = position


func _physics_process(delta: float) -> void:
	_t += delta
	var c := get_node_or_null("Corps3D") as Node3D
	if distance_joueur() < distance_fuite:
		_monte = true
		_t = 0.0
	elif _monte and _t > attente:
		_monte = false
	_haut = move_toward(_haut, hauteur_cachette if _monte else 0.0, vitesse * delta)
	position = place + Vector3.UP * _haut
	if c:  # au sol, il se dresse et grignote ; sur le tronc, il est a la verticale
		var grimpe := _haut > 0.05 and _haut < hauteur_cachette - 0.05
		c.rotation.x = lerp_angle(c.rotation.x, -1.4 if grimpe else -0.1 * maxf(0.0, sin(_t * 6.0)), 10.0 * delta)
	visible = _haut < hauteur_cachette - 0.1
