extends Node3D
## Woinux enchaine ses mouvements en boucle, puis se promene dans la clairiere quand on le dirige.
##
## Tout se regle dans l'editeur :
## - les touches dans Projet > Parametres du projet > Controles (actions avancer, reculer,
##   tourner_gauche, tourner_droite, camera_*, mouvement_1 a 4, enchainement, pause) ;
## - l'enchainement, les vitesses et la camera dans l'inspecteur du noeud Scene ;
## - les animations dans personnage/animations/, ouvertes dans le panneau Animation.
## Woinux est un CharacterBody3D (noeud Joueur) : il suit le relief et bute sur les formes de
## collision du decor.

enum Mode { ENCHAINEMENT, SEUL, LIBRE }

## Noms des actions des touches 1 a 4 (Controles), dans l'ordre de « mouvements ».
const ACTIONS_MOUVEMENTS := ["mouvement_1", "mouvement_2", "mouvement_3", "mouvement_4"]
## Libelles de l'aide, par action ; la touche est lue dans les Controles.
const AIDE := [["avancer", "avancer"], ["reculer", "reculer"], ["courir", "courir"], ["tourner_gauche", "tourner à gauche"],
	["tourner_droite", "tourner à droite"], ["camera_gauche", ""], ["camera_droite", ""],
	["camera_monter", ""], ["camera_baisser", "caméra"]]

@export_group("Animations")
## Animations jouees en boucle au lancement, dans l'ordre ; repeter un nom le rejoue.
@export var enchainement: PackedStringArray = ["Repos", "Saluer", "Marcher", "Marcher", "Marcher", "Marcher", "Spectacle"]
## Animations des actions mouvement_1 a mouvement_4.
@export var mouvements: PackedStringArray = ["Repos", "Saluer", "Marcher", "Spectacle"]
## Jouee quand Woinux avance ou recule, a l'envers a reculons.
@export var animation_marche := "Marcher"
## Jouee quand il s'arrete.
@export var animation_arret := "Repos"
## Joue avec la bande-son (noeud BandeSon).
@export var animation_musicale := "Spectacle"
## Duree du fondu d'une animation a l'autre, en secondes.
@export var fondu := 0.3

@export_group("Woinux")
## Unites par seconde. L'animation de marche est acceleree d'autant, pour que les pieds ne glissent pas.
@export var vitesse := 0.9
## A reculons, il marche plus lentement.
@export var vitesse_recul := 0.55
## Vitesse a laquelle l'animation de marche, jouee normalement, avance sans glisser :
## le pied au sol recule de 0,26 par demi-pas de 0,5 s.
@export var vitesse_animation := 0.52
## Vitesse en courant (action courir, maintenue en avancant).
@export var vitesse_course := 2.2
## Inclinaison du corps vers l'avant en pleine course, en degres.
@export var inclinaison_course := 9.0
## Temps pour passer de la marche a la course, en secondes.
@export var acceleration := 0.35
## Degres par seconde.
@export var virage := 103.0
## Woinux ne s'eloigne pas plus du centre de la clairiere.
@export var limite := 40.0
@export var gravite := 9.8

@export_group("Camera")
## Degres par seconde.
@export var camera_rotation := 70.0
## Unites par seconde.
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

@export_group("Interface")
## Ecrit l'aide d'apres les touches des Controles ; decocher pour garder le texte du noeud Aide.
@export var aide_automatique := true

@onready var joueur: CharacterBody3D = $Joueur
@onready var corps: Node3D = $Joueur/Woinux
@onready var anim: AnimationPlayer = $Joueur/Woinux/AnimationPlayer
@onready var son: AudioStreamPlayer = $BandeSon
@onready var titre: Label = $Interface/Titre
@onready var aide: Label = $Interface/Aide
@onready var camera: Camera3D = $Camera3D
# la camera part de sa place dans la scene : angle autour de Woinux, distance au sol, hauteur
@onready var decalage: Vector3 = camera.position - joueur.position
@onready var camera_angle := atan2(decalage.x, decalage.z)
@onready var camera_distance := Vector2(decalage.x, decalage.z).length()
@onready var camera_hauteur := decalage.y

var mode := Mode.ENCHAINEMENT
var etape := 0
var seul := ""
var sens := 1.0  # 1 en avant, -1 a reculons : sens de lecture de la marche
var en_pause := false
var allure := 0.0  # vitesse au sol actuelle, qui suit la vitesse voulue en douceur


func _ready() -> void:
	anim.animation_finished.connect(_fini)
	if aide_automatique:
		aide.text = _aide()
	_etape(0)


func _touche(action: String) -> String:
	var e := InputMap.action_get_events(action)
	if e.is_empty():
		return "?"
	var k := e[0] as InputEventKey
	if not k:
		return e[0].as_text()
	# chiffres lus par position : on montre le chiffre, pas le signe qu'il donne sans Maj en AZERTY
	var code := k.keycode if k.keycode != KEY_NONE else k.physical_keycode
	var noms := {KEY_LEFT: "←", KEY_RIGHT: "→", KEY_UP: "↑", KEY_DOWN: "↓", KEY_SPACE: "Espace",
		KEY_ENTER: "Entrée", KEY_ESCAPE: "Échap", KEY_SHIFT: "Maj", KEY_CTRL: "Ctrl"}
	return noms.get(code, OS.get_keycode_string(code))


