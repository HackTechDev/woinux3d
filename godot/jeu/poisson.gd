extends Animal
## Poisson de la mare : il nage en flanant sous la surface autour de sa place, file et plonge
## quand Woinux approche, et saute de temps en temps hors de l'eau pour gober un insecte.

@export var rayon := 1.4
@export var vitesse := 0.35
@export var vitesse_fuite := 2.2
@export var distance_fuite := 2.6
## Profondeur sous la place (la place est a la surface de l'eau) : en flanant, et en fuyant.
@export var profondeur := 0.07
@export var profondeur_fuite := 0.3
## Sauts par minute, en moyenne ; hauteur d'un saut.
@export var sauts := 2.0
@export var hauteur_saut := 0.35
@export var eclaboussure: PackedScene = preload("res://jeu/objets/eclaboussure.tscn")

var place := Vector3.ZERO
var _but := Vector3.ZERO
var _t := randf() * 10.0
var _saut := -1.0  # avancement du saut (0..1), -1 : pas de saut
var _depart := Vector3.ZERO
var _arrivee := Vector3.ZERO
var _peur := 0.0


func _ready() -> void:
	super()
	place = position
	_but = _point()
	position = _but


func _point() -> Vector3:
	var a := randf() * TAU
	return place + Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * rayon


func _physics_process(delta: float) -> void:
	_t += delta
	var c := get_node_or_null("Corps") as Node3D
	if _saut >= 0.0:
		_saut += delta / 0.7
		var k := minf(_saut, 1.0)
		var p := _depart.lerp(_arrivee, k)
		p.y = place.y + sin(k * PI) * hauteur_saut - profondeur * (1.0 - sin(k * PI))
		if c:
			c.rotation.x = lerpf(-0.9, 0.9, k)
		position = p
		if _saut >= 1.0:
			_saut = -1.0
			_gerbe()
		return
	var loin := distance_joueur() < distance_fuite
	_peur = move_toward(_peur, 1.0 if loin else 0.0, delta * (3.0 if loin else 0.3))
	if loin and _joueur:  # il file a l'oppose de Woinux
		var f := Vector3(global_position.x - _joueur.global_position.x, 0, global_position.z - _joueur.global_position.z).normalized()
		_but = place + (Vector3(position.x - place.x, 0, position.z - place.z) + f * 1.5).limit_length(rayon)
	elif Vector2(_but.x - position.x, _but.z - position.z).length() < 0.1 or randf() < delta * 0.2:
		_but = _point()
	var d := Vector3(_but.x - position.x, 0, _but.z - position.z)
	var v := lerpf(vitesse, vitesse_fuite, _peur)
	position += d.limit_length(v * delta)
	position.y = move_toward(position.y, place.y - lerpf(profondeur, profondeur_fuite, _peur), delta * 0.5)
	tourner_vers(d, 5.0 * delta)
	if c:  # la queue ondule
		c.rotation.x = 0.0
		c.rotation.y = sin(_t * lerpf(5.0, 16.0, _peur)) * 0.25
	if _peur < 0.01 and randf() < delta * sauts / 60.0:
		_sauter()


func _sauter() -> void:
	_depart = position
	var a := rotation.y
	_arrivee = position + Vector3(sin(a), 0, cos(a)) * 0.6
	if Vector2(_arrivee.x - place.x, _arrivee.z - place.z).length() > rayon:
		_arrivee = position
	_saut = 0.0
	_gerbe()


func _gerbe() -> void:
	if eclaboussure and is_inside_tree():
		var e: Node3D = eclaboussure.instantiate()
		get_parent().add_child(e)
		e.global_position = Vector3(global_position.x, global_transform.origin.y - position.y + place.y, global_position.z)
		e.scale = Vector3.ONE * 0.5
