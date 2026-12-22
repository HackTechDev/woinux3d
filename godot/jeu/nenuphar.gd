extends MeshInstance3D
## Nenuphar : il flotte en tanguant doucement, et se met a tanguer fort quand Woinux passe a cote
## dans l'eau (les vagues), puis se calme.

@export var portee := 1.4
## Tangage au repos et quand Woinux passe, en degres ; amortissement par seconde.
@export var tangage_repos := 1.5
@export var tangage_vagues := 9.0
@export var amortissement := 0.8

var _base := Transform3D.IDENTITY
var _joueur: Node3D
var _avant := Vector3.ZERO
var _force := 0.0
var _t := randf() * 10.0


func _ready() -> void:
	_base = transform
	if not Engine.is_editor_hint():
		var sc := get_tree().current_scene
		_joueur = sc.get_node_or_null("Joueur") if sc else null
		if not _joueur:
			_joueur = get_tree().root.find_child("Joueur", true, false)
	if _joueur:
		_avant = _joueur.global_position


func _process(delta: float) -> void:
	_t += delta
	if _joueur:
		var p := _joueur.global_position
		var bouge := Vector2(p.x - _avant.x, p.z - _avant.z).length() / maxf(delta, 0.001)
		_avant = p
		var d := Vector2(p.x - global_position.x, p.z - global_position.z).length()
		if d < portee and bouge > 0.2:
			_force = minf(1.0, _force + delta * 2.0 * (1.0 - d / portee) * minf(bouge, 2.0))
	_force = maxf(0.0, _force - delta * amortissement * _force - delta * 0.05)
	var a := deg_to_rad(tangage_repos + tangage_vagues * _force)
	var rx := sin(_t * 1.7) * a
	var rz := sin(_t * 1.3 + 1.0) * a
	transform = Transform3D(_base.basis * Basis.from_euler(Vector3(rx, 0, rz)), _base.origin + Vector3(0, sin(_t * 2.1) * 0.006 * (1.0 + 3.0 * _force), 0))
