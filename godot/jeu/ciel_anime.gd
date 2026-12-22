extends Node3D
## Ciel anime : ombres des nuages qui glissent sur la clairiere, arc-en-ciel quand la pluie cesse
## en plein jour, etoiles filantes les nuits claires. Enfants : ArcEnCiel et EtoileFilante
## (des quads, avec les shaders shaders/arc_en_ciel et shaders/etoile_filante).

@export var ciel: NodePath = ^"../Ciel"
@export var meteo: NodePath = ^"../Meteo"
@export var camera: NodePath = ^"../Camera3D"
@export var soleil: NodePath = ^"../Cle"
@export_group("Nuages")
## Vent qui pousse les nuages (m/s), et force de leur ombre par temps (beau, pluie, brume, neige).
@export var vent := Vector2(1.6, 0.7)
@export var ombre_par_temps := PackedFloat32Array([0.8, 0.25, 0.0, 0.2])
@export_group("Arc-en-ciel")
## Secondes ou il reste apres la pluie, et distance a la camera.
@export var duree_arc := 90.0
@export var distance_arc := 160.0
@export var taille_arc := 42.0
@export_group("Etoiles filantes")
## Etoiles filantes par minute, en moyenne, les nuits de beau temps.
@export var par_minute := 5.0
@export var distance_etoile := 250.0
@export var longueur := 14.0
@export var duree_etoile := 0.8

var _decalage := Vector2.ZERO
var _ombre := 0.0
var _temps := -1
var _arc := 0.0  # secondes d'arc-en-ciel restantes
var _arc_k := 0.0
var _etoile := -1.0  # avancement (0..1), -1 : aucune
var _depart := Vector3.ZERO
var _vitesse := Vector3.ZERO


func _process(delta: float) -> void:
	var c := get_node_or_null(ciel)
	var m := get_node_or_null(meteo)
	var cam := get_node_or_null(camera) as Camera3D
	var jour: float = c.jour if c else 1.0
	var noir: float = c.obscurite if c else 0.0
	var t: int = m.temps if m else 0
	# ombres des nuages
	_decalage -= vent * delta
	var vise: float = ombre_par_temps[t] if t < ombre_par_temps.size() else 0.0
	_ombre = move_toward(_ombre, vise * jour * (1.0 - noir), delta * 0.2)
	RenderingServer.global_shader_parameter_set("ombre_nuages", _ombre)
	RenderingServer.global_shader_parameter_set("decalage_nuages", _decalage)
	# arc-en-ciel : quand la pluie cesse, de jour
	if _temps == 1 and t != 1 and t != 3:
		_arc = duree_arc
	_temps = t
	_arc = maxf(0.0, _arc - delta)
	var vise_arc := 1.0 if _arc > 0.0 and jour > 0.6 and noir < 0.5 else 0.0
	_arc_k = move_toward(_arc_k, vise_arc * minf(1.0, _arc / 8.0), delta * 0.25)
	var arc := get_node_or_null("ArcEnCiel") as MeshInstance3D
	if arc:
		arc.visible = _arc_k > 0.001 and cam != null
		if arc.visible:
			_poser_arc(arc, cam)
			(arc.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("intensite", _arc_k)
	# etoiles filantes : les nuits claires
	var e := get_node_or_null("EtoileFilante") as MeshInstance3D
	if e == null or cam == null:
		return
	if _etoile < 0.0:
		e.visible = false
		if jour < 0.1 and t == 0 and noir < 0.5 and randf() < delta * par_minute / 60.0:
			_lancer(cam)
	else:
		_etoile += delta / maxf(duree_etoile, 0.05)
		if _etoile >= 1.0:
			_etoile = -1.0
			e.visible = false
			return
		e.visible = true
		var tete := cam.global_position + _depart + _vitesse * _etoile
		var x := _vitesse.normalized()
		var z := (cam.global_position - tete).normalized()
		var y := z.cross(x).normalized()
		z = x.cross(y)
		e.global_transform = Transform3D(Basis(x * longueur, y * longueur * 0.02, z), tete - x * longueur * 0.5)
		(e.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("intensite", sin(_etoile * PI))


## L'arc se pose a l'oppose du soleil, au loin, face a la camera.
func _poser_arc(arc: MeshInstance3D, cam: Camera3D) -> void:
	var s := get_node_or_null(soleil) as Node3D
	var d := Vector3(0, 0, -1)
	if s:
		d = -s.global_basis.z  # la lumiere va dans ce sens : l'arc est devant, dos au soleil
	d.y = 0.0
	if d.length() < 0.01:
		d = -cam.global_basis.z
	d = d.normalized()
	var centre := cam.global_position + d * distance_arc + Vector3.DOWN * taille_arc * 0.15
	arc.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP) * Basis.from_scale(Vector3(taille_arc * 2.0, taille_arc, 1.0)), centre + Vector3.UP * taille_arc * 0.5)


func _lancer(cam: Camera3D) -> void:
	# dans le champ de la camera, en haut de l'image
	var avant := -cam.global_basis.z
	avant.y = 0.0
	avant = avant.normalized()
	var a := deg_to_rad(randf_range(-cam.fov * 0.6, cam.fov * 0.6))
	var dir := avant.rotated(Vector3.UP, a)
	var haut := deg_to_rad(randf_range(cam.fov * 0.15, cam.fov * 0.4)) - cam.global_rotation.x * 0.0
	dir = (dir * cos(haut) + Vector3.UP * sin(haut)).normalized()
	_depart = dir * distance_etoile
	var cote := dir.cross(Vector3.UP).normalized() * (1.0 if randf() < 0.5 else -1.0)
	_vitesse = (cote + Vector3.DOWN * randf_range(0.3, 0.7)).normalized() * distance_etoile * deg_to_rad(cam.fov * 0.35)
	_etoile = 0.0
