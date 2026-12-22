class_name Fantome
extends Node3D
## Fantome de la course : pendant une course, la position, l'orientation et l'animation de Woinux
## sont notees « frequence » fois par seconde ; quand le record tombe, ce trajet est garde dans
## « fichier ». A la course suivante, un Woinux transparent (« modele ») rejoue le meilleur trajet.

@export var modele: PackedScene = preload("res://personnage/woinux.tscn")
@export var fichier := "user://fantome_course.cfg"
@export var frequence := 10.0
## 0 : opaque, 1 : invisible.
@export_range(0.0, 1.0) var transparence := 0.65
## Teinte ajoutee par-dessus (l'alpha regle sa force).
@export var teinte := Color(0.6, 0.85, 1.0, 0.35)
@export var main: NodePath = ^"../.."

var _positions := PackedVector3Array()
var _angles := PackedFloat32Array()
var _animations := PackedStringArray()
var _echelle := 1.0
var _note := false
var _t := 0.0
# trajet rejoue
var _rejeu := {}
var _joue := false
var _fantome: Node3D
var _lecteur: AnimationPlayer


func _ready() -> void:
	_charger()


func a_un_fantome() -> bool:
	return not _rejeu.is_empty()


## Depart de la course : on commence a noter et le fantome part, s'il y en a un.
func depart() -> void:
	_positions.clear()
	_angles.clear()
	_animations.clear()
	_note = true
	_t = 0.0
	_noter()
	if a_un_fantome():
		_creer()
		_fantome.visible = true
		_joue = true
		_placer(0.0)


## Fin de la course : record bat (garder le trajet) ou non.
func arrivee(record: bool) -> void:
	_note = false
	_noter()
	if record:
		_rejeu = {"positions": _positions.duplicate(), "angles": _angles.duplicate(),
			"animations": _animations.duplicate(), "echelle": _echelle}
		var c := ConfigFile.new()
		for k in _rejeu:
			c.set_value("fantome", k, _rejeu[k])
		c.set_value("fantome", "frequence", frequence)
		c.save(fichier)


## Course abandonnee ou finie : le fantome disparait.
func arreter() -> void:
	_note = false
	_joue = false
	if _fantome:
		_fantome.visible = false


func _charger() -> void:
	var c := ConfigFile.new()
	if c.load(fichier) != OK:
		return
	var p: PackedVector3Array = c.get_value("fantome", "positions", PackedVector3Array())
	if p.size() < 2:
		return
	_rejeu = {"positions": p, "angles": c.get_value("fantome", "angles", PackedFloat32Array()),
		"animations": c.get_value("fantome", "animations", PackedStringArray()),
		"echelle": c.get_value("fantome", "echelle", 1.0)}
	frequence = c.get_value("fantome", "frequence", frequence)


func _creer() -> void:
	if _fantome:
		return
	_fantome = modele.instantiate()
	_fantome.name = "Woinux"
	add_child(_fantome)
	_fantome.top_level = true
	var surcouche := StandardMaterial3D.new()
	surcouche.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surcouche.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	surcouche.albedo_color = teinte
	for m in _fantome.find_children("*", "GeometryInstance3D", true, false):
		var g := m as GeometryInstance3D
		g.transparency = transparence
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.material_overlay = surcouche
	_lecteur = _fantome.find_child("AnimationPlayer", true, false) as AnimationPlayer


func _noter() -> void:
	var m := get_node_or_null(main)
	if m == null:
		return
	var w := m.joueur.get_node_or_null("Woinux") as Node3D
	var n: Node3D = w if w else m.joueur
	_positions.append(n.global_position)
	_angles.append(n.global_basis.get_euler().y)
	_echelle = n.global_basis.get_scale().x
	var a: String = m.anim.current_animation
	if m.anim.libre or a == "":
		var v: Vector3 = m.joueur.velocity
		a = "Marcher" if Vector2(v.x, v.z).length() > 0.3 else "Repos"
	_animations.append(a)


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	if _note:
		_t += delta
		while _positions.size() < floori(_t * frequence) + 1:
			_noter()
	elif _joue:
		_t += delta
	if _joue:
		_placer(_t)


func _placer(t: float) -> void:
	var p: PackedVector3Array = _rejeu["positions"]
	var a: PackedFloat32Array = _rejeu["angles"]
	var x := t * frequence
	var i := floori(x)
	if i >= p.size() - 1:
		_joue = false
		var tw := create_tween()
		tw.tween_interval(1.5)
		tw.tween_callback(func(): if not _joue: _fantome.visible = false)
		i = p.size() - 2
		x = i + 1.0
	var k := x - i
	var e: float = _rejeu["echelle"]
	_fantome.global_transform = Transform3D(Basis(Vector3.UP, lerp_angle(a[i], a[i + 1], k)).scaled(Vector3.ONE * e),
		p[i].lerp(p[i + 1], k))
	var noms: PackedStringArray = _rejeu["animations"]
	if _lecteur and i < noms.size():
		var nom := noms[i]
		if _lecteur.has_animation(nom) and _lecteur.current_animation != nom:
			_lecteur.play(nom, 0.25)
