extends CharacterBody3D
## Deuxieme joueur : Tux, mene au clavier (I J K L, U pour sauter) ou a la manette (stick gauche,
## bouton A), comme Woinux : il avance dans la direction ou il regarde et tourne sur place.
## Il ramasse aussi glands, chataignes et truffes pour le panier commun.

@export var vitesse := 2.2
@export var vitesse_rotation := 2.6
@export var saut := 4.2
@export var gravite := 12.0
@export var action_avancer := "j2_avancer"
@export var action_reculer := "j2_reculer"
@export var action_gauche := "j2_gauche"
@export var action_droite := "j2_droite"
@export var action_sauter := "j2_sauter"

var _t := 0.0
## Un autre noeud (concours de danse) prend les touches : Tux ne bouge plus de lui-meme.
var bloque := false
## Elan d'un pas de danse (danser()), qui retombe peu a peu.
var _danse := 0.0


func _ready() -> void:
	var m := get_node_or_null("Tux")
	if m:
		m.set_script(null)  # le modele seul : c'est ce noeud qui le mene
		m.set_physics_process(false)
		(m as Node3D).transform = Transform3D.IDENTITY
		(m as Node3D).visible = true


## Pas de danse (concours de danse) : Tux sautille et se dandine.
func danser(force := 1.0) -> void:
	_danse = maxf(_danse, force)
	if is_on_floor():
		velocity.y = saut * 0.45 * force


func _physics_process(delta: float) -> void:
	_t += delta
	var marche := 0.0 if bloque else Input.get_axis(action_reculer, action_avancer)
	var tourne := 0.0 if bloque else Input.get_axis(action_droite, action_gauche)
	rotation.y += tourne * vitesse_rotation * delta
	var avant := global_basis.z
	var v := avant * marche * vitesse
	velocity.x = v.x
	velocity.z = v.z
	if is_on_floor():
		velocity.y = -0.5
		if Input.is_action_just_pressed(action_sauter) and not bloque:
			velocity.y = saut
	else:
		velocity.y -= gravite * delta
	move_and_slide()
	# il se dandine en marchant, ailerons ecartes en l'air
	var c := get_node_or_null("Tux/Corps3D") as Node3D
	if c:
		var bouge := absf(marche) > 0.05 or absf(tourne) > 0.05
		_danse = move_toward(_danse, 0.0, delta * 2.0)
		if _danse > 0.0:
			c.rotation.z = sin(_t * 14.0) * 0.25 * _danse
		else:
			c.rotation.z = sin(_t * 9.0) * 0.12 if bouge and is_on_floor() else lerpf(c.rotation.z, 0.0, 6.0 * delta)
	for n in ["Tux/Corps3D/AileronG", "Tux/Corps3D/AileronD"]:
		var a := get_node_or_null(n) as Node3D
		if a:
			var s := 1.0 if n.ends_with("G") else -1.0
			a.rotation.z = lerpf(a.rotation.z, (0.0 if is_on_floor() else 0.9) * s, 8.0 * delta)
