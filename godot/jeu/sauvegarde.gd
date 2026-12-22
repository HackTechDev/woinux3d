extends Node
## Sauvegarde de la partie dans « fichier » : position de Woinux, panier et objets ramasses,
## pieces et tenues gagnees, tenue et chapeau portes, heure, temps qu'il fait, lucioles, allure,
## carnet de nature, objets du troc, succes, jardin, jour (saison), couleurs du pelage, carte.
## Elle est rechargee au lancement ; elle s'enregistre peu apres chaque changement, toutes les
## « intervalle » secondes et en quittant. « nouvelle_partie » efface tout et recommence.

@export var fichier := "user://partie.cfg"
@export var intervalle := 30.0
## Delai apres un changement (objet ramasse, tenue...) avant d'enregistrer.
@export var delai_changement := 1.0
@export var joueur: NodePath = ^"../Joueur"
@export var meteo: NodePath = ^"../Meteo"
@export var main: NodePath = ^".."

var chargee := false  # une partie enregistree a ete reprise
var _attente := -1.0
var _chrono := 0.0
var _monde := {}  # ce qui se restaure une fois la scene prete


func _enter_tree() -> void:
	# avant les _ready : la Journee garde l'heure sauvee, la garde-robe habille Woinux
	var c := ConfigFile.new()
	if c.load(fichier) != OK:
		return
	var p := _partie()
	p.panier = c.get_value("partie", "panier", p.panier)
	p.ramasses = c.get_value("partie", "ramasses", p.ramasses)
	p.pieces = c.get_value("partie", "pieces", p.pieces)
	p.tenues_gagnees = c.get_value("partie", "tenues_gagnees", p.tenues_gagnees)
	p.tenue = c.get_value("partie", "tenue", p.tenue)
	p.chapeau = c.get_value("partie", "chapeau", p.chapeau)
	p.lucioles = c.get_value("partie", "lucioles", p.lucioles)
	p.carnet = c.get_value("partie", "carnet", p.carnet)
	p.objets = c.get_value("partie", "objets", p.objets)
	p.succes = c.get_value("partie", "succes", p.succes)
	p.plantations = c.get_value("partie", "plantations", p.plantations)
	p.jour = c.get_value("partie", "jour", p.jour)
	p.couleurs = c.get_value("partie", "couleurs", p.couleurs)
	p.carte = c.get_value("partie", "carte", p.carte)
	p.heure = c.get_value("monde", "heure", p.heure)
	for k in ["position", "lacet", "temps", "vitesse"]:
		if c.has_section_key("monde", k):
			_monde[k] = c.get_value("monde", k)
	chargee = true


func _ready() -> void:
	_partie().change.connect(func(): _attente = delai_changement)
	if chargee:
		_restaurer.call_deferred()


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
	p.change.emit()
	_attente = -1.0


func enregistrer() -> void:
	var p := _partie()
	var c := ConfigFile.new()
	c.set_value("partie", "panier", p.panier)
	c.set_value("partie", "ramasses", p.ramasses)
	c.set_value("partie", "pieces", p.pieces)
	c.set_value("partie", "tenues_gagnees", p.tenues_gagnees)
	c.set_value("partie", "tenue", p.tenue)
	c.set_value("partie", "chapeau", p.chapeau)
	c.set_value("partie", "lucioles", p.lucioles)
	c.set_value("partie", "carnet", p.carnet)
	c.set_value("partie", "objets", p.objets)
	c.set_value("partie", "succes", p.succes)
	c.set_value("partie", "plantations", p.plantations)
	c.set_value("partie", "jour", p.jour)
	c.set_value("partie", "couleurs", p.couleurs)
	c.set_value("partie", "carte", p.carte)
	c.set_value("monde", "heure", p.heure)
	var j := get_node_or_null(joueur) as Node3D
	if j:
		c.set_value("monde", "position", j.position)
		c.set_value("monde", "lacet", j.rotation.y)
	var m := get_node_or_null(meteo)
	if m and "temps" in m:
		c.set_value("monde", "temps", m.temps)
	var s := get_node_or_null(main)
	if s and "vitesse" in s:
		c.set_value("monde", "vitesse", s.vitesse)
	c.save(fichier)
	_chrono = 0.0
	_attente = -1.0


func existe() -> bool:
	return FileAccess.file_exists(fichier)


## Efface la sauvegarde et recommence la partie du debut (les records sont gardes).
func nouvelle_partie() -> void:
	set_process(false)
	if existe():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	_partie().reinitialiser()
	get_tree().reload_current_scene()


func _process(delta: float) -> void:
	var m := get_node_or_null(main)
	if m and "mode" in m and m.mode != 2:  # rien a garder tant qu'on ne joue pas librement
		return
	_chrono += delta
	if _attente >= 0.0:
		_attente -= delta
		if _attente < 0.0:
			enregistrer()
	if intervalle > 0.0 and _chrono >= intervalle:
		enregistrer()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		enregistrer()
