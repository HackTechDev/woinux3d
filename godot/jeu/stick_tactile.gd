extends Node2D
## Stick virtuel pour l'ecran tactile : on pose le doigt dans le cercle et on le tire ; en haut il
## avance, en bas il recule, sur les cotes il tourne (actions des Controles, avec leur force).

@export var rayon := 90.0
@export var rayon_bouton := 40.0
@export var action_haut := "avancer"
@export var action_bas := "reculer"
@export var action_gauche := "tourner_gauche"
@export var action_droite := "tourner_droite"
@export var couleur := Color(1, 1, 1, 0.25)
@export var couleur_bouton := Color(1, 0.9, 0.7, 0.6)
## Zone morte, en part du rayon.
@export_range(0.0, 0.9) var zone_morte := 0.15

var doigt := -1
var vecteur := Vector2.ZERO


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and doigt < 0 and to_local(t.position).length() <= rayon * 1.3:
			doigt = t.index
			_bouger(to_local(t.position))
			get_viewport().set_input_as_handled()
		elif not t.pressed and t.index == doigt:
			doigt = -1
			_bouger(Vector2.ZERO)
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == doigt:
		_bouger(to_local((event as InputEventScreenDrag).position))
		get_viewport().set_input_as_handled()


func _bouger(p: Vector2) -> void:
	vecteur = p.limit_length(rayon) / rayon
	var v := vecteur if vecteur.length() > zone_morte else Vector2.ZERO
	_presser(action_haut, maxf(0.0, -v.y))
	_presser(action_bas, maxf(0.0, v.y))
	_presser(action_gauche, maxf(0.0, -v.x))
	_presser(action_droite, maxf(0.0, v.x))
	queue_redraw()


func _presser(action: String, force: float) -> void:
	if force > 0.0:
		Input.action_press(action, force)
	else:
		Input.action_release(action)


## Relache tout (quand le stick est cache).
func relacher() -> void:
	doigt = -1
	_bouger(Vector2.ZERO)


func _draw() -> void:
	draw_circle(Vector2.ZERO, rayon, couleur)
	draw_arc(Vector2.ZERO, rayon, 0.0, TAU, 48, Color(1, 1, 1, 0.5), 2.0)
	draw_circle(vecteur * rayon, rayon_bouton, couleur_bouton)
