extends Control
## Page de l'association (bouton du menu de depart) : nom, slogan, presentation, site, contact et
## prochaines rencontres, lus dans « fichier » (res://association.cfg, un simple fichier texte) ;
## un fichier « fichier_local » (user://association.cfg) le remplace s'il existe. Une rencontre
## dont le « jour » (AAAA-MM-JJ) est passe n'est plus montree.

@export var fichier := "res://association.cfg"
@export var fichier_local := "user://association.cfg"
@export var main: NodePath = ^"../.."
@export var texte_rencontres := "Prochaines rencontres"
@export var texte_aucune := "Pas de rencontre annoncée pour le moment."
@export var texte_contact := "Contact : %s"

var _bloquees_avant := false


func _ready() -> void:
	visible = false
	var f := find_child("Fermer") as Button
	if f:
		f.pressed.connect(fermer)


## Lit la page : {nom, slogan, texte, site, contact, rencontres: [{quand, lieu, titre}]}.
func lire() -> Dictionary:
	var c := ConfigFile.new()
	if not (FileAccess.file_exists(fichier_local) and c.load(fichier_local) == OK):
		c.load(fichier)
	var d := {}
	for k in ["nom", "slogan", "texte", "site", "contact", "logo"]:
		d[k] = str(c.get_value("association", k, ""))
	var aujourdhui := Time.get_date_string_from_system()
	var r: Array = []
	for s in c.get_sections():
		if not s.begins_with("rencontre"):
			continue
		var jour := str(c.get_value(s, "jour", ""))
		if jour != "" and jour < aujourdhui:
			continue  # deja passee
		r.append({"quand": str(c.get_value(s, "quand", jour)), "lieu": str(c.get_value(s, "lieu", "")), "titre": str(c.get_value(s, "titre", "")), "jour": jour})
	d["rencontres"] = r
	return d


func ouvrir() -> void:
	var d := lire()
	(find_child("Nom") as Label).text = d["nom"]
	if d["logo"] != "":  # logo de l'association a la place du portrait de Woinux
		var img := Image.load_from_file(d["logo"])
		if img:
			(find_child("Icone") as TextureRect).texture = ImageTexture.create_from_image(img)
	(find_child("Slogan") as Label).text = d["slogan"]
	(find_child("Texte") as Label).text = d["texte"]
	var lien := find_child("Site") as LinkButton
	lien.text = d["site"]
	lien.uri = d["site"]
	lien.visible = d["site"] != ""
	var ct := find_child("Contact") as Label
	ct.text = tr(texte_contact) % d["contact"]
	ct.visible = d["contact"] != ""
	(find_child("TitreRencontres") as Label).text = tr(texte_rencontres)
	var l := find_child("Rencontres") as VBoxContainer
	for n in l.get_children():
		l.remove_child(n)
		n.queue_free()
	if d["rencontres"].is_empty():
		var v := Label.new()
		v.text = tr(texte_aucune)
		l.add_child(v)
	for x in d["rencontres"]:
		var e := Label.new()
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		e.text = "• " + x["quand"] + " — " + x["titre"] + ((" (" + x["lieu"] + ")") if x["lieu"] != "" else "")
		l.add_child(e)
	visible = true
	var m := get_node_or_null(main)
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	(find_child("Fermer") as Button).grab_focus()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")):
		fermer()
		get_viewport().set_input_as_handled()
