extends Node3D
## Les lucioles attrapees (Partie.lucioles) tournent autour de Woinux dans le noir d'une grotte
## (noeuds du groupe « grotte ») et l'eclairent : plus il en a, plus on y voit.

@export var maximum := 10
## Lumiere par luciole, et portee de base plus par luciole.
@export var energie := 0.25
@export var portee := 2.0
@export var portee_par_luciole := 0.35
@export var couleur := Color(0.85, 1.0, 0.45)
## Rayon et hauteur de la ronde.
@export var rayon := 0.7
@export var hauteur := 1.2

var _boules: Array[MeshInstance3D] = []
var _t := 0.0
var _k := 0.0


func _ready() -> void:
	var m := SphereMesh.new()
	m.radius = 0.03
	m.height = 0.06
	m.radial_segments = 8
	m.rings = 4
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = couleur
	mat.emission_enabled = true
	mat.emission = couleur
	mat.emission_energy_multiplier = 3.0
	m.material = mat
	for i in maximum:
		var b := MeshInstance3D.new()
		b.mesh = m
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.visible = false
		add_child(b)
		_boules.append(b)


func _process(delta: float) -> void:
	_t += delta
	var noir := get_tree().get_nodes_in_group("grotte").any(func(g): return g.dedans)
	_k = move_toward(_k, 1.0 if noir else 0.0, delta)
	var n := mini(get_tree().root.get_node("Partie").lucioles, maximum)
	var l := get_node_or_null("Lumiere") as OmniLight3D
	if l:
		l.light_color = couleur
		l.light_energy = energie * n * _k
		l.omni_range = portee + portee_par_luciole * n
		l.visible = l.light_energy > 0.001
		l.position.y = hauteur
	for i in _boules.size():
		var b := _boules[i]
		b.visible = i < n and _k > 0.05
		if b.visible:
			var a := _t * (0.8 + 0.13 * i) + i * TAU / maxf(n, 1)
			b.position = Vector3(cos(a) * rayon * (0.8 + 0.3 * sin(_t + i)), hauteur + 0.35 * sin(_t * 1.7 + i * 1.3), sin(a) * rayon)
			b.scale = Vector3.ONE * _k * (0.8 + 0.3 * sin(_t * 9.0 + i * 2.0))
