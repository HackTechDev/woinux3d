extends Node
## Sauvegarde de la partie dans « fichier » : position de Woinux, panier et objets ramasses,
## pieces et tenues gagnees, tenue et chapeau portes, heure, temps qu'il fait, lucioles, allure,
## carnet de nature, objets du troc, succes, jardin, jour (saison), couleurs du pelage, carte.
## Elle est rechargee au lancement ; elle s'enregistre peu apres chaque changement, toutes les
## « intervalle » secondes et en quittant. « nouvelle_partie » efface tout et recommence.
## Trois emplacements de partie (« fichiers ») : celui en cours est garde dans « fichier_choix ».
## Chaque partie enregistre aussi sa date, son jour et sa saison, et une miniature (image .png a
## cote du fichier) prise sans l'interface par le SubViewport enfant « Vue ».
## La sauvegarde precedente reste a cote, en .bak : si le fichier est abime, elle prend le relais, et
## le fichier abime est mis de cote en .illisible au lieu d'etre ecrase.

## Fichiers des emplacements de partie (le premier reprend l'ancienne sauvegarde unique).
@export var fichiers: PackedStringArray = ["user://partie.cfg", "user://partie_2.cfg", "user://partie_3.cfg"]
## Fichier qui retient l'emplacement choisi.
@export var fichier_choix := "user://emplacement.cfg"
## Secondes entre deux miniatures (prises seulement en jouant librement).
@export var intervalle_miniature := 45.0
@export var saisons: NodePath = ^"../Saisons"
@export var intervalle := 30.0
## Annonces quand la sauvegarde est abimee : reprise de la copie, ou partie perdue.
@export var texte_copie := "Sauvegarde abîmée : la partie reprend de la copie précédente."
@export var texte_perdue := "Sauvegarde illisible : elle est mise de côté, une nouvelle partie commence."
@export var texte_echec := "La partie n'a pas pu être enregistrée."
## Delai apres un changement (objet ramasse, tenue...) avant d'enregistrer.
@export var delai_changement := 1.0
@export var joueur: NodePath = ^"../Joueur"
@export var meteo: NodePath = ^"../Meteo"
@export var main: NodePath = ^".."
## Mode salon (jeu/salon.gd, place avant ce noeud) : sa partie a son propre fichier.
@export var salon: NodePath = ^"../Salon"
## Proprietes de Partie (jeu/partie.gd) gardees dans la sauvegarde : en ajouter une ici suffit
## pour qu'elle soit enregistree et reprise.
@export var cles: PackedStringArray = ["panier", "ramasses", "pieces", "tenues_gagnees", "tenue", "chapeau",
	"lucioles", "carnet", "objets", "succes", "plantations", "jour", "couleurs", "carte", "poissons", "constructions", "endurance", "tresor", "habitants", "evenements", "animaux", "constellations", "journal", "cartes", "reserves", "compteurs", "defis", "humeur", "sac_ranges", "commandes", "amitie", "lettres", "diplome"]

var chargee := false  # une partie enregistree a ete reprise
var emplacement := 0
var fichier := "user://partie.cfg"  # celui de l'emplacement en cours
var _attente := -1.0
var _chrono := 0.0
var _monde := {}  # ce qui se restaure une fois la scene prete
var _message := ""  # a annoncer des que Woinux est libre (le menu cache les annonces)
var _echec := false  # le dernier enregistrement a rate
var _miniature: Image
var _chrono_miniature := 0.0
var _photo_en_cours := false


