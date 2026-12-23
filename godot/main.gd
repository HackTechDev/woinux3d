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

## Emis quand un geste (faire_geste) se termine, ou est interrompu (fini = false).
signal geste_fini(nom: String, fini: bool)
## Emis quand Woinux salue (action du mouvement « Saluer »).
signal salut

enum Mode { ENCHAINEMENT, SEUL, LIBRE }
enum Saut { AUCUN, ELAN, VOL, RECEPTION }

## Noms des actions des touches 1 a 4 (Controles), dans l'ordre de « mouvements ».
const ACTIONS_MOUVEMENTS := ["mouvement_1", "mouvement_2", "mouvement_3", "mouvement_4"]
## Libelles de l'aide, par action ; la touche est lue dans les Controles.
const AIDE := [["avancer", "avancer"], ["reculer", "reculer"], ["courir", "courir"], ["vitesse_moins", ""], ["vitesse_plus", "allure"],  # traduire
	["tourner_gauche", ""], ["tourner_droite", "tourner"], ["sauter", "sauter"], ["glisser", "glisser"], ["interagir", "agir"], ["fouiller", "fouiller"], ["planter", "planter"], ["carte", "carte"], ["mode_photo", "mode photo"], ["danser", "danser"],  # traduire
	["garde_robe", "garde-robe"], ["photo", "photo"], ["carnet", "carnet"], ["construire", "construire"], ["manger", "manger"], ["journal", "journal"], ["album", "album"], ["sac", "sac"]]  # traduire
const AIDE_CAMERA := [["camera_gauche", ""], ["camera_droite", ""], ["camera_monter", ""], ["camera_baisser", ""],
	["camera_souris", ""], ["camera_approcher", "caméra"]]  # traduire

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
## En promenade, l'action de ce mouvement fait saluer Woinux de l'aileron sans qu'il s'arrete.
@export var animation_salut := "Saluer"
## Jouee pour sauter : elan, vol puis reception, sur place.
@export var animation_saut := "Sauter"
## Duree du fondu d'une animation a l'autre, en secondes.
@export var fondu := 0.3

@export_group("Inactivite")
## Quand on ne le dirige plus, Woinux joue de temps en temps l'un de ces gestes...
@export var animations_attente: PackedStringArray = ["Gratter", "Ebrouer", "Bailler"]
## ... toutes les « attente_geste » secondes, puis il s'endort apres « attente_sommeil » secondes.
@export var attente_geste := 12.0
@export var attente_sommeil := 50.0
## Jouee en boucle pendant qu'il dort ; une touche ou un deplacement le reveille.
@export var animation_sommeil := "Dormir"
## Fondu plus lent pour s'endormir.
@export var fondu_sommeil := 1.2

@export_group("Woinux")
## Allures de marche, de la plus lente a la plus rapide, en unites par seconde ; les actions
## vitesse_moins et vitesse_plus passent de l'une a l'autre, et le curseur Interface/Vitesse regle
## la vitesse librement entre la premiere et la derniere. L'animation de marche est acceleree
## d'autant, pour que les pieds ne glissent pas.
@export var allures := PackedFloat32Array([0.6, 0.9, 1.25, 1.6])
## Nom de chaque allure, annonce quand on en change et affiche sous le curseur de vitesse.
@export var noms_allures := PackedStringArray(["Tortue", "Hérisson", "Sanglier", "Lièvre"])
## Allure d'une nouvelle partie (rang dans « allures », 0 pour la premiere).
@export var allure_depart := 1

## Emis quand la vitesse de marche change (touches, curseur ou sauvegarde).
signal vitesse_changee(v: float)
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
## Woinux ne s'eloigne pas plus du centre de la clairiere (le terrain s'arrete a 60).
@export var limite := 57.0

@export_group("Relief")
## En montee, perte de vitesse par unite de pente (pente 0,3 : 30 cm de montee par metre).
@export var frein_montee := 1.2
## En descente, gain de vitesse par unite de pente.
@export var elan_descente := 0.6
## Vitesse en pente, en fraction de la vitesse a plat : minimum et maximum.
@export var pente_vitesse_min := 0.45
@export var pente_vitesse_max := 1.35
## Part de la pente que suit le corps (0 : toujours droit, 1 : perpendiculaire au sol).
@export_range(0.0, 1.0) var suivi_pente := 0.6
## Inclinaison maximale due a la pente, en degres.
@export var pente_inclinaison_max := 18.0
@export var gravite := 9.8