func _aide() -> String:
	var l1 := ""
	var cam := ""
	for a in AIDE:
		if a[0].begins_with("camera"):
			cam += _touche(a[0]) + " "
		else:
			l1 += "%s %s   " % [_touche(a[0]), a[1]]
	l1 += "%s: caméra" % cam
	var l2 := ""
	for i in mouvements.size():
		l2 += "%s %s   " % [_touche(ACTIONS_MOUVEMENTS[i]), mouvements[i]]
	l2 += "%s Tout   %s : pause" % [_touche("enchainement"), _touche("pause")]
	return l1 + "\n" + l2


func _physics_process(delta: float) -> void:
	var marche := Input.get_axis("reculer", "avancer")
	var tourne := Input.get_axis("tourner_droite", "tourner_gauche")
	var course := Input.is_action_pressed("courir") and marche > 0.0
	var v := Vector3.ZERO
	var voulue := 0.0
	if (marche != 0.0 or tourne != 0.0) and not en_pause:
		mode = Mode.LIBRE
		# le modele regarde vers +Z ; tourner a gauche augmente l'angle autour de Y
		joueur.rotation.y += tourne * deg_to_rad(virage) * delta
		voulue = absf(marche) * (vitesse_course if course else vitesse if marche > 0.0 else vitesse_recul)
		var s := -1.0 if marche < 0.0 else 1.0
		if anim.current_animation != animation_marche or s != sens:
			sens = s
			_jouer(animation_marche)
	elif mode == Mode.LIBRE and anim.current_animation != animation_arret and not en_pause:
		sens = 1.0
		_jouer(animation_arret)
	# l'allure monte et descend en douceur ; a l'arret ou en tournant sur place, Woinux pietine
	allure = move_toward(allure, voulue, (vitesse_course - vitesse) / maxf(acceleration, 0.01) * delta) if voulue > 0.0 else voulue
	var devant := Vector3(sin(joueur.rotation.y), 0, cos(joueur.rotation.y))
	v = devant * sens * allure
	_cadence(delta)
	# au-dela de la limite, il ne peut que revenir vers le centre
	var p := Vector2(joueur.position.x, joueur.position.z)
	if p.length() > limite and Vector2(v.x, v.z).dot(p) > 0.0:
		v = Vector3.ZERO
	joueur.velocity = Vector3(v.x, joueur.velocity.y - gravite * delta, v.z)
	if joueur.is_on_floor():
		joueur.velocity.y = minf(joueur.velocity.y, 0.0)
	joueur.move_and_slide()
	_camera(delta)


## Cadence des pas et inclinaison du corps, d'apres l'allure.
func _cadence(delta: float) -> void:
	if en_pause:
		anim.speed_scale = 0.0
	elif mode == Mode.LIBRE and anim.current_animation == animation_marche:
		anim.speed_scale = (allure if allure > 0.01 else vitesse) / vitesse_animation  # sur place : il pietine
	else:
		anim.speed_scale = 1.0
	var penche := 0.0
	if mode == Mode.LIBRE and sens > 0.0:
		penche = inclinaison_course * clampf((allure - vitesse) / (vitesse_course - vitesse), 0.0, 1.0)
	corps.rotation.x = lerp_angle(corps.rotation.x, deg_to_rad(penche), minf(1.0, 8.0 * delta))


func _camera(delta: float) -> void:
	camera_angle += Input.get_axis("camera_gauche", "camera_droite") * deg_to_rad(camera_rotation) * delta
	camera_hauteur = clampf(camera_hauteur + Input.get_axis("camera_baisser", "camera_monter") * camera_montee * delta,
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
	if enchainement.is_empty():
		return
	etape = i % enchainement.size()
	_jouer(enchainement[etape])


func _jouer(nom: String) -> void:
	if not anim.has_animation(nom):
		push_warning("Animation inconnue : %s" % nom)
		return
	if anim.current_animation == nom or anim.assigned_animation == nom:
		anim.stop()
	var v := sens if nom == animation_marche and mode == Mode.LIBRE else 1.0  # cadence reglee par _cadence()
	anim.play(nom, fondu, v, v < 0.0)
	if nom == animation_musicale:
		son.play()
	else:
		son.stop()
	match mode:
		Mode.ENCHAINEMENT:
			titre.text = "Woinux : %s   (%d/%d)" % [nom, etape + 1, enchainement.size()]
		Mode.SEUL:
			titre.text = "Woinux : %s" % nom
		Mode.LIBRE:
			titre.text = "Woinux : %s" % ("Reculer" if nom == animation_marche and sens < 0.0 else nom)


func _fini(nom: StringName) -> void:
	match mode:
		Mode.LIBRE:
			_jouer(nom)
		Mode.SEUL:
			_jouer(seul)
		Mode.ENCHAINEMENT:
			_etape(etape + 1)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	for i in mini(mouvements.size(), ACTIONS_MOUVEMENTS.size()):
		if event.is_action_pressed(ACTIONS_MOUVEMENTS[i]):
			_reprendre()
			mode = Mode.SEUL
			seul = mouvements[i]
			_jouer(seul)
			return
	if event.is_action_pressed("enchainement"):  # retour au centre, face a la camera, ou se joue le Spectacle
		_reprendre()
		mode = Mode.ENCHAINEMENT
		sens = 1.0
		joueur.position = Vector3.ZERO
		joueur.velocity = Vector3.ZERO
		joueur.rotation.y = 0.0
		_etape(0)
	elif event.is_action_pressed("pause"):
		en_pause = not en_pause
		son.stream_paused = en_pause


func _reprendre() -> void:
	en_pause = false
	son.stream_paused = false
