class_name Melange
extends AnimationTree
## Animations de Woinux, melangees (arbre jeu/melange.tres, cree par outils/creer_melange.gd) :
## - en deplacement libre, le repos et la marche se fondent l'un dans l'autre selon la vitesse
##   (« pas », de 0 a l'arret a 1 en marche), et la cadence des pas suit l'allure jusqu'a la course ;
## - « saluer_en_marchant » fait saluer l'aileron gauche par-dessus, en marchant ou a l'arret ;
## - toute autre animation (gestes, saut, Spectacle...) se joue en fondu, sur deux voies a et b.
## Il remplace l'AnimationPlayer de Woinux, dont il reprend les fonctions utilisees par le jeu
## (play, seek, current_animation...), et l'arrete.

## Emis a la fin d'une animation jouee par play() (pas celles de la marche, qui bouclent).
signal fini(nom: StringName)

@export var animation_repos := "Repos"
@export var animation_marche := "Marcher"
## Fondu par defaut, en secondes, et temps pour passer du repos a la marche.
@export var fondu := 0.3
@export var fondu_allure := 0.35
## L'AnimationPlayer d'origine, mis hors service.
@export var lecteur: NodePath = ^"../AnimationPlayer"

## Le noeud principal dit si Woinux se deplace librement : repos et marche s'y melangent.
var libre := false
## Part de marche voulue (0 a 1), donnee par le noeud principal selon la vitesse.
var pas := 0.0
## Vitesse de lecture : la cadence de marche en deplacement libre, 0 en pause.
var speed_scale := 1.0
var current_animation := ""
var assigned_animation := ""
var current_animation_position := 0.0

var _voie := "a"
var _vitesse := 1.0
var _longueur := 0.0
var _locomotion := true
var _libre := 0.0  # 0 : repos et marche, 1 : voies a et b
var _ab := 0.0
var _allure := 0.0
var _duree := 0.3
var _en_cours := false


func _ready() -> void:
	var p := get_node_or_null(lecteur) as AnimationPlayer
	if p:
		p.stop()
		p.active = false
	callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	animation_finished.connect(_arbre_fini)
	active = true


func is_playing() -> bool:
	return _locomotion or _en_cours


func stop(_garder := false) -> void:
	_en_cours = false


func seek(t: float, _maj := false) -> void:
	if _locomotion:
		return
	set("parameters/seek_%s/seek_request" % _voie, t)
	current_animation_position = t
	_en_cours = t < _longueur


func play(nom: StringName = &"", duree := -1.0, vitesse := 1.0, arriere := false) -> void:
	var n := String(nom)
	if not has_animation(n):
		push_warning("Animation inconnue : %s" % n)
		return
	_duree = fondu if duree < 0.0 else duree
	current_animation = n
	assigned_animation = n
	current_animation_position = 0.0
	if libre and (n == animation_repos or n == animation_marche):
		_locomotion = true
		var m := tree_root.get_node("marche") as AnimationNodeAnimation
		if m:
			m.play_mode = AnimationNodeAnimation.PLAY_MODE_BACKWARD if arriere else AnimationNodeAnimation.PLAY_MODE_FORWARD
		return
	# autre animation : sur la voie libre, en fondu depuis ce qui se jouait ; le salut en cours
	# s'efface (cache, il resterait fige et reprendrait plus tard)
	if salue():
		set("parameters/salut/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	var montre := _libre > 0.001
	if montre:
		_voie = "b" if _voie == "a" else "a"
	var a := tree_root.get_node(_voie) as AnimationNodeAnimation
	a.animation = n
	a.play_mode = AnimationNodeAnimation.PLAY_MODE_BACKWARD if arriere else AnimationNodeAnimation.PLAY_MODE_FORWARD
	_vitesse = absf(vitesse)
	_longueur = get_animation(n).length
	set("parameters/vitesse_%s/scale" % _voie, _vitesse)
	set("parameters/seek_%s/seek_request" % _voie, _longueur if arriere else 0.0)
	if not montre:  # rien a fondre : la voie s'affiche directement
		_ab = 1.0 if _voie == "b" else 0.0
		set("parameters/ab/blend_amount", _ab)
	_locomotion = false
	_en_cours = true


## Salue de l'aileron gauche par-dessus ce qu'il fait (marche ou repos).
func saluer_en_marchant() -> void:
	set("parameters/salut/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func salue() -> bool:
	return get("parameters/salut/active")


func _process(delta: float) -> void:
	var k := delta / maxf(_duree, 0.01)
	_libre = move_toward(_libre, 0.0 if _locomotion else 1.0, k)
	_ab = move_toward(_ab, 1.0 if _voie == "b" else 0.0, k)
	_allure = move_toward(_allure, clampf(pas, 0.0, 1.0), delta / maxf(fondu_allure, 0.01))
	set("parameters/libre/blend_amount", _libre)
	set("parameters/ab/blend_amount", _ab)
	set("parameters/allure/blend_amount", _allure)
	if speed_scale == 0.0:  # pause
		advance(0.0)
		return
	if _locomotion:
		set("parameters/cadence/scale", absf(speed_scale))
		advance(delta)
	else:
		advance(delta * absf(speed_scale))
		if _en_cours:
			current_animation_position = minf(current_animation_position + delta * absf(speed_scale) * _vitesse, _longueur)


func _arbre_fini(nom: StringName) -> void:
	# seule compte l'animation de la voie affichee (l'autre s'efface)
	if _locomotion or String(nom) != current_animation:
		return
	var a := tree_root.get_node(_voie) as AnimationNodeAnimation
	if a.animation != nom:
		return
	_en_cours = false
	current_animation_position = _longueur
	fini.emit(nom)
