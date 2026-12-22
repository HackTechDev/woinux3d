extends Node
## Journal illustre : chaque succes ou decouverte (signal Partie.decouverte : especes, constellations,
## succes...) et chaque lieu visite pour la premiere fois ajoute une page, avec une photo prise
## aussitot de ce que voit la camera, sans l'interface (enfant Vue, un SubViewport qui partage le
## monde). Les pages sont dans Partie.journal, les photos dans « dossier ». Le livre : jeu/menu_journal.gd.

signal page_ajoutee(index: int)

@export var dossier := "user://journal"
@export var main: NodePath = ^".."
@export var lieux: NodePath = ^"../Lieux"
## Un lieu entre au journal quand Woinux passe a moins de cette distance de son centre.
@export var distance_lieu := 12.0
## Lieux : nom du noeud -> [titre, texte de la page].
@export var pages_lieux := {
	"Ruisseau": ["Le ruisseau", "Woinux a suivi le chant de l'eau jusqu'au ruisseau et à son petit pont de bois."],
	"Cabane": ["La cabane", "La cabane de Woinux, à l'ouest de la clairière : on y dort bien, la porte toujours ouverte."],
	"Rochers": ["Les rochers", "De grands rochers dressés à l'est, comme des géants endormis."],
	"Grotte": ["La grotte", "Une grotte fraîche et sombre derrière les rochers. Woinux n'y est pas resté longtemps !"],
	"Village": ["Le village", "Le village au bout du sentier du sud : son puits, ses maisons, son étal et ses habitants."],
	"Cascade": ["La cascade", "L'eau tombe des rochers moussus dans un bassin, dans un grondement et un nuage de brume."],
	"Tourbiere": ["La tourbière", "Un sol spongieux et sombre, des touffes de coton blanc et un caillebotis pour traverser."],
	"Tour": ["La tour de guet", "Une haute tour de bois au nord-est : d'en haut, on voit toute la forêt."]}
## Annonce d'une nouvelle page.
@export var annonce := "Nouvelle page dans le journal : %s"

var _t := 0.0


func _ready() -> void:
	add_to_group("journal")
	Partie.decouverte.connect(ajouter)


func a_la_page(id: String) -> bool:
	for p in Partie.journal:
		if p.get("id", "") == id:
			return true
	return false


## Ajoute une page (une seule par id), et prend sa photo.
func ajouter(id: String, titre: String, texte := "") -> void:
	if a_la_page(id):
		return
	Partie.journal.append({"id": id, "titre": titre, "texte": texte, "jour": maxi(Partie.jour, 0) + 1, "heure": Partie.heure, "image": ""})
	var i := Partie.journal.size() - 1
	Partie.change.emit()
	if annonce != "":
		Partie.annoncer(tr(annonce) % tr(titre))
	page_ajoutee.emit(i)
	_photo(i)


func _photo(i: int) -> void:
	var vue := get_node_or_null("Vue") as SubViewport
	var cam := get_viewport().get_camera_3d()
	if vue == null or cam == null:
		return
	var c := vue.get_node("Camera") as Camera3D
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for k in 3:  # quelques images de rendu, la camera suivant celle du jeu
		if not is_instance_valid(cam):
			break
		c.global_transform = cam.global_transform
		c.fov = cam.fov
		c.far = cam.far
		await RenderingServer.frame_post_draw
	var img := vue.get_texture().get_image()
	vue.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if img == null or img.is_empty() or i >= Partie.journal.size():
		return
	DirAccess.make_dir_recursive_absolute(dossier)
	var chemin := "%s/page_%03d.jpg" % [dossier, i]
	if img.save_jpg(chemin, 0.85) == OK:
		Partie.journal[i]["image"] = chemin
		Partie.change.emit()


func _process(delta: float) -> void:
	_t += delta
	if _t < 0.5:
		return
	_t = 0.0
	var m := get_node_or_null(main)
	if m == null or ("mode" in m and m.mode != 2) or m.commandes_bloquees:
		return  # seulement en jouant librement (pas pendant la cinematique)
	var l := get_node_or_null(lieux)
	if l == null:
		return
	var j: Node3D = m.joueur
	for c in l.get_children():
		if not c is Node3D or not pages_lieux.has(String(c.name)):
			continue
		var d := Vector2(j.global_position.x - c.global_position.x, j.global_position.z - c.global_position.z).length()
		if d < distance_lieu and not a_la_page("lieu_" + c.name):
			var p: Array = pages_lieux[String(c.name)]
			ajouter("lieu_" + c.name, p[0], p[1] if p.size() > 1 else "")
			return  # une page a la fois
