extends Control
## Photo-finish : a l'arrivee d'une course (noeuds du groupe « courses », jeu/course.gd : course a
## pied, luge), arret sur image facon photo de journal, sepia, avec un gros titre, pendant
## « duree » secondes. L'image est gardee au journal : une page par course, dont la photo et le
## texte sont remplaces a chaque nouveau record.

@export var interface: NodePath = ^".."
@export var duree := 3.5
@export var dossier := "user://journal"
@export var journal_titre := "Photo-finish : %s"
@export var texte_record := "Nouveau record : %s !"
@export var texte_temps := "Arrivée en %s"
@export var nom_gazette := "LA GAZETTE DE LA FORÊT"

var _t := 0.0


func _ready() -> void:
	visible = false
	for c in get_tree().get_nodes_in_group("courses"):
		_brancher(c)
	get_tree().node_added.connect(func(n): if n.is_in_group("courses"): _brancher(n))


func _brancher(c: Node) -> void:
	if c.has_signal("arrivee") and not c.arrivee.is_connected(_arrivee):
		c.arrivee.connect(_arrivee.bind(c))


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _arrivee(temps_fait: float, record_battu: bool, course: Node) -> void:
	var calque := get_node_or_null(interface) as CanvasLayer
	if calque:
		calque.visible = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if calque:
		calque.visible = true
	if img == null or img.is_empty():
		return
	var titre := tr(String(course.titre))
	var t: String = course.temps(temps_fait)
	var gros := tr(texte_record) % t if record_battu else tr(texte_temps) % t
	montrer(img, titre, gros)
	_garder(img, course, titre, gros, record_battu)


func montrer(img: Image, titre: String, gros: String) -> void:
	var tex := find_child("Photo") as TextureRect
	if tex:
		tex.texture = ImageTexture.create_from_image(img)
	(find_child("Gazette") as Label).text = tr(nom_gazette)
	(find_child("Titre") as Label).text = "%s — %s" % [titre, gros]
	visible = true
	modulate.a = 1.0
	_t = duree
	var flash := find_child("Flash") as ColorRect
	if flash:
		flash.color.a = 0.85
		create_tween().tween_property(flash, "color:a", 0.0, 0.5)


func _garder(img: Image, course: Node, titre: String, gros: String, record_battu: bool) -> void:
	var p := _partie()
	var id := "photo_finish_" + String(course.record)
	var page := -1
	for i in p.journal.size():
		if p.journal[i].get("id", "") == id:
			page = i
	if page >= 0 and not record_battu:
		return  # la page garde la photo du record
	DirAccess.make_dir_recursive_absolute(dossier)
	var chemin := "%s/%s.jpg" % [dossier, id]
	var petite := img.duplicate() as Image
	petite.resize(640, int(640.0 * img.get_height() / maxf(img.get_width(), 1.0)))
	petite.save_jpg(chemin, 0.85)
	if page < 0:
		var j := get_tree().get_first_node_in_group("journal")
		if j:
			j.ajouter(id, tr(journal_titre) % titre, gros)
		for i in p.journal.size():
			if p.journal[i].get("id", "") == id:
				page = i
	if page >= 0:
		p.journal[page]["texte"] = gros
		p.journal[page]["jour"] = maxi(int(p.jour), 0) + 1
		p.journal[page]["photo_finish"] = chemin  # la photo du journal est remplacee juste apres
		_remplacer.call_deferred(page, chemin)


func _remplacer(page: int, chemin: String) -> void:
	# le journal prend sa propre photo quelques images plus tard : on la remplace ensuite
	for k in 8:
		await get_tree().process_frame
	var p := _partie()
	if page < p.journal.size():
		p.journal[page]["image"] = chemin
		p.change.emit()


func _process(delta: float) -> void:
	if not visible:
		return
	_t -= delta
	if _t < 0.5:
		modulate.a = maxf(0.0, _t / 0.5)
	if _t <= 0.0:
		visible = false
