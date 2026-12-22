extends Node
## Mode deux joueurs (action deux_joueurs, F2, ou bouton du menu) : Tux (jeu/joueur2.tscn) arrive a
## cote de Woinux et l'ecran se partage en deux (interface/ecran_partage.tscn) : a gauche la
## camera de Woinux, a droite celle de Tux, qui le suit de dos.

@export var joueur2: PackedScene = preload("res://jeu/joueur2.tscn")
@export var ecran: PackedScene = preload("res://interface/ecran_partage.tscn")
@export var main: NodePath = ^".."
@export var interface: NodePath = ^"../Interface"
## Ou Tux apparait, par rapport a Woinux (dans son repere).
@export var depart := Vector3(1.4, 0.3, -0.6)
## Camera de Tux : distance derriere lui, hauteur, et souplesse.
@export var distance := 4.5
@export var hauteur := 2.2
@export var souplesse := 4.0
## Champ vertical des deux cameras en ecran partage, en degres.
@export var champ := 24.0

var actif := false
## La camera de Tux le filme de face (concours de danse), au lieu de le suivre de dos.
var de_face := false
var tux: CharacterBody3D
var _ecran: Control


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("deux_joueurs") and not event.is_echo():
		basculer()
		get_viewport().set_input_as_handled()


func basculer() -> void:
	activer(not actif)


func activer(oui: bool) -> void:
	if oui == actif:
		return
	actif = oui
	var m := get_node_or_null(main)
	if oui:
		tux = joueur2.instantiate()
		tux.name = "Joueur2"
		m.add_child(tux)
		var j: Node3D = m.joueur
		tux.global_position = j.global_transform * depart
		tux.rotation.y = j.rotation.y
		_ecran = ecran.instantiate()
		var i := get_node_or_null(interface)
		i.add_child(_ecran)
		i.move_child(_ecran, 0)  # sous l'interface
		var monde := get_viewport().find_world_3d()
		for sv in _ecran.find_children("*", "SubViewport", true, false):
			(sv as SubViewport).world_3d = monde
		for c in _ecran.find_children("*", "Camera3D", true, false):
			var cam := c as Camera3D
			cam.keep_aspect = Camera3D.KEEP_HEIGHT
			cam.fov = champ
			cam.current = true
		get_viewport().disable_3d = true  # l'ecran entier ne dessine plus : les deux moities le font
		_placer_camera2(1.0)
		_annoncer("Deux joueurs : Tux se mène avec I J K L et U (ou la manette).")
	else:
		get_viewport().disable_3d = false
		if _ecran:
			_ecran.queue_free()
		if tux:
			tux.queue_free()
		_ecran = null
		tux = null
		_annoncer("Un seul joueur.")


func _annoncer(t: String) -> void:
	var p := get_tree().root.get_node_or_null("Partie")
	if p:
		p.annoncer(t)


func _process(delta: float) -> void:
	if not actif or _ecran == null:
		return
	var m := get_node_or_null(main)
	var c1 := _ecran.get_node_or_null("Gauche/Vue/Camera") as Camera3D
	if m and c1:
		c1.global_transform = m.camera.global_transform
	_placer_camera2(clampf(souplesse * delta, 0.0, 1.0))


func _placer_camera2(k: float) -> void:
	var c2 := _ecran.get_node_or_null("Droite/Vue/Camera") as Camera3D if _ecran else null
	if c2 == null or tux == null:
		return
	var vise := tux.global_position + Vector3.UP * 0.8
	var p := tux.global_position + tux.global_basis.z * distance * (1.0 if de_face else -1.0) + Vector3.UP * hauteur
	c2.global_position = c2.global_position.lerp(p, k) if k < 1.0 else p
	c2.look_at(vise)
