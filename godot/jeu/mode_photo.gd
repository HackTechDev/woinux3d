extends Control
## Mode photo (action mode_photo, O) : le jeu se fige, la camera devient libre (Z Q S D pour
## avancer et se decaler, A et E pour monter et descendre, clic droit maintenu pour regarder),
## Woinux prend une pose, un filtre et un flou de profondeur s'ajoutent, puis on prend la photo
## (noeud Photo). Le panneau est cache sur la photo ; le filtre (calque Filtre) y est.

@export var main: NodePath = ^"../.."
@export var photo: NodePath = ^"../../Photo"
## Calque du filtre (ColorRect avec shaders/filtre_photo.gdshader).
@export var filtre: NodePath = ^"../../FiltrePhoto/Ecran"
## Poses : nom affiche -> [animation, secondes dans l'animation].
@export var poses: Dictionary[String, Array] = {
	"Comme il est": ["", 0.0],
	"Salut": ["Saluer", 0.6],
	"Saut": ["Sauter", 0.45],
	"Rire": ["Rire", 0.8],
	"Danse": ["Spectacle", 3.0],
	"Lecture": ["Lire", 1.2],
	"Sieste": ["Dormir", 2.5],
	"Glissade": ["Glisser", 0.6],
}
@export var filtres := PackedStringArray(["Aucun", "Sépia", "Noir et blanc", "Ancien", "Couleurs vives"])
## Vitesse de la camera libre (m/s) et de la souris (degres par pixel).
@export var vitesse := 3.0
@export var souris := 0.25

var actif := false
var _camera_avant := Transform3D.IDENTITY
var _attributs_avant: CameraAttributes
var _attributs: CameraAttributesPractical
var _regarde := false
var _lacet := 0.0
var _tangage := 0.0


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	var p := $Panneau/Contenu/Grille/Pose as OptionButton
	for n in poses:
		p.add_item(n)
	p.item_selected.connect(func(i): poser(poses.keys()[i]))
	var f := $Panneau/Contenu/Grille/Filtre as OptionButton
	for n in filtres:
		f.add_item(n)
	f.item_selected.connect(_filtrer)
	$Panneau/Contenu/Grille/Flou.value_changed.connect(func(_v): _flou())
	$Panneau/Contenu/Grille/Vignette.value_changed.connect(func(v): _materiau_filtre().set_shader_parameter("vignette", v) if _materiau_filtre() else null)
	$Panneau/Contenu/Prendre.pressed.connect(prendre)
	$Panneau/Contenu/Quitter.pressed.connect(quitter)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("mode_photo"):
		if actif:
			quitter()
		else:
			entrer()
		get_viewport().set_input_as_handled()
	elif actif and event.is_action_pressed("ui_cancel"):
		quitter()
		get_viewport().set_input_as_handled()
	elif actif and event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
		_regarde = event.pressed
		get_viewport().set_input_as_handled()
	elif actif and _regarde and event is InputEventMouseMotion:
		var r := (event as InputEventMouseMotion).relative
		_lacet -= deg_to_rad(r.x * souris)
		_tangage = clampf(_tangage - deg_to_rad(r.y * souris), -1.4, 1.4)
		get_viewport().set_input_as_handled()


func _main() -> Node:
	return get_node_or_null(main)


func entrer() -> void:
	var m := _main()
	if m == null or m.commandes_bloquees:
		return
	actif = true
	visible = true
	var cam: Camera3D = m.camera
	_camera_avant = cam.global_transform
	var e := cam.global_basis.get_euler()
	_tangage = e.x
	_lacet = e.y
	_attributs_avant = cam.attributes
	_attributs = CameraAttributesPractical.new()
	cam.attributes = _attributs
	m.commandes_bloquees = true
	get_tree().paused = true
	$Panneau/Contenu/Grille/Pose.select(0)
	$Panneau/Contenu/Prendre.grab_focus()
	_flou()


func quitter() -> void:
	if not actif:
		return
	actif = false
	visible = false
	_regarde = false
	var m := _main()
	if m:
		var cam: Camera3D = m.camera
		cam.global_transform = _camera_avant
		cam.attributes = _attributs_avant
		m.commandes_bloquees = false
		if m.geste != "" and poses.values().any(func(p): return p[0] == m.geste):
			m.geste = ""
			m._jouer(m.animation_repos if "animation_repos" in m else "Repos")
	_filtrer(0)
	($Panneau/Contenu/Grille/Filtre as OptionButton).select(0)
	get_tree().paused = false


## Fait prendre a Woinux la pose « nom » : l'animation joue jusqu'au moment choisi, puis se fige.
func poser(nom: String) -> void:
	var m := _main()
	if m == null or not poses.has(nom):
		return
	var p: Array = poses[nom]
	if p[0] == "":
		return
	m.geste = p[0]
	m._jouer(p[0])
	get_tree().paused = false
	m.process_mode = Node.PROCESS_MODE_DISABLED  # Woinux s'anime, le reste du jeu (camera...) non
	m.anim.process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(p[1], true, false, true).timeout
	m.anim.process_mode = Node.PROCESS_MODE_INHERIT
	m.process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().paused = actif


func _materiau_filtre() -> ShaderMaterial:
	var f := get_node_or_null(filtre) as CanvasItem
	return f.material as ShaderMaterial if f else null


func _filtrer(i: int) -> void:
	var f := get_node_or_null(filtre) as CanvasItem
	if f == null:
		return
	f.visible = i > 0 or $Panneau/Contenu/Grille/Vignette.value > 0.0
	var mat := _materiau_filtre()
	if mat:
		mat.set_shader_parameter("filtre", i)


## Flou de profondeur : net autour de Woinux, flou devant et derriere (0 : aucun).
func _flou() -> void:
	if _attributs == null:
		return
	var k: float = $Panneau/Contenu/Grille/Flou.value
	var m := _main()
	var d := 4.0
	if m:
		d = m.camera.global_position.distance_to(m.joueur.global_position + Vector3.UP)
	_attributs.dof_blur_far_enabled = k > 0.0
	_attributs.dof_blur_near_enabled = k > 0.0
	_attributs.dof_blur_far_distance = d + 1.0
	_attributs.dof_blur_far_transition = 3.0
	_attributs.dof_blur_near_distance = maxf(0.3, d - 1.2)
	_attributs.dof_blur_near_transition = 1.0
	_attributs.dof_blur_amount = k * 0.25


func prendre() -> void:
	var p := get_node_or_null(photo)
	if p and p.has_method("prendre"):
		p.prendre()


func _process(delta: float) -> void:
	if not actif:
		return
	var m := _main()
	if m == null:
		return
	var cam: Camera3D = m.camera
	var b := Basis.from_euler(Vector3(_tangage, _lacet, 0.0))
	var dep := Vector3.ZERO
	dep += -b.z * Input.get_axis("reculer", "avancer")
	dep += b.x * Input.get_axis("tourner_gauche", "tourner_droite")
	if Input.is_key_pressed(KEY_E):
		dep += Vector3.UP
	if Input.is_key_pressed(KEY_A):
		dep += Vector3.DOWN
	cam.global_transform = Transform3D(b, cam.global_position + dep * vitesse * delta)
	if _attributs and _attributs.dof_blur_far_enabled:
		_flou()