func _enter_tree() -> void:
	# avant les _ready : la Journee garde l'heure sauvee, la garde-robe habille Woinux
	var ch := ConfigFile.new()
	emplacement = 0
	if ch.load(fichier_choix) == OK:
		emplacement = clampi(int(ch.get_value("partie", "emplacement", 0)), 0, maxi(fichiers.size() - 1, 0))
	var sa := get_node_or_null(salon)
	if sa and sa.has_method("est_actif") and sa.est_actif():
		fichiers = PackedStringArray([sa.fichier])  # les parties enregistrees ne sont pas touchees
		emplacement = 0
	if fichiers.size() > 0:
		fichier = fichiers[emplacement]
	var c := _lire(fichier)
	if c == null and FileAccess.file_exists(fichier):
		push_warning("Sauvegarde illisible, gardée dans %s.illisible" % fichier)
		DirAccess.rename_absolute(fichier, fichier + ".illisible")
		_message = texte_perdue
	if c == null:
		c = _lire(fichier + ".bak")
		if c == null:
			return
		_message = texte_copie
	var p := _partie()
	for k in cles:
		if k in p:
			p.set(k, c.get_value("partie", k, p.get(k)))
	p.heure = c.get_value("monde", "heure", p.heure)
	for k in ["position", "lacet", "temps", "vitesse", "orage"]:
		if c.has_section_key("monde", k):
			_monde[k] = c.get_value("monde", k)
	chargee = true


func _ready() -> void:
	_partie().change.connect(func(): _attente = delai_changement)
	if chargee:
		_restaurer.call_deferred()


## La sauvegarde de ce chemin, ou null si elle n'existe pas ou n'est pas lisible.
func _lire(chemin: String) -> ConfigFile:
	var c := ConfigFile.new()
	return c if FileAccess.file_exists(chemin) and c.load(chemin) == OK and c.has_section("partie") else null


## Ecrit d'abord a cote, puis remplace : une coupure ne laisse jamais un fichier a moitie ecrit.
## L'ancienne sauvegarde devient la copie .bak.
func _ecrire(c: ConfigFile) -> bool:
	var neuf := fichier + ".tmp"
	if c.save(neuf) != OK or _lire(neuf) == null:
		return false
	if FileAccess.file_exists(fichier) and DirAccess.rename_absolute(fichier, fichier + ".bak") != OK:
		return false
	return DirAccess.rename_absolute(neuf, fichier) == OK


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _restaurer() -> void:
	var p := _partie()
	for chemin in p.ramasses:  # ce qui a ete ramasse ne revient pas
		var n := get_node_or_null(NodePath(chemin))
		if n:
			n.queue_free()
	var j := get_node_or_null(joueur) as Node3D
	if j and _monde.has("position"):
		j.position = _monde["position"]
		j.rotation.y = _monde.get("lacet", 0.0)
	var s := get_node_or_null(main)
	if s and _monde.has("vitesse") and s.has_method("regler_vitesse"):
		s.regler_vitesse(_monde["vitesse"])
	var m := get_node_or_null(meteo)
	if m and _monde.has("temps") and m.has_method("_changer"):
		m._changer(_monde["temps"], false)
		if _monde.get("orage", false) and "orage" in m:
			m.orage = true
	p.change.emit()
	_attente = -1.0


func enregistrer() -> void:
	var p := _partie()
	var c := ConfigFile.new()
	for k in cles:
		if k in p:
			c.set_value("partie", k, p.get(k))
	c.set_value("monde", "heure", p.heure)
	var j := get_node_or_null(joueur) as Node3D
	if j:
		c.set_value("monde", "position", j.position)
		c.set_value("monde", "lacet", j.rotation.y)
	var mv := get_tree().get_first_node_in_group("menu_vivant")
	if mv and mv.actif:  # derriere le menu, Woinux se promene a l'heure reelle : on garde la vraie partie
		c.set_value("monde", "heure", mv.vrai["heure"])
		c.set_value("monde", "position", mv.vrai["position"])
		c.set_value("monde", "lacet", mv.vrai["lacet"])
	var m := get_node_or_null(meteo)
	if m and "temps" in m:
		c.set_value("monde", "temps", m.temps)
		c.set_value("monde", "orage", m.get("orage") == true)
	var s := get_node_or_null(main)
	if s and "vitesse" in s:
		c.set_value("monde", "vitesse", s.vitesse)
	c.set_value("info", "date", Time.get_datetime_string_from_system(false, true))
	c.set_value("info", "jour", p.jour)
	var sa := get_node_or_null(saisons)
	if sa and sa.has_method("saison"):
		c.set_value("info", "saison", sa.saison())
	var ok := _ecrire(c)
	if not ok and not _echec:  # une seule annonce, pas une a chaque essai
		push_warning("Enregistrement impossible : %s" % fichier)
		_message = texte_echec
	_echec = not ok
	if _miniature:
		_miniature.save_png(miniature(emplacement))
	_chrono = 0.0
	_attente = -1.0


