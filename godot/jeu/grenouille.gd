extends Animal
## Grenouille sur un nenuphar : elle gonfle la gorge, et plonge quand Woinux approche.
## Elle remonte sur son nenuphar un peu plus tard.

@export var distance_fuite := 3.0
@export var duree_plongee := 8.0
## Hauteur et longueur du plongeon.
@export var hauteur_saut := 0.5
@export var longueur_saut := 0.9

var place := Vector3.ZERO
var _t := 0.0
var _plongee := -1.0


func _ready() -> void:
	super()
	place = position


func _physics_process(delta: float) -> void:
	_t += delta
	var gorge := get_node_or_null("Corps3D/Gorge") as Node3D
	if gorge:  # coassement
		var k := maxf(0.0, sin(_t * 9.0)) * float(fmod(_t, 4.0) < 1.0)
		gorge.scale = Vector3(1, 0.6, 0.8) * (1.0 + 0.5 * k)
	if _plongee < 0.0:
		if distance_joueur() < distance_fuite:
			_plongee = 0.0
		return
	_plongee += delta
	var u := _plongee / 0.6
	var devant := Vector3(sin(rotation.y), 0, cos(rotation.y))
	if u <= 1.0:  # saut en arc, puis sous l'eau
		position = place + devant * longueur_saut * u + Vector3.UP * (4.0 * hauteur_saut * u * (1.0 - u) - 0.3 * u * u)
	else:
		visible = false
	if _plongee > duree_plongee and distance_joueur() > distance_fuite:
		_plongee = -1.0
		position = place
		visible = true