@export_group("Saut")
## Hauteur du saut, en unites : le tronc couche fait 0,76 de haut.
@export var hauteur_saut := 1.2
## Instant ou Woinux quitte le sol dans l'animation de saut, en secondes.
@export var debut_vol := 0.25
## Duree du vol dans l'animation ; la pesanteur du saut est calculee pour qu'il dure autant.
@export var duree_vol := 0.79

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
## Souris, bouton camera_souris maintenu : degres par pixel en travers, unites par pixel en hauteur.
@export var souris_rotation := 0.3
@export var souris_montee := 0.012
## Molette (camera_approcher, camera_eloigner) : pas, et distance au sol minimale et maximale.
@export var zoom_pas := 0.6
@export var camera_distance_min := 2.5
@export var camera_distance_max := 18.0
## Couches de collision qui cachent Woinux : la camera passe devant (les arbres sont sur la couche 3).
@export_flags_3d_physics var camera_obstacles := 4
## Ecart garde entre la camera et l'obstacle qui cachait Woinux.
@export var camera_marge := 0.35
## Point vise sur Woinux, a mi-hauteur.
@export var visee := Vector3(0, 1.0, 0)
## La camera rattrape sa place plus ou moins vite.
@export var camera_souplesse := 4.0

@export_group("Interface")
## Ecrit l'aide d'apres les touches des Controles ; decocher pour garder le texte du noeud Aide.
@export var aide_automatique := true

@onready var joueur: CharacterBody3D = $Joueur
@onready var corps: Node3D = $Joueur/Woinux
@onready var anim: Melange = $Joueur/Woinux/Melange  # arbre d'animation (jeu/melange.gd)
@onready var son: AudioStreamPlayer = $BandeSon
@onready var titre: Label = $Interface/Titre
@onready var aide: Label = $Interface/Aide
@onready var invite: Label = $Interface/Invite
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
var saut := Saut.AUCUN
var chrono_saut := 0.0
var allure := 0.0  # vitesse au sol actuelle, qui suit la vitesse voulue en douceur
## Vitesse de marche choisie, entre la premiere et la derniere des « allures » (enregistree avec la partie).
var vitesse := -1.0
var zone: Interaction = null  # ce que Woinux est en train de faire (renifler, lire...)
var place_debout := Vector3.ZERO  # ou il se tenait avant de s'asseoir
var pente := 0.0  # montee par unite de distance, droit devant Woinux (negative en descente)
var devers := 0.0  # montee par unite de distance, vers sa gauche
var geste := ""  # animation jouee sur place a la demande d'un autre noeud (fouiller...)
var frein := 1.0  # multiplie la vitesse au sol, regle par d'autres noeuds (l'eau...)
## Noeud qui conduit Woinux a la place des commandes habituelles (la glissade...), ou null.
## Il a une methode piloter(delta) appelee a chaque image de physique ; la camera suit toujours.
var pilote: Node = null
## Multiplie la vitesse de la camera, au clavier et a la souris (reglage du joueur, noeud Reglages).
var sensibilite := 1.0
var inactif := 0.0  # secondes sans commande, en mode libre
var _prochain_geste := 0.0
## Un autre noeud (Spectacle en rythme, menu...) prend les touches : Woinux et la camera n'y obeissent plus.
var commandes_bloquees := false
## Woinux peut courir (faux quand il est a bout de souffle, noeud Joueur/Endurance).
var course_permise := true


func _ready() -> void:
	if vitesse < 0.0:  # sinon deja reprise de la sauvegarde
		regler_vitesse(allures[clampi(allure_depart, 0, allures.size() - 1)] if allures.size() else 0.9)
	anim.fini.connect(_fini)
	if aide_automatique:
		aide.text = _aide()
	_etape(0)


func _notification(what: int) -> void:
	# langue changee (Reglages) : l'aide est refaite dans la nouvelle langue
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		if aide_automatique and aide:
			aide.text = _aide()


