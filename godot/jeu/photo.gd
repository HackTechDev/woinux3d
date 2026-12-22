extends Node
## Photo (action « photo ») : cache l'interface, enregistre l'image du jeu dans « dossier »,
## puis la reaffiche avec un petit flash et annonce ou la trouver.

@export var dossier := "user://photos"
## Calques d'interface caches pendant la photo.
@export var interface: Array[NodePath] = [^"../Interface"]
## Duree du flash blanc apres la photo (0 pour aucun).
@export var flash := 0.35

signal prise(chemin: String)

var _en_cours := false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("photo") and not event.is_echo():
		prendre()
		get_viewport().set_input_as_handled()


## Prend la photo ; renvoie le chemin du fichier (vide si une photo est deja en cours).
func prendre() -> String:
	if _en_cours:
		return ""
	_en_cours = true
	var caches: Array[CanvasItem] = []
	var calques: Array[CanvasLayer] = []
	for p in interface:
		var n := get_node_or_null(p)
		if n is CanvasLayer and n.visible:
			calques.append(n)
			n.visible = false
		elif n is CanvasItem and n.visible:
			caches.append(n)
			n.visible = false
	# deux images : la premiere est encore dessinee avec l'interface
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(dossier)
	var nom := "woinux_%s.png" % Time.get_datetime_string_from_system().replace("T", "_").replace(":", "-")
	var chemin := dossier.path_join(nom)
	var i := 1
	while FileAccess.file_exists(chemin):  # deux photos dans la meme seconde
		i += 1
		chemin = dossier.path_join(nom.get_basename() + "_%d.png" % i)
	img.save_png(chemin)
	for n in calques:
		n.visible = true
	for n in caches:
		n.visible = true
	_flash()
	var vrai := ProjectSettings.globalize_path(chemin)
	if Engine.has_singleton("Partie") or get_tree().root.has_node("Partie"):
		get_tree().root.get_node("Partie").annoncer(tr("Photo enregistrée : %s") % vrai)
	prise.emit(vrai)
	_en_cours = false
	return vrai


func _flash() -> void:
	if flash <= 0.0:
		return
	var calque := CanvasLayer.new()
	calque.layer = 100
	var blanc := ColorRect.new()
	blanc.color = Color(1, 1, 1, 0.7)
	blanc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blanc.set_anchors_preset(Control.PRESET_FULL_RECT)
	calque.add_child(blanc)
	add_child(calque)
	var t := create_tween()
	t.tween_property(blanc, "color:a", 0.0, flash)
	t.tween_callback(calque.queue_free)
