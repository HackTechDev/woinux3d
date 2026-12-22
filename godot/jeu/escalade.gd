extends Node
## Escalade : Woinux grimpe sur un rocher ou une souche depuis une prise (jeu/grimpable.gd). Il
## se hisse en se penchant en arriere, aileron apres aileron, puis s'avance sur le sommet. Pendant
## la grimpe, ce noeud le conduit (Scene.pilote). Pour redescendre, il suffit de sauter ou de marcher.

@export var scene: NodePath = ^"../.."
## Duree de la grimpe : fixe, plus par metre de hauteur.
@export var duree_base := 0.5
@export var duree_metre := 0.55
## Part de la grimpe passee a monter (le reste : s'avancer sur le sommet).
@export_range(0.1, 0.95) var part_montee := 0.75
## Inclinaison du corps en grimpant, en degres (vers l'arriere : negative).
@export var inclinaison := -28.0
## Cadence de l'animation de marche jouee en grimpant.
@export var cadence := 1.8

var _depart := Vector3.ZERO
var _arrivee := Vector3.ZERO
var _t := 0.0
var _duree := 1.0
@onready var _scene: Node = get_node(scene)

## Emis quand Woinux arrive en haut.
signal arrive(sommet: Vector3)


func _ready() -> void:
	add_to_group("escalade")


func en_cours() -> bool:
	return _scene.pilote == self


func grimper(sommet: Vector3) -> void:
	var s := _scene
	if s.pilote:
		return
	s.zone = null
	s.geste = ""
	var j: CharacterBody3D = s.joueur
	_depart = j.global_position
	_arrivee = sommet
	var vers := Vector3(sommet.x - _depart.x, 0, sommet.z - _depart.z)
	j.rotation.y = atan2(vers.x, vers.z)
	_duree = duree_base + duree_metre * maxf(sommet.y - _depart.y, 0.0)
	_t = 0.0
	s.pilote = self
	s.allure = 0.0
	s.sens = 1.0
	s._jouer.call_deferred(s.animation_marche)  # apres l'animation de la prise, jouee par Scene._interagir


func piloter(delta: float) -> void:
	var s := _scene
	if s.en_pause:
		return
	_t += delta / _duree
	var j: CharacterBody3D = s.joueur
	var k := minf(_t, 1.0)
	var p: Vector3
	if k < part_montee:  # il se hisse, en s'approchant un peu
		var f := k / part_montee
		p = _depart.lerp(Vector3(_arrivee.x, _depart.y, _arrivee.z), f * 0.3)
		p.y = lerpf(_depart.y, _arrivee.y + 0.05, sin(f * PI / 2.0))
	else:  # puis il s'avance sur le sommet
		var f := (k - part_montee) / (1.0 - part_montee)
		var haut := _depart.lerp(Vector3(_arrivee.x, _depart.y, _arrivee.z), 0.3)
		haut.y = _arrivee.y + 0.05
		p = haut.lerp(_arrivee + Vector3.UP * 0.05, f)
	j.global_position = p
	j.velocity = Vector3.ZERO
	s.anim.speed_scale = cadence
	var penche := deg_to_rad(inclinaison) if k < part_montee else 0.0
	s.corps.rotation.x = lerp_angle(s.corps.rotation.x, penche, minf(1.0, 10.0 * delta))
	if _t >= 1.0:
		s.pilote = null
		s.allure = 0.0
		s._jouer(s.animation_arret)
		arrive.emit(_arrivee)
