extends Control
## Livre du journal illustre (action « journal », H) : a gauche la photo de la page, a droite son
## titre, sa date et son texte. Fleches (ou Q et D) pour tourner les pages, Echap pour fermer.

@export var main: NodePath = ^"../.."
@export var vide := "Le journal est encore vide : pars à l'aventure, chaque découverte y ajoutera une page !"

var page := 0
var _cache := {}  # chemin -> ImageTexture


func _ready() -> void:
	visible = false
	var g := find_child("Precedente") as Button
	var d := find_child("Suivante") as Button
	if g:
		g.pressed.connect(func(): tourner(-1))
	if d:
		d.pressed.connect(func(): tourner(1))
	var f := find_child("Fermer") as Button
	if f:
		f.pressed.connect(fermer)
	var b := find_child("BoutonFrise") as Button
	if b:
		b.toggled.connect(montrer_frise)


## Remplace les pages par la frise chronologique des cartes d'histoire (bouton « Frise »).
func montrer_frise(oui: bool) -> void:
	var fr := find_child("Frise") as Control
	var pages := find_child("Pages") as Control
	if fr == null or pages == null:
		return
	fr.visible = oui
	pages.visible = not oui
	for n in [&"Precedente", &"Suivante", &"Numero"]:
		var c := find_child(n) as Control
		if c:
			c.visible = not oui
	var b := find_child("BoutonFrise") as Button
	if b and b.button_pressed != oui:
		b.set_pressed_no_signal(oui)
	if oui:
		fr.queue_redraw()


func ouvrir() -> void:
	visible = true
	montrer_frise(false)
	page = maxi(0, Partie.journal.size() - 1)  # la derniere page
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = true
	_montrer()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = false


func tourner(sens: int) -> void:
	page = clampi(page + sens, 0, maxi(0, Partie.journal.size() - 1))
	_montrer()


func _montrer() -> void:
	var photo := find_child("Photo") as TextureRect
	var titre := find_child("TitrePage") as Label
	var date := find_child("Date") as Label
	var texte := find_child("Texte") as Label
	var numero := find_child("Numero") as Label
	if Partie.journal.is_empty():
		titre.text = tr("Journal de Woinux")
		date.text = ""
		texte.text = tr(vide)
		photo.texture = null
		numero.text = ""
		return
	var p: Dictionary = Partie.journal[page]
	titre.text = tr(p.get("titre", ""))
	var h: float = p.get("heure", 0.0)
	date.text = tr("Jour %d, %d h %02d") % [p.get("jour", 1), int(h), int(fmod(h, 1.0) * 60.0)]
	texte.text = tr(p.get("texte", ""))
	numero.text = tr("Page %d / %d") % [page + 1, Partie.journal.size()]
	photo.texture = _image(p.get("image", ""))


func _image(chemin: String) -> Texture2D:
	if chemin == "" or not FileAccess.file_exists(chemin):
		return null
	if not _cache.has(chemin):
		var img := Image.load_from_file(chemin)
		_cache[chemin] = ImageTexture.create_from_image(img) if img else null
	return _cache[chemin]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if not visible:
		if event.is_action_pressed("journal"):
			var m := get_node_or_null(main)
			if m and (m.commandes_bloquees or not m.disponible()):
				return
			ouvrir()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_left") or event.is_action_pressed("tourner_gauche"):
		tourner(-1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("tourner_droite"):
		tourner(1)
	elif event.is_action_pressed("journal") or event.is_action_pressed("ui_cancel"):
		fermer()
	else:
		return
	get_viewport().set_input_as_handled()
