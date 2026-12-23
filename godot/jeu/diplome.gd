extends Control
## Diplome de fin « Explorateur du libre » : quand toutes les series de cartes sont completes
## (noeud Cartes, jeu/collection.gd), ce panneau s'ouvre ; le joueur tape son nom, et le diplome
## (interface/page_diplome.tscn, rendu en grand dans le SubViewport « Rendu ») est enregistre en
## image dans « dossier », prete a imprimer et a distribuer sur les stands. Dans la version web,
## l'image est telechargee. Le bouton Diplome de l'album le rouvre ensuite. Le parcours de
## decouverte (jeu/parcours.gd) ouvre une version plus petite (ouvrir_decouverte), toujours permise.

@export var collection: NodePath = ^"../../Cartes"
@export var main: NodePath = ^"../.."
@export var association: NodePath = ^"../Association"
@export var dossier := "user://diplomes"
@export var texte_enregistre := "Diplôme enregistré : %s"
@export var titre_decouverte := "Petit explorateur du libre"
@export var texte_decouverte := "pour avoir découvert le logiciel libre avec Woinux : une carte trouvée, un panneau lu et une question relevée."
@export var titre_fenetre_decouverte := "Ton diplôme de découverte"
@export var annonce := "Toutes les séries sont complètes : voici ton diplôme d'explorateur du libre !"

var chemin := ""
var decouverte := false
var _titre_fenetre := ""
var _bloquees_avant := false


func _ready() -> void:
	visible = false
	var c := get_node_or_null(collection)
	if c and c.has_signal("carte_obtenue"):
		c.carte_obtenue.connect(func(_carte): _verifier())
	(find_child("Creer") as Button).pressed.connect(creer)
	(find_child("Imprimer") as Button).pressed.connect(imprimer)
	(find_child("Fermer") as Button).pressed.connect(fermer)
	(find_child("SaisieNom") as LineEdit).text_changed.connect(func(_t): _apercu())


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func merite() -> bool:
	var c := get_node_or_null(collection)
	return c != null and c.toutes_completes()


func _verifier() -> void:
	if merite() and _partie().diplome == "":
		_partie().annoncer(tr(annonce))
		ouvrir.call_deferred()


func _nom_association() -> String:
	var a := get_node_or_null(association)
	return a.lire().get("nom", "") if a and a.has_method("lire") else ""


func ouvrir() -> void:
	if not merite():
		return
	decouverte = false
	_afficher()


## Petit diplome du parcours de decouverte, sans condition de cartes.
func ouvrir_decouverte() -> void:
	decouverte = true
	_afficher()


func _afficher() -> void:
	var tf := $Fenetre/Contenu/Titre as Label  # find_child trouverait celui de la page
	if _titre_fenetre == "":
		_titre_fenetre = tf.text
	tf.text = tr(titre_fenetre_decouverte if decouverte else _titre_fenetre)
	visible = true
	var m := get_node_or_null(main)
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	var n := find_child("SaisieNom") as LineEdit
	n.text = "" if decouverte else _partie().diplome
	(find_child("Imprimer") as Button).disabled = true
	(find_child("Message") as Label).text = ""
	(find_child("Rendu") as SubViewport).render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_apercu()
	n.grab_focus()


func fermer() -> void:
	visible = false
	(find_child("Rendu") as SubViewport).render_target_update_mode = SubViewport.UPDATE_DISABLED
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func _apercu() -> void:
	var page := find_child("Page")
	var c := get_node_or_null(collection)
	if page and c:
		var nom := (find_child("SaisieNom") as LineEdit).text.strip_edges()
		if decouverte:
			page.remplir(nom, c.cartes.size(), _nom_association(), titre_decouverte, texte_decouverte)
		else:
			page.remplir(nom, c.cartes.size(), _nom_association())


## Enregistre le diplome en image (et le telecharge dans la version web).
func creer() -> void:
	var nom := (find_child("SaisieNom") as LineEdit).text.strip_edges()
	if nom == "":
		(find_child("SaisieNom") as LineEdit).grab_focus()
		return
	if not decouverte:
		_partie().diplome = nom
		_partie().change.emit()
	_apercu()
	var rendu := find_child("Rendu") as SubViewport
	rendu.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for k in 3:
		await RenderingServer.frame_post_draw
	var img := rendu.get_texture().get_image()
	if img == null or img.is_empty():
		return
	var fichier := ("decouverte_%s.png" if decouverte else "diplome_%s.png") % nom.validate_filename().replace(" ", "_")
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(img.save_png_to_buffer(), fichier, "image/png")
		chemin = fichier
	else:
		DirAccess.make_dir_recursive_absolute(dossier)
		chemin = ProjectSettings.globalize_path(dossier.path_join(fichier))
		img.save_png(chemin)
		(find_child("Imprimer") as Button).disabled = false
	(find_child("Message") as Label).text = tr(texte_enregistre) % chemin


## Ouvre l'image avec le visionneur de l'ordinateur, d'ou on l'imprime.
func imprimer() -> void:
	if chemin != "" and not OS.has_feature("web"):
		OS.shell_open(chemin)


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")):
		fermer()
		get_viewport().set_input_as_handled()
