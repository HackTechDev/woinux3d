extends Control
## Parties (bouton Parties du menu) : les trois emplacements de sauvegarde (jeu/sauvegarde.gd),
## chacun avec sa miniature, sa date, son jour et sa saison. Jouer reprend une partie (ou en
## commence une dans un emplacement vide) ; Effacer demande une confirmation. Chaque enfant de
## « Emplacements » est un emplacement, dans l'ordre des fichiers de la sauvegarde.

@export var sauvegarde: NodePath = ^"../../Sauvegarde"
@export var main: NodePath = ^"../.."
@export var noms_saisons: PackedStringArray = ["printemps", "été", "automne", "hiver"]
@export var texte_nom := "Partie %d"
@export var texte_en_cours := "Partie %d (en cours)"
@export var texte_vide := "Emplacement vide"
@export var texte_jour := "Jour %d, %s"
@export var texte_jouer := "Jouer"
@export var texte_reprendre := "Reprendre"
@export var texte_nouvelle := "Commencer"
@export var texte_effacer := "Effacer"
@export var texte_confirmer := "Vraiment ?"

var _bloquees_avant := false
var _a_effacer := -1


func _ready() -> void:
	visible = false
	var e := find_child("Emplacements")
	if e:
		for i in e.get_child_count():
			var b := e.get_child(i)
			(b.find_child("Jouer") as Button).pressed.connect(jouer.bind(i))
			(b.find_child("Effacer") as Button).pressed.connect(effacer.bind(i))
	var f := find_child("Fermer") as Button
	if f:
		f.pressed.connect(fermer)


func ouvrir() -> void:
	var m := get_node_or_null(main)
	visible = true
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	_a_effacer = -1
	remplir()
	var e := find_child("Emplacements")
	var s := get_node_or_null(sauvegarde)
	if e and s and s.emplacement < e.get_child_count():
		(e.get_child(s.emplacement).find_child("Jouer") as Button).grab_focus()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func remplir() -> void:
	var s := get_node_or_null(sauvegarde)
	var e := find_child("Emplacements")
	if s == null or e == null:
		return
	for i in e.get_child_count():
		var b := e.get_child(i)
		var info: Dictionary = s.infos(i)
		var courant: bool = i == s.emplacement
		(b.find_child("Nom") as Label).text = tr(texte_en_cours if courant else texte_nom) % (i + 1)
		var img := b.find_child("Miniature") as TextureRect
		img.texture = info["image"]
		var date := b.find_child("Date") as Label
		var detail := b.find_child("Detail") as Label
		if info["existe"]:
			date.text = _date(info["date"])
			var sa: int = info["saison"]
			var nom_saison := tr(noms_saisons[sa]) if sa >= 0 and sa < noms_saisons.size() else ""
			detail.text = tr(texte_jour) % [int(info["jour"]) + 1, nom_saison]
		else:
			date.text = tr(texte_vide)
			detail.text = ""
		(b.find_child("Jouer") as Button).text = tr(texte_reprendre if courant else (texte_jouer if info["existe"] else texte_nouvelle))
		var ef := b.find_child("Effacer") as Button
		ef.text = tr(texte_confirmer if _a_effacer == i else texte_effacer)
		ef.disabled = not info["existe"]


## « 2026-12-23 14:05:00 » devient « 23/12/2026 14:05 ».
func _date(d: String) -> String:
	var t := d.replace("T", " ").split(" ")
	if t.size() < 2:
		return d
	var j := t[0].split("-")
	if j.size() < 3:
		return d
	return "%s/%s/%s %s" % [j[2], j[1], j[0], t[1].substr(0, 5)]


func jouer(i: int) -> void:
	var s := get_node_or_null(sauvegarde)
	if s == null:
		return
	if i == s.emplacement:
		fermer()  # la partie en cours : on revient simplement au menu
		return
	s.choisir(i)


func effacer(i: int) -> void:
	var s := get_node_or_null(sauvegarde)
	if s == null:
		return
	if _a_effacer != i:
		_a_effacer = i
		remplir()
		return
	_a_effacer = -1
	if i == s.emplacement:
		s.nouvelle_partie()  # l'emplacement en cours repart de zero
		return
	s.effacer(i)
	remplir()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		fermer()
		get_viewport().set_input_as_handled()