func existe() -> bool:
	return FileAccess.file_exists(fichier) or FileAccess.file_exists(fichier + ".bak")


func miniature(i: int) -> String:
	return fichiers[i].get_basename() + ".png"


## Ce qu'on sait de l'emplacement i : existe, date (texte), jour, saison (-1 : inconnue) et
## image (Texture2D ou null).
func infos(i: int) -> Dictionary:
	var r := {"existe": false, "date": "", "jour": 0, "saison": -1, "image": null}
	if i < 0 or i >= fichiers.size():
		return r
	var c := _lire(fichiers[i])
	if c == null:
		c = _lire(fichiers[i] + ".bak")
	if c == null:
		return r
	r["existe"] = true
	r["date"] = str(c.get_value("info", "date", ""))
	r["jour"] = int(c.get_value("info", "jour", c.get_value("partie", "jour", 0)))
	r["saison"] = int(c.get_value("info", "saison", -1))
	if FileAccess.file_exists(miniature(i)):
		var img := Image.load_from_file(ProjectSettings.globalize_path(miniature(i)))
		if img:
			r["image"] = ImageTexture.create_from_image(img)
	return r


## Passe a l'emplacement i : la partie en cours est enregistree, puis celle de i reprend (ou une
## nouvelle partie commence si l'emplacement est vide).
func choisir(i: int) -> void:
	if i < 0 or i >= fichiers.size():
		return
	var m := get_node_or_null(main)
	if m and "mode" in m and m.mode == 2:
		enregistrer()
	_retenir(i)
	set_process(false)
	_partie().reinitialiser()
	get_tree().reload_current_scene()


func _retenir(i: int) -> void:
	emplacement = i
	fichier = fichiers[i]
	var ch := ConfigFile.new()
	ch.set_value("partie", "emplacement", i)
	ch.save(fichier_choix)


## Efface l'emplacement i (sa partie, sa copie et sa miniature).
func effacer(i: int) -> void:
	for f in [fichiers[i], fichiers[i] + ".bak", fichiers[i] + ".tmp", miniature(i)]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


## Efface la sauvegarde et recommence la partie du debut (les records sont gardes).
func nouvelle_partie() -> void:
	set_process(false)
	effacer(emplacement)
	_partie().reinitialiser()
	get_tree().reload_current_scene()


## Prend la miniature de la partie, par le SubViewport « Vue » qui suit la camera du jeu.
func prendre_miniature() -> void:
	var vue := get_node_or_null("Vue") as SubViewport
	var cam := get_viewport().get_camera_3d()
	if vue == null or cam == null or _photo_en_cours:
		return
	_photo_en_cours = true
	var c := vue.get_node("Camera") as Camera3D
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for k in 3:
		if not is_instance_valid(cam):
			break
		c.global_transform = cam.global_transform
		c.fov = cam.fov
		c.far = cam.far
		await RenderingServer.frame_post_draw
	var img := vue.get_texture().get_image()
	vue.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if img and not img.is_empty():
		_miniature = img
	_photo_en_cours = false


func _process(delta: float) -> void:
	var m := get_node_or_null(main)
	if m and "mode" in m and m.mode != 2:  # rien a garder tant qu'on ne joue pas librement
		return
	if _message != "" and m != null and not m.commandes_bloquees:
		_partie().annoncer(_message)
		_message = ""
	_chrono += delta
	_chrono_miniature += delta
	if (_miniature == null or _chrono_miniature >= intervalle_miniature) and m != null and not m.commandes_bloquees:
		_chrono_miniature = 0.0
		prendre_miniature()
	if _attente >= 0.0:
		_attente -= delta
		if _attente < 0.0:
			enregistrer()
	if intervalle > 0.0 and _chrono >= intervalle:
		enregistrer()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		enregistrer()