func _touche(action: String) -> String:
	var e := InputMap.action_get_events(action)
	if e.is_empty():
		return "?"
	var b := e[0] as InputEventMouseButton
	if b:
		return tr({MOUSE_BUTTON_LEFT: "clic", MOUSE_BUTTON_RIGHT: "clic droit", MOUSE_BUTTON_MIDDLE: "clic milieu",  # traduire
			MOUSE_BUTTON_WHEEL_UP: "molette", MOUSE_BUTTON_WHEEL_DOWN: "molette"}.get(b.button_index, b.as_text()))  # traduire
	var k := e[0] as InputEventKey
	if not k:
		return e[0].as_text()
	# chiffres lus par position : on montre le chiffre, pas le signe qu'il donne sans Maj en AZERTY
	var code := k.keycode if k.keycode != KEY_NONE else k.physical_keycode
	var noms := {KEY_LEFT: "←", KEY_RIGHT: "→", KEY_UP: "↑", KEY_DOWN: "↓", KEY_SPACE: "Espace",
		KEY_ENTER: "Entrée", KEY_ESCAPE: "Échap", KEY_SHIFT: "Maj", KEY_CTRL: "Ctrl"}
	return tr(noms[code]) if noms.has(code) else OS.get_keycode_string(code)


## Une action sans libelle partage celui de la suivante : « Q D tourner ».
func _ligne(actions: Array) -> String:
	var l := ""
	var touches := ""
	for a in actions:
		touches += _touche(a[0]) + "\u00a0"  # insecable : une touche reste avec son action
		if a[1] != "":
			l += "%s%s   " % [touches, tr(a[1]).replace(" ", "\u00a0")]
			touches = ""
	return l


func _aide() -> String:
	var l2 := ""
	for i in mouvements.size():
		l2 += "%s\u00a0%s   " % [_touche(ACTIONS_MOUVEMENTS[i]), tr(mouvements[i])]
	l2 += tr("%s Tout   %s pause   ") % [_touche("enchainement"), _touche("pause")]
	return (_ligne(AIDE) + "\n" + l2 + _ligne(AIDE_CAMERA)).strip_edges()


func _physics_process(delta: float) -> void:
	RenderingServer.global_shader_parameter_set("joueur", joueur.global_position)
	if pilote:
		invite.text = ""
		pilote.piloter(delta)
		_camera(delta)
		return
	var marche := 0.0 if commandes_bloquees else Input.get_axis("reculer", "avancer")
	var tourne := 0.0 if commandes_bloquees else Input.get_axis("tourner_droite", "tourner_gauche")
	var course := Input.is_action_pressed("courir") and marche > 0.0 and course_permise
	_attendre(delta, marche != 0.0 or tourne != 0.0)
	var proche := _proche() if zone == null and geste == "" and saut == Saut.AUCUN and not commandes_bloquees else null
	invite.text = "%s : %s" % [_touche("interagir"), tr(proche.invite)] if proche else ""
	if zone or geste != "":
		if (marche != 0.0 or tourne != 0.0) and not en_pause:
			_finir_interaction()  # il se releve et repart
		else:
			_cadence(delta)
			if not (zone and zone.assise):  # assis, il reste pose sur la souche
				joueur.velocity = Vector3(0, joueur.velocity.y - gravite * delta, 0)
				joueur.move_and_slide()
			_camera(delta)
			return
	var v := Vector3.ZERO
	var voulue := 0.0
	if (marche != 0.0 or tourne != 0.0) and not en_pause:
		mode = Mode.LIBRE
		# le modele regarde vers +Z ; tourner a gauche augmente l'angle autour de Y
		joueur.rotation.y += tourne * deg_to_rad(virage) * delta
		voulue = absf(marche) * (vitesse_course if course else vitesse if marche > 0.0 else vitesse_recul)
		var s := -1.0 if marche < 0.0 else 1.0
		if saut == Saut.AUCUN and (anim.current_animation != animation_marche or s != sens):
			sens = s
			_jouer(animation_marche)
		elif saut != Saut.AUCUN:
			sens = s
	elif saut != Saut.AUCUN:
		pass  # en l'air, il garde son elan
	elif mode == Mode.LIBRE and anim.current_animation != animation_arret and not en_pause:
		sens = 1.0
		_jouer(animation_arret)
	# l'allure monte et descend en douceur ; a l'arret ou en tournant sur place, Woinux pietine
	if saut == Saut.AUCUN or voulue > 0.0:
		allure = move_toward(allure, voulue, maxf(vitesse_course - vitesse, 0.5) / maxf(acceleration, 0.01) * delta) if voulue > 0.0 else voulue
	var devant := Vector3(sin(joueur.rotation.y), 0, cos(joueur.rotation.y))
	v = devant * sens * allure * _facteur_pente() * frein
	_cadence(delta)
	# au-dela de la limite, il ne peut que revenir vers le centre
	var p := Vector2(joueur.position.x, joueur.position.z)
	if p.length() > limite and Vector2(v.x, v.z).dot(p) > 0.0:
		v = Vector3.ZERO
	joueur.velocity = Vector3(v.x, joueur.velocity.y - _pesanteur() * delta, v.z)
	if joueur.is_on_floor() and saut != Saut.VOL:
		joueur.velocity.y = minf(joueur.velocity.y, 0.0)
	_sauter(delta)
	joueur.move_and_slide()
	_mesurer_pente()
	_camera(delta)


