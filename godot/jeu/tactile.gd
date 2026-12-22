extends Control
## Commandes tactiles (tablette, version web) : un stick a gauche (noeud Gauche/Stick), des boutons
## (TouchScreenButton de Droite et de Gauche, chacun avec son action), et glisser le doigt ailleurs
## sur la moitie droite de l'ecran tourne la camera. Gauche et Droite suivent les coins bas de
## l'ecran : la position des boutons dans l'editeur est comptee depuis leur coin bas.

enum Affichage { AUTO, TOUJOURS, JAMAIS }
## AUTO : seulement si l'appareil a un ecran tactile.
@export var affichage := Affichage.AUTO
@export var main: NodePath = ^"../.."
## Aide des touches du clavier, effacee tant que les commandes tactiles sont la.
@export var aide: NodePath = ^"../Aide"
## Degres de camera par pixel glisse, a l'horizontale et a la verticale (hauteur en m par pixel).
@export var camera_par_pixel := 0.35
@export var hauteur_par_pixel := 0.015

var _doigt_camera := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(_placer)
	_placer()


func actif() -> bool:
	match affichage:
		Affichage.TOUJOURS:
			return true
		Affichage.JAMAIS:
			return false
	return DisplayServer.is_touchscreen_available()


func _placer() -> void:
	var s := get_viewport_rect().size
	var g := get_node_or_null("Gauche") as Node2D
	var d := get_node_or_null("Droite") as Node2D
	if g:
		g.position = Vector2(0, s.y)
	if d:
		d.position = s


func _process(_delta: float) -> void:
	var m := get_node_or_null(main)
	var bloque: bool = m != null and m.commandes_bloquees
	var v := actif() and not bloque
	var a := get_node_or_null(aide) as CanvasItem
	if a:
		a.modulate.a = 0.0 if actif() else 1.0
	if visible != v:
		visible = v
		var st := get_node_or_null("Gauche/Stick")
		if st and not v:
			st.relacher()
	_placer()


func _sur_un_bouton(p: Vector2) -> bool:
	for b in find_children("*", "TouchScreenButton", true, false):
		var t := b as TouchScreenButton
		var r := t.shape as CircleShape2D
		if r and (p - t.global_position).length() < r.radius * t.global_scale.x + 10.0:
			return true
	return false


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var m := get_node_or_null(main)
	if m == null:
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and _doigt_camera < 0 and t.position.x > get_viewport_rect().size.x * 0.5 and not _sur_un_bouton(t.position):
			_doigt_camera = t.index
		elif not t.pressed and t.index == _doigt_camera:
			_doigt_camera = -1
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == _doigt_camera:
		var r := (event as InputEventScreenDrag).relative
		m.camera_angle -= deg_to_rad(r.x * camera_par_pixel)
		m.camera_hauteur = clampf(m.camera_hauteur + r.y * hauteur_par_pixel, m.camera_hauteur_min, m.camera_hauteur_max)
