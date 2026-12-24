extends Control
## Menu de depart : Jouer, Spectacle, Commandes, Quitter. Il s'ouvre au lancement, le jeu
## continuant derriere (Woinux enchaine ses mouvements), et revient avec la touche menu (Echap).
## Tant qu'il est ouvert, Woinux n'obeit plus et l'affichage du jeu est cache.

@export var main: NodePath = ^"../.."
## Ouvert au lancement du jeu.
@export var au_demarrage := true
## Noeuds de l'interface caches tant que le menu est ouvert.
@export var cacher: Array[NodePath] = [^"../Titre", ^"../Panier", ^"../Heure", ^"../Lucioles", ^"../Chrono", ^"../Invite", ^"../Aide", ^"../Annonce", ^"../Vitesse", ^"../CacheCache", ^"../Boussole", ^"../SousTitres", ^"../Bonus", ^"../Construction", ^"../Endurance", ^"../Enigme", ^"../Luge", ^"../Tir", ^"../Dialogue", ^"../Labyrinthe", ^"../Defis", ^"../Humeur"]
## Les autres menus, qui gardent la touche Echap pour eux quand ils sont ouverts.
@export var autres_menus: Array[NodePath] = [^"../CielEtoile", ^"../Journal", ^"../GardeRobe", ^"../Carnet", ^"../Troc", ^"../Carte", ^"../ModePhoto", ^"../Peche", ^"../Cuisine"]
## Album de cartes (jeu/menu_album.gd), ouvert par le bouton Album.
@export var album: NodePath = ^"../Album"
## Parcours de cinq minutes (jeu/parcours.gd), lance par le bouton Decouverte.
@export var parcours: NodePath = ^"../../Parcours"
## Page de l'association (jeu/menu_association.gd), ouverte par le bouton L'association.
@export var association: NodePath = ^"../Association"
## Emplacements de sauvegarde (jeu/menu_parties.gd), ouverts par le bouton Parties.
@export var parties: NodePath = ^"../Parties"
## Noeud des succes (jeu/succes.gd), montres par le bouton Succes.
@export var succes: NodePath = ^"../../Succes"
## Noeud du mode deux joueurs (bouton Deux joueurs / Un joueur).
@export var deux_joueurs: NodePath = ^"../../DeuxJoueurs"
## Cinematique d'ouverture (jeu/ouverture.gd), jouee au debut d'une nouvelle partie.
@export var ouverture: NodePath = ^"../../Ouverture"
## Noeud de la sauvegarde (jeu/sauvegarde.gd) : enregistree en quittant ; Nouvelle partie l'efface.
@export var sauvegarde: NodePath = ^"../../Sauvegarde"
## Bouton Nouvelle partie, puis ce qu'il demande avant d'effacer la partie en cours.
@export var texte_nouvelle := "Nouvelle partie"
@export var texte_confirmer := "Effacer la partie ?"
## Noeud des reglages (jeu/reglages.gd), modifie par le panneau Reglages.
@export var reglages: NodePath = ^"../../Reglages"
## Jeux en cours (propriete « actif ») pendant lesquels Echap ne fait rien.
@export var jeux: Array[NodePath] = [^"../Rythme"]
## Commandes affichees : action des Controles, puis ce qu'elle fait.
@export var commandes: Array[PackedStringArray] = [
	["avancer", "avancer"], ["reculer", "reculer"], ["tourner_gauche", "tourner à gauche"],
	["tourner_droite", "tourner à droite"], ["courir", "courir (maintenir)"], ["sauter", "sauter"],
	["interagir", "renifler, lire, s'asseoir..."], ["fouiller", "fouiller la terre"],
	["glisser", "glisser sur le ventre"], ["planter", "planter un gland"],
	["danser", "Spectacle en rythme"], ["meteo", "changer le temps"], ["garde_robe", "garde-robe"],
	["carnet", "carnet de nature"], ["carte", "carte de la forêt"], ["construire", "construire (objets du troc)"], ["manger", "manger (reprendre des forces)"], ["lancer", "lancer une pomme de pin (tir)"], ["journal", "journal illustré"],
	["mouvement_2", "saluer"], ["photo", "photo (sans l'interface)"], ["mode_photo", "mode photo"], ["deux_joueurs", "deux joueurs"],
	["camera_gauche", "caméra à gauche"], ["camera_droite", "caméra à droite"],
	["camera_monter", "caméra plus haut"], ["camera_baisser", "caméra plus bas"],
	["camera_souris", "tourner la caméra (maintenir)"], ["camera_approcher", "zoom"],
	["pause", "pause"], ["menu", "ce menu"],
]

