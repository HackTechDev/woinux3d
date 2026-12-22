extends Node3D
## Tour de guet : on y monte par l'echelle (prise d'escalade). En haut, E (Interaction Vue) fait
## tourner la camera Panorama tout autour pendant « duree » secondes, et toute la carte se devoile.

@export var duree := 14.0
## Rayon devoile sur la carte depuis la tour (assez pour toute la foret).
@export var rayon_carte := 200.0
## Inclinaison de la camera vers le bas (degres) pendant le panorama.
@export var plongee := 12.0

var _t := -1.0
var _main: Node
var _cam_jeu: Camera3D


func _ready() -> void:
	var v := get_node_or_null("Vue")
	if v:
		v.declenchee.connect(func(j): observer(j))


## Panorama depuis la tour ; « joueur » est Woinux (son parent, la scene, garde les commandes).
func observer(joueur: Node3D = null) -> void:
	var c := get_node_or_null("Panorama") as Camera3D
	if c == null or _t >= 0.0:
		return
	_main = joueur.get_parent() if joueur else get_tree().current_scene
	if _main and "commandes_bloquees" in _main:
		_main._finir_interaction()
		_main.commandes_bloquees = true
	_cam_jeu = get_viewport().get_camera_3d()
	c.make_current()
	_t = 0.0
	var carte := get_tree().get_first_node_in_group("carte")
	if carte:
		carte.devoiler(global_position, rayon_carte)
	Partie.annoncer(tr("Depuis la tour, toute la carte se dévoile !"))


func _process(delta: float) -> void:
	if _t < 0.0:
		return
	_t += delta
	var c := get_node("Panorama") as Camera3D
	c.rotation = Vector3(deg_to_rad(-plongee), TAU * _t / duree, 0)
	if _t >= duree or Input.is_action_just_pressed("ui_cancel"):
		_t = -1.0
		if _cam_jeu and is_instance_valid(_cam_jeu):
			_cam_jeu.make_current()
		if _main and "commandes_bloquees" in _main:
			_main.commandes_bloquees = false
