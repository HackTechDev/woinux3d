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

const PROGRAMME := [["Repos", 1], ["Saluer", 1], ["Marcher", 4], ["Spectacle", 1]]
const FONDU := 0.3
const VITESSE := 0.52  # unites par seconde : le pied au sol recule de 0,26 par demi-pas de 0,5 s
const VITESSE_RECUL := 0.35  # a reculons, il marche plus lentement
const VIRAGE := 1.8  # radians par seconde
const CAMERA_ROTATION := 1.2  # radians par seconde
const CAMERA_MONTEE := 2.0  # unites par seconde
const CAMERA_HAUTEUR := Vector2(0.3, 7.0)  # hauteur mini et maxi au-dessus du sol
const VISEE := Vector3(0, 1.0, 0)  # point vise sur Woinux, a mi-hauteur
const LIMITE := 6.0  # Woinux reste sur cette portion du sol
const CHIFFRES := {KEY_0: 0, KEY_1: 1, KEY_2: 2, KEY_3: 3, KEY_4: 4,
	KEY_KP_0: 0, KEY_KP_1: 1, KEY_KP_2: 2, KEY_KP_3: 3, KEY_KP_4: 4}

enum Mode { ENCHAINEMENT, SEUL, LIBRE }

@onready var woinux: Node3D = $Woinux
@onready var anim: AnimationPlayer = woinux.find_child("AnimationPlayer") as AnimationPlayer
@onready var son: AudioStreamPlayer = $BandeSon
@onready var titre: Label = $Interface/Titre
@onready var camera: Camera3D = $Camera3D
@onready var decalage: Vector3 = camera.position - woinux.position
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
	var virage := float(Input.is_key_label_pressed(KEY_Q)) - float(Input.is_key_label_pressed(KEY_D))
	if (marche != 0.0 or virage != 0.0) and not pause:
		mode = Mode.LIBRE
		# le modele regarde vers +Z ; tourner a gauche augmente l'angle autour de Y
		woinux.rotation.y += virage * VIRAGE * delta
		var devant := Vector3(sin(woinux.rotation.y), 0, cos(woinux.rotation.y))
		woinux.position += devant * marche * (VITESSE if marche > 0.0 else VITESSE_RECUL) * delta
		woinux.position.x = clampf(woinux.position.x, -LIMITE, LIMITE)
		woinux.position.z = clampf(woinux.position.z, -LIMITE, LIMITE)
		var s := -1.0 if marche < 0.0 else 1.0
		if anim.current_animation != "Marcher" or s != sens:
			sens = s
			_jouer("Marcher")
	elif mode == Mode.LIBRE and anim.current_animation != "Repos" and not pause:
		sens = 1.0
		_jouer("Repos")
	_camera(delta)


func _camera(delta: float) -> void:
	camera_angle += Input.get_axis("ui_left", "ui_right") * CAMERA_ROTATION * delta
	camera_hauteur = clampf(camera_hauteur + Input.get_axis("ui_down", "ui_up") * CAMERA_MONTEE * delta,
		CAMERA_HAUTEUR.x, CAMERA_HAUTEUR.y)
	var cible := woinux.position + Vector3(sin(camera_angle) * camera_distance, camera_hauteur,
		cos(camera_angle) * camera_distance)
	camera.position = camera.position.lerp(cible, minf(1.0, 4.0 * delta))
	camera.look_at(woinux.position + VISEE)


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
			woinux.position = Vector3.ZERO
			woinux.rotation.y = 0.0
			_etape(0)
		else:
			mode = Mode.SEUL
			seul = PROGRAMME[n - 1][0]
			_jouer(seul)
	elif touche == KEY_SPACE:
		anim.speed_scale = 1.0 - anim.speed_scale
		son.stream_paused = anim.speed_scale == 0.0