var _confirmer := false  # Nouvelle partie presse une fois : la prochaine efface

@onready var _choix: Control = $Choix
@onready var _liste: GridContainer = $Commandes/Contenu/Defilement/Liste


func _ready() -> void:
	$Choix/Jouer.pressed.connect(jouer)
	$Choix/Spectacle.pressed.connect(spectacle)
	$Choix/Commandes.pressed.connect(montrer_commandes)
	$Choix/Quitter.pressed.connect(quitter)
	$Choix/Nouvelle.pressed.connect(nouvelle_partie)
	$Choix/Nouvelle.focus_exited.connect(_demander.bind(false))
	$Commandes/Contenu/Retour.pressed.connect(_retour)
	$Commandes/Contenu/Retablir.pressed.connect(retablir_touches)
	$Choix/Reglages.pressed.connect(montrer_reglages)
	$Choix/Succes.pressed.connect(montrer_succes)
	$Choix/Album.pressed.connect(montrer_album)
	$Choix/Parties.pressed.connect(montrer_parties)
	$Choix/Association.pressed.connect(montrer_association)
	$Choix/Decouverte.pressed.connect(decouvrir)
	$Choix/DeuxJoueurs.pressed.connect(_deux_joueurs)
	$Succes/Contenu/Retour.pressed.connect(_retour)
	$Reglages/Contenu/Retour.pressed.connect(_retour)
	var g := $Reglages/Contenu/Grille
	g.get_node("Volume").value_changed.connect(func(v): _regler("volume", v))
	g.get_node("Ambiance").value_changed.connect(func(v): _regler("ambiance", v))
	g.get_node("Musique").value_changed.connect(func(v): _regler("musique", v))
	g.get_node("Qualite").item_selected.connect(func(i): _regler("qualite", i))
	g.get_node("Sensibilite").value_changed.connect(func(v): _regler("sensibilite", v))
	g.get_node("PleinEcran").toggled.connect(func(v): _regler("plein_ecran", v))
	g.get_node("TailleTexte").item_selected.connect(func(i): _regler("taille_texte", i))
	g.get_node("Langue").item_selected.connect(func(i): _regler("langue", i))
	g.get_node("SousTitres").toggled.connect(func(v): _regler("sous_titres", v))
	g.get_node("Daltoniens").toggled.connect(func(v): _regler("daltoniens", v))
	visible = false
	if au_demarrage:
		ouvrir.call_deferred()


func _main() -> Node:
	return get_node_or_null(main)


func _deux_joueurs() -> void:
	var d := get_node_or_null(deux_joueurs)
	if d:
		d.basculer()
	jouer()


func ouvrir() -> void:
	var d := get_node_or_null(deux_joueurs)
	$Choix/DeuxJoueurs.text = "Un joueur" if d and d.actif else "Deux joueurs"
	visible = true
	_choix.visible = true
	$Commandes.visible = false
	$Reglages.visible = false
	_cacher(true)
	var s := get_node_or_null(sauvegarde)
	_demander(false)
	$Choix/Nouvelle.visible = s != null and s.existe()
	$Choix/Jouer.text = "Continuer" if s and s.existe() else "Jouer"
	if s and visible and s.existe() and _main() and _main().mode == 2:
		s.enregistrer()
	var m := _main()
	if m:
		m.commandes_bloquees = true
	$Choix/Jouer.grab_focus()


