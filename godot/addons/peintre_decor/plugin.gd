@tool
extends EditorPlugin
## Peintre de decor : un panneau (a droite) pour peindre arbres, rochers, fleurs et herbe sur le
## sol de decor/clairiere.tscn, directement dans la vue 3D, ou pour les effacer.
## Ouvrir decor/clairiere.tscn, cocher « Peindre », choisir l'outil, puis cliquer ou glisser sur
## le sol ; Maj + clic efface. Chaque trait s'annule avec Ctrl+Z.

const GOMME := "Gomme"

var dock: VBoxContainer
var actif: CheckButton
var choix: OptionButton
var rayon: SpinBox
var densite: SpinBox
var note: Label

var pinceau: PinceauDecor
var curseur: MeshInstance3D
var dernier := Vector3.INF
var en_trait := false
var gomme_trait := false
var crees: Array[Node3D] = []
var retires: Array[Node3D] = []
var avant := {}  # nom du MultiMesh -> etat avant le trait


func _enter_tree() -> void:
	dock = VBoxContainer.new()
	dock.name = "Peintre de décor"
	actif = CheckButton.new()
	actif.text = "Peindre"
	actif.toggled.connect(_activer)
	dock.add_child(actif)
	choix = OptionButton.new()
	for o in PinceauDecor.OUTILS:
		choix.add_item(o)
	choix.add_item(GOMME)
	dock.add_child(_ligne("Outil", choix))
	rayon = _nombre(0.5, 15.0, 0.5, 3.0, " m")
	dock.add_child(_ligne("Rayon", rayon))
	densite = _nombre(1, 60, 1, 6, "")
	dock.add_child(_ligne("Éléments par touche", densite))
	note = Label.new()
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 180
	dock.add_child(note)
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)
	scene_changed.connect(func(_r): _preparer())
	_preparer()


func _exit_tree() -> void:
	_cacher_curseur()
	remove_control_from_docks(dock)
	dock.queue_free()


func _ligne(texte: String, c: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := Label.new()
	l.text = texte
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(c)
	return h


func _nombre(mini: float, maxi: float, pas: float, valeur: float, suffixe: String) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = mini
	s.max_value = maxi
	s.step = pas
	s.value = valeur
	s.suffix = suffixe
	return s


## La scene editee, si c'est un decor a peindre (sol en relief, groupes Arbres et Rochers).
func _racine() -> Node3D:
	var r := get_editor_interface().get_edited_scene_root() as Node3D
	if r and r.has_node("Sol/Collision/Relief") and r.has_node("Arbres") and r.has_node("Rochers"):
		return r
	return null


func _preparer() -> void:
	var r := _racine()
	pinceau = PinceauDecor.new(r) if r else null
	if not r:
		_cacher_curseur()
	note.text = ("Clic ou glisser : peindre. Maj + clic : effacer. Ctrl+Z annule un trait." if r
		else "Ouvrez decor/clairiere.tscn pour peindre le décor.")


func _activer(oui: bool) -> void:
	_preparer()
	var r := _racine()
	if oui and r:  # la vue 3D ne transmet ses clics qu'au greffon qui « gere » la selection
		get_editor_interface().edit_node(r)
	if not oui:
		_cacher_curseur()


func _handles(object: Object) -> bool:
	return actif != null and actif.button_pressed and object is Node and _racine() != null


func _forward_3d_gui_input(camera: Camera3D, event: InputEvent) -> int:
	if not actif.button_pressed or pinceau == null or _racine() == null:
		return AFTER_GUI_INPUT_PASS
	if not (event is InputEventMouse):
		return AFTER_GUI_INPUT_PASS
	var e := event as InputEventMouse
	var p := pinceau.toucher_sol(camera.project_ray_origin(e.position), camera.project_ray_normal(e.position))
	_montrer_curseur(p)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if p == Vector3.INF:
				return AFTER_GUI_INPUT_PASS
			_commencer(event.shift_pressed or choix.get_item_text(choix.selected) == GOMME)
			_toucher(p)
		elif en_trait:
			_finir()
		return AFTER_GUI_INPUT_STOP
	if event is InputEventMouseMotion and en_trait and p != Vector3.INF:
		if p.distance_to(dernier) > rayon.value * 0.5:
			_toucher(p)
		return AFTER_GUI_INPUT_STOP
	return AFTER_GUI_INPUT_PASS


func _commencer(gomme: bool) -> void:
	en_trait = true
	gomme_trait = gomme
	crees = []
	retires = []
	avant = {}
	for nom in ["Fleurs", "Herbe"]:
		var mm := pinceau.multimesh(nom)
		if mm:
			avant[nom] = PinceauDecor.etat(mm)


func _toucher(p: Vector3) -> void:
	dernier = p
	if gomme_trait:
		retires.append_array(pinceau.effacer(p, rayon.value))
	else:
		crees.append_array(pinceau.peindre(choix.get_item_text(choix.selected), p, rayon.value, int(densite.value)))


## Fin du trait : tout ce qu'il a change devient une seule action, que Ctrl+Z annule.
func _finir() -> void:
	en_trait = false
	var r := _racine()
	var ur := get_undo_redo()
	ur.create_action("Effacer le décor" if gomme_trait else "Peindre le décor", UndoRedo.MERGE_DISABLE, r)
	for n in crees:
		var parent := n.get_parent()
		ur.add_do_method(parent, "add_child", n)
		ur.add_do_property(n, "owner", r)
		ur.add_do_reference(n)
		ur.add_undo_method(parent, "remove_child", n)
	for n in retires:
		var parent: Node = pinceau.parents.get(n, r.get_node("Arbres"))
		ur.add_do_method(parent, "remove_child", n)
		ur.add_undo_method(parent, "add_child", n)
		ur.add_undo_property(n, "owner", r)
		ur.add_undo_reference(n)
	for nom in avant:
		var mm := pinceau.multimesh(nom)
		var apres := PinceauDecor.etat(mm)
		if apres.xfs.size() == avant[nom].xfs.size():
			continue
		ur.add_do_method(PinceauDecor, "retablir", mm, apres)
		ur.add_undo_method(PinceauDecor, "retablir", mm, avant[nom])
		mm.emit_changed()
	ur.commit_action(false)  # deja fait pendant le trait
	crees = []
	retires = []
	pinceau.parents.clear()


func _montrer_curseur(p: Vector3) -> void:
	var r := _racine()
	if r == null or p == Vector3.INF:
		_cacher_curseur()
		return
	if curseur == null or not is_instance_valid(curseur) or curseur.get_parent() != r:
		_cacher_curseur()
		curseur = MeshInstance3D.new()  # sans proprietaire : jamais enregistre dans la scene
		curseur.name = "_CurseurPeintre"
		var t := TorusMesh.new()
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.8, 0.2)
		m.no_depth_test = true
		t.material = m
		curseur.mesh = t
		curseur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.add_child(curseur)
	var tm := curseur.mesh as TorusMesh
	tm.outer_radius = rayon.value
	tm.inner_radius = maxf(rayon.value - 0.12, 0.01)
	var rouge := gomme_trait if en_trait else (Input.is_key_pressed(KEY_SHIFT) or choix.get_item_text(choix.selected) == GOMME)
	(tm.material as StandardMaterial3D).albedo_color = Color(1.0, 0.3, 0.2) if rouge else Color(1.0, 0.8, 0.2)
	curseur.global_position = p + Vector3.UP * 0.1


func _cacher_curseur() -> void:
	if curseur and is_instance_valid(curseur):
		curseur.get_parent().remove_child(curseur)
		curseur.queue_free()
	curseur = null
