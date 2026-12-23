extends Control
## Album de fin de saison : quand la saison change, un diaporama des photos du journal prises
## pendant la saison qui s'acheve (pages de Partie.journal et leurs images, jeu/journal.gd).
## Chaque photo reste « duree » secondes, en fondu ; Espace ou Entree passe a la suivante, Echap
## ferme. Sans photo cette saison-la, rien ne s'ouvre.

@export var saisons: NodePath = ^"../../Saisons"
@export var main: NodePath = ^"../.."
@export var duree := 3.5
@export var fondu := 0.6
@export var titres: PackedStringArray = ["Souvenirs du printemps", "Souvenirs de l'été", "Souvenirs de l'automne", "Souvenirs de l'hiver"]
@export var texte_jour := "Jour %d"
@export var texte_fin := "Fin de l'album"

var _photos: Array[Dictionary] = []
var _i := -1
var _t := 0.0
var _bloquees_avant := false


func _ready() -> void:
	visible = false
	var s := get_node_or_null(saisons)
	if s and s.has_signal("changee"):
		s.changee.connect(func(ancienne, _nouvelle): ouvrir(ancienne))


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


## Pages avec photo prises pendant la saison qui vient de finir (le bloc de jours juste avant).
func photos_saison() -> Array[Dictionary]:
	var p := _partie()
	var s := get_node_or_null(saisons)
	var jps: int = maxi(s.jours_par_saison, 1) if s else 2
	var bloc := int(p.jour) / jps - 1
	var l: Array[Dictionary] = []
	for page in p.journal:
		var j := int(page.get("jour", 0)) - 1  # les pages comptent les jours a partir de 1
		if j / jps == bloc and String(page.get("image", "")) != "" and FileAccess.file_exists(page["image"]):
			l.append(page)
	return l


func ouvrir(saison: int) -> void:
	_photos = photos_saison()
	if _photos.is_empty():
		return
	(find_child("Titre") as Label).text = tr(titres[saison % titres.size()])
	visible = true
	var m := get_node_or_null(main)
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	_i = -1
	suivante()


func suivante() -> void:
	_i += 1
	_t = 0.0
	if _i >= _photos.size():
		fermer()
		return
	var page := _photos[_i]
	var img := Image.load_from_file(page["image"])
	var tex := find_child("Photo") as TextureRect
	if tex and img:
		tex.texture = ImageTexture.create_from_image(img)
		tex.modulate.a = 0.0
		create_tween().tween_property(tex, "modulate:a", 1.0, fondu)
	(find_child("Legende") as Label).text = tr(String(page.get("titre", "")))
	(find_child("Jour") as Label).text = (tr(texte_jour) % int(page.get("jour", 1))) + "   " + str(_i + 1) + " / " + str(_photos.size())


func fermer() -> void:
	visible = false
	_i = -1
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _t >= duree:
		suivante()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		fermer()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("sauter"):
		suivante()
	else:
		return
	get_viewport().set_input_as_handled()