func fermer() -> void:
	visible = false
	_cacher(false)
	var m := _main()
	if m:
		m.commandes_bloquees = false


func _cacher(oui: bool) -> void:
	for c in cacher:
		var n := get_node_or_null(c) as CanvasItem
		if n:
			n.visible = not oui


## Jouer : Woinux est a vous, la ou il se trouve. Au debut d'une nouvelle partie (pas encore de
## sauvegarde), la cinematique d'ouverture (noeud « ouverture ») passe d'abord.
func jouer() -> void:
	var s := get_node_or_null(sauvegarde)
	var o := get_node_or_null(ouverture)
	var m := _main()
	if o and o.active and not o.en_cours and (s == null or not s.existe()):
		visible = false  # l'interface reste cachee pendant la cinematique
		o.finie.connect(func(): fermer(), CONNECT_ONE_SHOT)
		o.jouer()
		return
	fermer()
	if m and m.has_method("jouer_librement"):
		m.jouer_librement()


## Lance le parcours de decouverte (sans la cinematique d'ouverture).
func decouvrir() -> void:
	fermer()
	var m := _main()
	if m and m.has_method("jouer_librement"):
		m.jouer_librement()
	var p := get_node_or_null(parcours)
	if p:
		p.commencer()


func quitter() -> void:
	var s := get_node_or_null(sauvegarde)
	if s:
		s.enregistrer()
	get_tree().quit()


func _demander(oui: bool) -> void:
	_confirmer = oui
	$Choix/Nouvelle.text = texte_confirmer if oui else texte_nouvelle


## Nouvelle partie efface celle en cours : le bouton demande d'abord confirmation, et y renonce
## des qu'on passe a un autre bouton.
func nouvelle_partie() -> void:
	if not _confirmer:
		_demander(true)
		return
	_demander(false)
	var s := get_node_or_null(sauvegarde)
	if s:
		s.nouvelle_partie()


## Regarder le Spectacle avec sa musique ; Echap revient au menu.
func spectacle() -> void:
	fermer()
	var m := _main()
	if m and m.has_method("jouer_spectacle"):
		m.jouer_spectacle()


## Les commandes : chaque touche est un bouton ; le presser puis appuyer sur une autre touche la
## change (Echap annule). « Retablir les touches » remet celles des Controles du projet.
func montrer_commandes() -> void:
	_remplir_commandes()
	_choix.visible = false
	$Commandes.visible = true
	$Commandes/Contenu/Retour.grab_focus()


var _attend: Button = null  # bouton dont on attend la nouvelle touche


func _remplir_commandes() -> void:
	var garder := _attend.name if _attend else &""
	_attend = null
	for c in _liste.get_children():
		_liste.remove_child(c)
		c.queue_free()
	var m := _main()
	for c in commandes:
		if not InputMap.has_action(c[0]):
			continue
		var t := Button.new()
		t.name = "Touche_" + c[0]
		t.text = m._touche(c[0]) if m and m.has_method("_touche") else c[0]
		t.custom_minimum_size.x = 110
		t.tooltip_text = "Changer la touche"
		var action: String = c[0]
		t.pressed.connect(func(): _attendre(t, action))
		_liste.add_child(t)
		var l := Label.new()
		l.text = c[1]
		_liste.add_child(l)
	if garder != &"":
		var b := _liste.get_node_or_null(NodePath(garder)) as Button
		if b:
			b.grab_focus()


func _attendre(b: Button, action: String) -> void:
	if _attend:
		_remplir_commandes()
	_attend = b
	b.set_meta("action", action)
	b.text = "…"


func _input(event: InputEvent) -> void:
	if _attend == null or not (event is InputEventKey) or not event.pressed or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	var k := event as InputEventKey
	var code := k.keycode if k.keycode != KEY_NONE else k.physical_keycode
	var b := _attend
	if code != KEY_ESCAPE:
		var r := get_node_or_null(reglages)
		if r and r.has_method("changer_touche"):
			r.changer_touche(b.get_meta("action"), code)
	_attend = b  # pour lui rendre le focus
	_remplir_commandes()


