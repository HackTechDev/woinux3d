extends Node3D
## Woinux enchaine tous ses mouvements, en boucle : Repos, Saluer, Marcher, puis
## le Spectacle (marche, salut, sauts, pirouette, danse, clin d'oeil) avec sa bande-son.
## Z avance, S recule, Q tourne a gauche et D a droite ; il se repose a l'arret.
## Ces lettres sont lues d'apres le clavier (AZERTY ou non), pas d'apres leur position.
## Les fleches gauche et droite tournent la camera autour de Woinux, haut et bas la montent
## et la baissent ; elle vise toujours Woinux et le suit quand il se deplace.
## Les touches 1 a 4 jouent un seul mouvement, 0 revient a l'enchainement.
## Les chiffres sont lus par position (physical_keycode) : ils marchent sans Maj sur un
## clavier AZERTY, comme sur le pave numerique.
## Woinux est un CharacterBody3D (noeud Joueur) : il suit le relief et bute sur les formes de
## collision du decor. Les reglages ci-dessous se modifient dans l'inspecteur, sur le noeud Scene.

const PROGRAMME := [["Repos", 1], ["Saluer", 1], ["Marcher", 4], ["Spectacle", 1]]
const FONDU := 0.3

@export_group("Woinux")
## Unites par seconde : le pied au sol recule de 0,26 par demi-pas de 0,5 s.
@export var vitesse := 0.52
## A reculons, il marche plus lentement.
@export var vitesse_recul := 0.35
## Degres par seconde.
@export var virage := 103.0
## Woinux ne s'eloigne pas plus du centre de la clairiere.
@export var limite := 40.0
@export var gravite := 9.8

@export_group("Camera")
## Degres par seconde, fleches gauche et droite.
@export var camera_rotation := 70.0
## Unites par seconde, fleches haut et bas.
@export var camera_montee := 2.0
## Hauteur au-dessus de Woinux : minimum et maximum.
@export var camera_hauteur_min := 0.3
@export var camera_hauteur_max := 7.0
## Ecart minimal entre la camera et le sol, pour ne pas passer sous les collines.
@export var camera_sol := 0.4
## Point vise sur Woinux, a mi-hauteur.
@export var visee := Vector3(0, 1.0, 0)
## La camera rattrape sa place plus ou moins vite.
@export var camera_souplesse := 4.0

const CHIFFRES := {KEY_0: 0, KEY_1: 1, KEY_2: 2, KEY_3: 3, KEY_4: 4,
	KEY_KP_0: 0, KEY_KP_1: 1, KEY_KP_2: 2, KEY_KP_3: 3, KEY_KP_4: 4}

enum Mode { ENCHAINEMENT, SEUL, LIBRE }

@onready var joueur: CharacterBody3D = $Joueur
@onready var anim: AnimationPlayer = $Joueur/Woinux.find_child("AnimationPlayer") as AnimationPlayer
@onready var son: AudioStreamPlayer = $BandeSon
@onready var titre: Label = $Interface/Titre
@onready var camera: Camera3D = $Camera3D
@onready var decalage: Vector3 = camera.position - joueur.position
# position de la camera autour de Woinux : angle autour de lui, distance au sol, hauteur
@onready var camera_angle := atan2(decalage.x, decalage.z)
@onready var camera_distance := Vector2(decalage.x, decalage.z).length()
@onready var camera_hauteur := decalage.y

var mode := Mode.ENCHAINEMENT
var etape := 0
var reste := 0
var seul := ""
var sens := 1.0  # 1 en avant, -1 a reculons : sens de lecture de Marcher


func _ready() -> void:
	anim.animation_finished.connect(_fini)
	_etape(0)