## Quand on le laisse, Woinux se gratte, s'ebroue, baille, puis s'endort.
func _attendre(delta: float, bouge: bool) -> void:
	var attente := geste == animation_sommeil or animations_attente.has(geste)
	if bouge or mode != Mode.LIBRE or not (disponible() or attente) or allure > 0.0:
		inactif = 0.0
		_prochain_geste = attente_geste
		return
	inactif += delta
	if geste != "":
		return
	if inactif >= attente_sommeil:
		faire_geste(animation_sommeil)
	elif inactif >= _prochain_geste and not animations_attente.is_empty():
		_prochain_geste = inactif + attente_geste
		faire_geste(animations_attente[randi() % animations_attente.size()])


## Woinux dort-il ?
func endormi() -> bool:
	return geste != "" and geste == animation_sommeil


## Pente du sol sous Woinux, devant lui et sur le cote, d'apres la normale du sol.
func _mesurer_pente() -> void:
	var p := 0.0
	var d := 0.0
	if joueur.is_on_floor() and zone == null:
		var n := joueur.get_floor_normal()
		if n.y > 0.1:
			var devant := Vector3(sin(joueur.rotation.y), 0, cos(joueur.rotation.y))
			var gauche := Vector3(devant.z, 0, -devant.x)
			p = -n.dot(devant) / n.y
			d = -n.dot(gauche) / n.y
	pente = p
	devers = d


## Plus lent en montee, plus rapide en descente, dans le sens ou il marche.
func _facteur_pente() -> float:
	var p := pente * sens
	var f := 1.0 - frein_montee * p if p > 0.0 else 1.0 - elan_descente * p
	return clampf(f, pente_vitesse_min, pente_vitesse_max)


## Pesanteur du saut : calculee pour monter a hauteur_saut et retomber en duree_vol.
func _pesanteur() -> float:
	return 8.0 * hauteur_saut / (duree_vol * duree_vol) if saut == Saut.VOL else gravite


func _sauter(delta: float) -> void:
	if en_pause:
		return
	chrono_saut += delta
	match saut:
		Saut.ELAN:
			if chrono_saut >= debut_vol:  # il quitte le sol
				saut = Saut.VOL
				joueur.velocity.y = 4.0 * hauteur_saut / duree_vol
		Saut.VOL:
			if joueur.is_on_floor() and chrono_saut > debut_vol + 0.1:
				saut = Saut.RECEPTION
				var d := debut_vol + duree_vol - anim.current_animation_position  # recale l'animation sur l'atterrissage
				if not anim.is_playing():
					anim.play(animation_saut)
				if absf(d) > 0.05 or not anim.is_playing():
					anim.seek(debut_vol + duree_vol, true)