func retablir_touches() -> void:
	var r := get_node_or_null(reglages)
	if r and r.has_method("retablir_touches"):
		r.retablir_touches()
	_remplir_commandes()


func montrer_reglages() -> void:
	var r := get_node_or_null(reglages)
	if r:
		var g := $Reglages/Contenu/Grille
		g.get_node("Volume").set_value_no_signal(r.volume)
		g.get_node("Ambiance").set_value_no_signal(r.ambiance)
		g.get_node("Musique").set_value_no_signal(r.musique)
		g.get_node("Qualite").select(r.qualite)
		g.get_node("Sensibilite").set_value_no_signal(r.sensibilite)
		g.get_node("PleinEcran").set_pressed_no_signal(r.plein_ecran)
		g.get_node("TailleTexte").select(r.taille_texte)
		g.get_node("Langue").select(r.langue)
		g.get_node("SousTitres").set_pressed_no_signal(r.sous_titres)
		g.get_node("Daltoniens").set_pressed_no_signal(r.daltoniens)
	_choix.visible = false
	$Reglages.visible = true
	$Reglages/Contenu/Grille/Volume.grab_focus()


func _regler(cle: String, valeur: Variant) -> void:
	var r := get_node_or_null(reglages)
	if r:
		r.regler(cle, valeur)


## L'album de cartes, par-dessus le menu (qui reste ouvert derriere).
func montrer_album() -> void:
	var a := get_node_or_null(album)
	if a:
		a.ouvrir()


## La page de l'association, par-dessus le menu.
func montrer_association() -> void:
	var a := get_node_or_null(association)
	if a:
		a.ouvrir()


## Les trois emplacements de partie, par-dessus le menu.
func montrer_parties() -> void:
	var p := get_node_or_null(parties)
	if p:
		p.ouvrir()


## Les succes du noeud « succes », releves ou non.
func montrer_succes() -> void:
	var l := $Succes/Contenu/Liste
	for n in l.get_children():
		l.remove_child(n)
		n.queue_free()
	var s := get_node_or_null(succes)
	if s:
		var faits: PackedStringArray = get_tree().root.get_node("Partie").succes
		$Succes/Contenu/Titre.text = tr("Succès (%d/%d)") % [s.releves(), s.liste.size()]
		for d in s.liste:
			var fait := faits.has(d.resource_path.get_file().get_basename())
			var t := Label.new()
			t.text = "%s %s — %s" % ["✓" if fait else "○", tr(d.nom), tr(d.description)]
			if not fait:
				t.theme_type_variation = &"Discret"
			l.add_child(t)
	_choix.visible = false
	$Succes.visible = true
	$Succes/Contenu/Retour.grab_focus()


func _retour() -> void:
	var depuis := $Choix/Reglages if $Reglages.visible else ($Choix/Succes if $Succes.visible else $Choix/Commandes)
	$Commandes.visible = false
	$Reglages.visible = false
	$Succes.visible = false
	_choix.visible = true
	depuis.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_action_pressed("menu"):
		return
	for a in autres_menus:
		var n := get_node_or_null(a) as CanvasItem
		if n and n.visible:
			return  # Echap ferme d'abord l'autre menu
	for j in jeux:
		var n := get_node_or_null(j)
		if n and "actif" in n and n.actif:
			return
	if not visible:
		var m := _main()
		if m and m.commandes_bloquees and not (m.has_method("spectacle_en_cours") and m.spectacle_en_cours()):
			return  # un autre jeu (Spectacle en rythme...) a la main
		if m and m.has_method("arreter_spectacle") and m.spectacle_en_cours():
			m.arreter_spectacle()
		ouvrir()
	elif $Commandes.visible or $Reglages.visible or $Succes.visible:
		_retour()
	else:
		jouer()
	get_viewport().set_input_as_handled()
