class_name Luciole
extends Area3D
## Luciole a attraper : elle volette autour de sa place et s'ecarte quand Woinux approche.
## Woinux l'attrape en la touchant (en sautant, pour les plus hautes).

## Vitesse de vol, et vitesse de fuite quand Woinux est a moins de « distance_fuite ».
@export var vitesse := 0.6
@export var vitesse_fuite := 1.3
@export var distance_fuite := 2.2
## Rayon autour de sa place, et hauteur de vol au-dessus du sol (minimum, maximum).
@export var rayon := 3.0
@export var hauteur_min := 0.5
@export var hauteur_max := 1.7

var place := Vector3.ZERO
var sol := 0.0
var _but := Vector3.ZERO
var _t := randf() * 10.0
var _prise := false
var joueur: Node3D


func _ready() -> void:
	add_to_group("regardable")
	body_entered.connect(_touche)
	place = position
	_nouveau_but()


func _nouveau_but() -> void:
	var a := randf() * TAU
	var r := sqrt(randf()) * rayon
	_but = place + Vector3(cos(a) * r, 0, sin(a) * r)
	_but.y = sol + randf_range(hauteur_min, hauteur_max)


func _physics_process(delta: float) -> void:
	if _prise:
		return
	_t += delta
	var v := (_but - position).limit_length(1.0) * vitesse
	if joueur:
		var d := position - joueur.global_position
		d.y = 0.0
		if d.length() < distance_fuite:  # elle s'ecarte, sans quitter sa zone
			v += d.normalized() * vitesse_fuite * (1.0 - d.length() / distance_fuite) * 2.0
	position += v * delta + Vector3(sin(_t * 3.1), cos(_t * 2.3), sin(_t * 1.7)) * 0.12 * delta
	if Vector2(position.x - place.x, position.z - place.z).length() > rayon * 1.3:
		position = position.move_toward(Vector3(place.x, position.y, place.z), vitesse * delta)
	position.y = clampf(position.y, sol + hauteur_min * 0.8, sol + hauteur_max * 1.1)
	if position.distance_to(_but) < 0.2 or randf() < delta * 0.25:
		_nouveau_but()
	var lueur := get_node_or_null("Lueur") as Node3D
	if lueur:  # elle palpite
		lueur.scale = Vector3.ONE * (0.75 + 0.25 * sin(_t * 5.0))


func _touche(corps: Node3D) -> void:
	if _prise or not corps is CharacterBody3D:
		return
	_prise = true
	Partie.attraper_luciole()
	var t := create_tween()
	t.tween_property(self, "scale", Vector3.ONE * 0.01, 0.3)
	t.tween_callback(queue_free)