## La zone d'interaction la plus proche ou se trouve Woinux.
func _proche() -> Interaction:
	var meilleure: Interaction = null
	var d := INF
	for z: Interaction in get_tree().get_nodes_in_group("interactions"):
		if z.monitoring and z.overlaps_body(joueur):
			var dz := z.eloignement(joueur.global_position)
			if dz < d:
				d = dz
				meilleure = z
	return meilleure


func _interagir() -> void:
	var z := _proche()
	if z == null or zone != null or geste != "" or saut != Saut.AUCUN or en_pause or not anim.has_animation(z.animation):
		return
	mode = Mode.LIBRE
	zone = z
	allure = 0.0
	sens = 1.0
	var vers := z.global_position - joueur.global_position
	if z.assise:  # il monte sur la souche et s'assoit dos a l'endroit d'ou il vient
		place_debout = joueur.position
		joueur.velocity = Vector3.ZERO
		joueur.rotation.y = atan2(-vers.x, -vers.z)
		joueur.global_position = z.global_position + Vector3(0, z.hauteur_assise, 0)
	else:  # il se tourne vers l'objet
		var cap := joueur.rotation.y + wrapf(atan2(vers.x, vers.z) - joueur.rotation.y, -PI, PI)
		create_tween().tween_property(joueur, "rotation:y", cap, 0.3)
	z.declencher(joueur)
	_jouer(z.animation)


func _finir_interaction() -> void:
	if zone and zone.assise:
		joueur.position = place_debout
	zone = null
	if geste != "":
		var g := geste
		geste = ""
		geste_fini.emit(g, false)


## Joue une animation sur place, Woinux immobile, jusqu'a sa fin ou jusqu'a ce qu'on le fasse bouger.
## Renvoie false s'il est occupe (en l'air, en pause, deja en train d'agir).
func faire_geste(nom: String) -> bool:
	if commandes_bloquees or zone or geste != "" or saut != Saut.AUCUN or en_pause or not anim.has_animation(nom):
		return false
	mode = Mode.LIBRE
	allure = 0.0
	sens = 1.0
	geste = nom
	_jouer(nom)
	return true


## Woinux est libre d'agir : ni en l'air, ni assis, ni en plein geste.
func disponible() -> bool:
	return not commandes_bloquees and zone == null and geste == "" and saut == Saut.AUCUN and not en_pause


func _commencer_saut() -> void:
	if zone != null or geste != "" or saut != Saut.AUCUN or en_pause or not joueur.is_on_floor() or not anim.has_animation(animation_saut):
		return
	if mode != Mode.LIBRE:
		mode = Mode.LIBRE
		son.stop()
	saut = Saut.ELAN
	chrono_saut = 0.0
	_jouer(animation_saut)


## Passe a l'allure de marche plus rapide (1) ou plus lente (-1), et l'annonce.
func changer_allure(sens_allure: int) -> void:
	# l'allure suivante au-dessus (ou au-dessous) de la vitesse actuelle, qui peut etre entre deux
	var r := -1
	for i in allures.size():
		if (sens_allure > 0 and allures[i] > vitesse + 0.01) or (sens_allure < 0 and allures[i] < vitesse - 0.01):
			if r < 0 or sens_allure < 0:
				r = i
			if sens_allure > 0:
				break
	if r < 0:
		return
	regler_vitesse(allures[r])
	if r < noms_allures.size():
		get_tree().root.get_node("Partie").annoncer(noms_allures[r])


## Nom de l'allure la plus proche de la vitesse v.
func nom_vitesse(v: float) -> String:
	var r := -1
	for i in mini(allures.size(), noms_allures.size()):
		if r < 0 or absf(allures[i] - v) < absf(allures[r] - v):
			r = i
	return noms_allures[r] if r >= 0 else ""


## Fixe la vitesse de marche, bornee par la premiere et la derniere des « allures ».
func regler_vitesse(v: float) -> void:
	if allures.size():
		v = clampf(v, allures[0], allures[allures.size() - 1])
	if is_equal_approx(v, vitesse):
		return
	var avant := vitesse
	vitesse = v
	vitesse_changee.emit(v)
	if avant >= 0.0 and is_inside_tree():
		get_tree().root.get_node("Partie").change.emit()  # pour que la sauvegarde la garde