func _physics_process(delta: float) -> void:
	var pause := anim.speed_scale == 0.0
	var marche := float(Input.is_key_label_pressed(KEY_Z)) - float(Input.is_key_label_pressed(KEY_S))
	var tourne := float(Input.is_key_label_pressed(KEY_Q)) - float(Input.is_key_label_pressed(KEY_D))
	var v := Vector3.ZERO
	if (marche != 0.0 or tourne != 0.0) and not pause:
		mode = Mode.LIBRE
		# le modele regarde vers +Z ; tourner a gauche augmente l'angle autour de Y
		joueur.rotation.y += tourne * deg_to_rad(virage) * delta
		var devant := Vector3(sin(joueur.rotation.y), 0, cos(joueur.rotation.y))
		v = devant * marche * (vitesse if marche > 0.0 else vitesse_recul)
		var s := -1.0 if marche < 0.0 else 1.0
		if anim.current_animation != "Marcher" or s != sens:
			sens = s
			_jouer("Marcher")
	elif mode == Mode.LIBRE and anim.current_animation != "Repos" and not pause:
		sens = 1.0
		_jouer("Repos")
	# au-dela de la limite, il ne peut que revenir vers le centre
	var p := Vector2(joueur.position.x, joueur.position.z)
	if p.length() > limite and Vector2(v.x, v.z).dot(p) > 0.0:
		v = Vector3.ZERO
	joueur.velocity = Vector3(v.x, joueur.velocity.y - gravite * delta, v.z)
	if joueur.is_on_floor():
		joueur.velocity.y = minf(joueur.velocity.y, 0.0)
	joueur.move_and_slide()
	_camera(delta)


func _camera(delta: float) -> void:
	camera_angle += Input.get_axis("ui_left", "ui_right") * deg_to_rad(camera_rotation) * delta
	camera_hauteur = clampf(camera_hauteur + Input.get_axis("ui_down", "ui_up") * camera_montee * delta,
		camera_hauteur_min, camera_hauteur_max)
	var cible := joueur.position + Vector3(sin(camera_angle) * camera_distance, camera_hauteur,
		cos(camera_angle) * camera_distance)
	# jamais sous le sol : rayon vertical sur la couche 2, celle du relief
	var rayon := PhysicsRayQueryParameters3D.create(cible + Vector3.UP * 50.0, cible + Vector3.DOWN * 50.0, 2)
	var impact := get_world_3d().direct_space_state.intersect_ray(rayon)
	if impact:
		cible.y = maxf(cible.y, impact.position.y + camera_sol)
	camera.position = camera.position.lerp(cible, minf(1.0, camera_souplesse * delta))
	camera.look_at(joueur.position + visee)


func _etape(i: int) -> void:
	etape = i % PROGRAMME.size()
	reste = PROGRAMME[etape][1]
	_jouer(PROGRAMME[etape][0])


func _jouer(nom: String) -> void:
	if anim.current_animation == nom or anim.assigned_animation == nom:
		anim.stop()
	var v := sens if nom == "Marcher" and mode == Mode.LIBRE else 1.0
	anim.play(nom, FONDU, v, v < 0.0)
	if nom == "Spectacle":
		son.play()
	else:
		son.stop()
	match mode:
		Mode.ENCHAINEMENT:
			titre.text = "Woinux : %s   (%d/%d)" % [nom, etape + 1, PROGRAMME.size()]
		Mode.SEUL:
			titre.text = "Woinux : %s" % nom
		Mode.LIBRE:
			titre.text = "Woinux : %s" % ("Reculer" if nom == "Marcher" and sens < 0.0 else nom)


func _fini(nom: StringName) -> void:
	match mode:
		Mode.LIBRE:
			_jouer(nom)
		Mode.SEUL:
			_jouer(seul)
		Mode.ENCHAINEMENT:
			reste -= 1
			if reste > 0:
				_jouer(PROGRAMME[etape][0])
			else:
				_etape(etape + 1)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var touche: Key = event.physical_keycode
	if touche in CHIFFRES:
		var n: int = CHIFFRES[touche]
		anim.speed_scale = 1.0
		son.stream_paused = false
		if n == 0:  # Woinux revient au centre, face a la camera, ou se joue le Spectacle
			mode = Mode.ENCHAINEMENT
			sens = 1.0
			joueur.position = Vector3.ZERO
			joueur.velocity = Vector3.ZERO
			joueur.rotation.y = 0.0
			_etape(0)
		else:
			mode = Mode.SEUL
			seul = PROGRAMME[n - 1][0]
			_jouer(seul)
	elif touche == KEY_SPACE:
		anim.speed_scale = 1.0 - anim.speed_scale
		son.stream_paused = anim.speed_scale == 0.0
