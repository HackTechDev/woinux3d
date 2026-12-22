extends CanvasLayer
## Reve de Woinux (sommeil a la cabane, jeu/sommeil.gd) : un petit monde a part, dans sa propre
## SubViewport : Woinux danse sur un nuage, sous les etoiles, entre des glands qui flottent, et la
## camera tourne autour de lui. jouer(duree) le montre en fondu, puis emet « fini ».

signal fini

## Animations jouees l'une apres l'autre par le Woinux du reve (dans personnage/animations/).
@export var animations: PackedStringArray = ["Spectacle", "Saluer", "Rire"]
## Tours de camera par minute, rayon et hauteur.
@export var tours_par_minute := 3.0
@export var rayon := 5.5
@export var hauteur := 1.6
## Duree des fondus au noir, en secondes.
@export var fondu := 1.2

var _t := 0.0
var _duree := 0.0
var _joue := false
var _i := 0
@onready var _noir: ColorRect = $Noir
@onready var _vue: Control = $Vue
@onready var _camera: Camera3D = $Vue/Monde/Scene/Camera
@onready var _flottants: Node3D = $Vue/Monde/Scene/Flottants


func _ready() -> void:
	for c in _flottants.get_children():  # sans les eclats des objets a ramasser
		var e := c.get_node_or_null("Eclat") as Node3D
		if e:
			e.visible = false
	_vue.visible = false
	_noir.color.a = 0.0
	set_process(false)


func jouer(duree: float) -> void:
	_duree = duree
	_t = 0.0
	_joue = true
	set_process(true)
	var tw := create_tween()
	tw.tween_property(_noir, "color:a", 1.0, fondu)
	tw.tween_callback(func():
		_vue.visible = true
		_animer())
	tw.tween_property(_noir, "color:a", 0.0, fondu)
	tw.tween_interval(maxf(duree - 4.0 * fondu, 0.5))
	tw.tween_property(_noir, "color:a", 1.0, fondu)
	tw.tween_callback(func():
		_vue.visible = false
		_joue = false
		fini.emit())
	tw.tween_property(_noir, "color:a", 0.0, fondu)
	tw.tween_callback(func(): set_process(false))


## Le reve se joue-t-il (fondus compris) ?
func en_cours() -> bool:
	return _joue


func _animer() -> void:
	var lecteur := find_child("AnimationPlayer", true, false) as AnimationPlayer
	if lecteur == null:
		return
	lecteur.animation_finished.connect(func(_n):
		_i = (_i + 1) % animations.size()
		if lecteur.has_animation(animations[_i]):
			lecteur.play(animations[_i], 0.3))
	if animations.size() and lecteur.has_animation(animations[0]):
		lecteur.play(animations[0])


func _process(delta: float) -> void:
	_t += delta
	var a := _t * TAU * tours_par_minute / 60.0
	_camera.position = Vector3(sin(a) * rayon, hauteur + 0.4 * sin(_t * 0.5), cos(a) * rayon)
	_camera.look_at(Vector3(0, 1.0, 0))
	for c in _flottants.get_children():
		var n := c as Node3D
		n.position.y += sin(_t * 1.3 + n.get_index()) * 0.004
		n.rotate_y(delta * (0.5 + 0.1 * n.get_index()))