## Cadence des pas et inclinaison du corps, d'apres l'allure.
func _cadence(delta: float) -> void:
	if en_pause:
		anim.speed_scale = 0.0
	elif saut != Saut.AUCUN:
		anim.speed_scale = 1.0
	elif mode == Mode.LIBRE and anim.current_animation == animation_marche:
		anim.speed_scale = (allure * _facteur_pente() * frein if allure > 0.01 else vitesse) / vitesse_animation  # sur place : il pietine
	else:
		anim.speed_scale = 1.0
	# part de marche dans le melange : suit la vitesse au demarrage ; pleine quand il pietine en tournant
	if anim.current_animation == animation_marche:
		anim.pas = clampf(allure / vitesse, 0.0, 1.0) if allure > 0.01 else 1.0
	else:
		anim.pas = 0.0
	var penche := 0.0
	if mode == Mode.LIBRE and sens > 0.0:
		penche = inclinaison_course * clampf((allure - vitesse) / maxf(vitesse_course - vitesse, 0.01), 0.0, 1.0)
	# sur une pente, le corps suit en partie le sol : en arriere en montee, de cote en devers
	var limite_pente := deg_to_rad(pente_inclinaison_max)
	var tangage := clampf(-atan(pente) * suivi_pente, -limite_pente, limite_pente)
	var roulis := clampf(atan(devers) * suivi_pente, -limite_pente, limite_pente)
	var k := minf(1.0, 8.0 * delta)
	corps.rotation.x = lerp_angle(corps.rotation.x, deg_to_rad(penche) + tangage, k)
	corps.rotation.z = lerp_angle(corps.rotation.z, roulis, k)


func _camera(delta: float) -> void:
	if not commandes_bloquees:
		camera_angle += Input.get_axis("camera_gauche", "camera_droite") * deg_to_rad(camera_rotation) * sensibilite * delta
		camera_hauteur = clampf(camera_hauteur + Input.get_axis("camera_baisser", "camera_monter") * camera_montee * sensibilite * delta,
			camera_hauteur_min, camera_hauteur_max)
	var cible := joueur.position + Vector3(sin(camera_angle) * camera_distance, camera_hauteur,
		cos(camera_angle) * camera_distance)
	# jamais sous le sol : rayon vertical sur la couche 2, celle du relief
	var rayon := PhysicsRayQueryParameters3D.create(cible + Vector3.UP * 50.0, cible + Vector3.DOWN * 50.0, 2)
	var impact := get_world_3d().direct_space_state.intersect_ray(rayon)
	if impact:
		cible.y = maxf(cible.y, impact.position.y + camera_sol)
	camera.position = camera.position.lerp(cible, minf(1.0, camera_souplesse * delta))
	# un arbre cache Woinux : la camera passe devant, sans adoucir pour ne jamais montrer le tronc
	var vise := joueur.position + visee
	var vue := PhysicsRayQueryParameters3D.create(vise, camera.position, camera_obstacles, [joueur.get_rid()])
	var obstacle := get_world_3d().direct_space_state.intersect_ray(vue)
	if obstacle:
		camera.position = obstacle.position + (vise - camera.position).normalized() * camera_marge
	camera.look_at(vise)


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
	# en deplacement libre, repos et marche se melangent selon la vitesse (voir _cadence)
	anim.libre = mode == Mode.LIBRE and saut == Saut.AUCUN and zone == null and geste == ""
	anim.play(nom, fondu_sommeil if nom == animation_sommeil else fondu, v, v < 0.0)
	if nom == animation_musicale:
		son.play()
	else:
		son.stop()
	match mode:
		Mode.ENCHAINEMENT:
			titre.text = "Woinux : %s   (%d/%d)" % [tr(nom), etape + 1, enchainement.size()]
		Mode.SEUL:
			titre.text = "Woinux : %s" % tr(nom)
		Mode.LIBRE:
			titre.text = "Woinux : %s" % tr("Reculer" if nom == animation_marche and sens < 0.0 else nom)


func _fini(nom: StringName) -> void:
	if (endormi() or pilote) and nom == geste:  # il dort (ou glisse) jusqu'a ce qu'on l'arrete
		anim.play(nom, 0.0)
		return
	if geste != "" and nom == geste:
		geste = ""
		_jouer(animation_arret)
		geste_fini.emit(String(nom), true)
		return
	if zone and nom == zone.animation and not zone.en_boucle:
		zone = null
		_jouer(animation_arret)
		return
	if nom == animation_saut and saut != Saut.AUCUN:
		if saut == Saut.VOL:  # pas encore retombe : il reste sur la derniere pose
			return
		saut = Saut.AUCUN
		_jouer(animation_marche if allure > 0.0 else animation_arret)
		return
	match mode:
		Mode.LIBRE:
			_jouer(nom)
		Mode.SEUL:
			_jouer(seul)
		Mode.ENCHAINEMENT:
			_etape(etape + 1)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or commandes_bloquees:
		return
	if _souris(event):
		return
	if event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton):
		inactif = 0.0
		_prochain_geste = attente_geste
		if endormi():  # une touche le reveille
			_finir_interaction()
			_jouer(animation_arret)
			get_viewport().set_input_as_handled()
			return
	for i in mini(mouvements.size(), ACTIONS_MOUVEMENTS.size()):
		if event.is_action_pressed(ACTIONS_MOUVEMENTS[i]):
			if mouvements[i] == animation_salut:
				salut.emit()
			if mouvements[i] == animation_salut and mode == Mode.LIBRE and disponible():
				anim.saluer_en_marchant()  # en se promenant, il salue sans s'arreter
				return
			_reprendre()
			mode = Mode.SEUL
			seul = mouvements[i]
			_jouer(seul)
			return
	if event.is_action_pressed("vitesse_plus") or event.is_action_pressed("vitesse_moins"):
		changer_allure(1 if event.is_action_pressed("vitesse_plus") else -1)
		return
	if event.is_action_pressed("interagir"):
		_interagir()
		return
	if event.is_action_pressed("sauter"):
		_commencer_saut()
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


## Camera a la souris : bouton camera_souris maintenu pour tourner autour de Woinux, molette pour zoomer.
func _souris(event: InputEvent) -> bool:
	if event.is_action("camera_souris"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.is_pressed() else Input.MOUSE_MODE_VISIBLE
		return true
	if event is InputEventMouseMotion and Input.is_action_pressed("camera_souris"):
		camera_angle -= deg_to_rad(event.relative.x * souris_rotation * sensibilite)
		camera_hauteur = clampf(camera_hauteur + event.relative.y * souris_montee * sensibilite, camera_hauteur_min, camera_hauteur_max)
		return true
	var zoom := 0.0
	if event.is_action_pressed("camera_approcher"):
		zoom = -1.0
	elif event.is_action_pressed("camera_eloigner"):
		zoom = 1.0
	if zoom != 0.0:
		var d := clampf(camera_distance + zoom * zoom_pas, camera_distance_min, camera_distance_max)
		camera_hauteur *= d / camera_distance  # garde l'angle de vue
		camera_distance = d
		return true
	return false


## Remet Woinux au centre, face a la camera, et lance le Spectacle avec sa musique, une fois.
func jouer_spectacle() -> void:
	_reprendre()
	mode = Mode.SEUL
	seul = animation_musicale
	sens = 1.0
	joueur.position = Vector3.ZERO
	joueur.velocity = Vector3.ZERO
	joueur.rotation.y = 0.0
	_jouer(animation_musicale)


## Fin d'un spectacle lance par jouer_spectacle : Woinux revient au repos, libre.
## Le Spectacle (avec sa musique) est-il en train de se jouer ?
func spectacle_en_cours() -> bool:
	return anim.current_animation == animation_musicale and son.playing


## Woinux est a vous : il s'arrete ou il est et attend vos commandes.
func jouer_librement() -> void:
	_reprendre()
	son.stop()
	mode = Mode.LIBRE
	sens = 1.0
	_jouer(animation_arret)


func arreter_spectacle() -> void:
	son.stop()
	mode = Mode.LIBRE
	_jouer(animation_arret)


func _reprendre() -> void:
	_finir_interaction()
	saut = Saut.AUCUN
	en_pause = false
	son.stream_paused = false
