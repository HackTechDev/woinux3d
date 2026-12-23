extends Control
## Album de cartes (action « album », Y, ou bouton Album du menu) : un onglet par serie, les cartes
## trouvees et les manquantes en silhouette ; la carte choisie s'affiche en grand avec sa fiche.
## En bas, la recompense de la serie (gagnee quand elle est complete).

@export var collection: NodePath = ^"../../Cartes"
@export var main: NodePath = ^"../.."
## Diplome d'explorateur du libre (jeu/diplome.gd), propose quand toutes les series sont completes.
@export var diplome: NodePath = ^"../Diplome"
## Series dans l'ordre des onglets, et leur nom.
@export var series: PackedStringArray = ["logiciels", "distributions", "histoire", "commandes"]
@export var noms: PackedStringArray = ["Logiciels", "Distributions", "Histoire", "Commandes"]
@export var taille_carte := Vector2(120, 168)
@export var texte_manquante := "Carte pas encore trouvée : cherche dans la forêt, remporte des succès ou passe au troc du village."
@export var texte_recompense := "Récompense de la série : %s"
@export var texte_obtenue := "Récompense obtenue : %s (dans la garde-robe)"

var serie := 0
var _bloquees_avant := false


func _ready() -> void:
	visible = false
	var o := find_child("Onglets") as TabBar
	if o:
		o.clear_tabs()
		for n in noms:
			o.add_tab(n)
		o.tab_changed.connect(func(i): montrer_serie(i))
	var bd := find_child("Diplome") as Button
	if bd:
		bd.pressed.connect(func():
			var d := get_node_or_null(diplome)
			if d:
				fermer()
				d.ouvrir())
	var f := find_child("Fermer") as Button
	if f:
		f.pressed.connect(fermer)


func _collection() -> Collection:
	return get_node_or_null(collection) as Collection


func ouvrir() -> void:
	var m := get_node_or_null(main)
	visible = true
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	montrer_serie(serie)
	var d := get_node_or_null(diplome)
	var b := find_child("Diplome") as Button
	if b:
		b.visible = d != null and d.merite()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func montrer_serie(i: int) -> void:
	serie = wrapi(i, 0, series.size())
	var o := find_child("Onglets") as TabBar
	if o and o.current_tab != serie:
		o.set_current_tab(serie)
	var c := _collection()
	var grille := find_child("Grille") as GridContainer
	if c == null or grille == null:
		return
	for n in grille.get_children():
		grille.remove_child(n)
		n.queue_free()
	var s := series[serie]
	var liste := c.de_serie(s)
	liste.sort_custom(func(a, b): return a.annee < b.annee if a.annee != b.annee else a.titre < b.titre)
	var premiere: CarteVue = null
	for carte in liste:
		var v := CarteVue.new()
		v.carte = carte
		v.connue = c.possede(carte)
		v.custom_minimum_size = taille_carte
		v.focus_mode = Control.FOCUS_ALL
		v.mouse_filter = Control.MOUSE_FILTER_STOP
		v.focus_entered.connect(choisir.bind(carte))
		v.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: v.grab_focus())
		grille.add_child(v)
		if premiere == null:
			premiere = v
	var titre := find_child("Titre") as Label
	if titre:
		titre.text = tr("Album de cartes — %s (%d/%d)") % [tr(noms[serie]), c.trouvees(s), liste.size()]
	var r := find_child("Recompense") as Label
	if r:
		var nom: String = c.recompenses.get(s, "")
		r.text = "" if nom == "" else (tr(texte_obtenue) if c.recompense_obtenue(s) else tr(texte_recompense)) % tr(nom)
	if premiere:
		premiere.grab_focus()
		choisir(premiere.carte)


## Montre la carte en grand, avec sa fiche (ou un indice si elle manque).
func choisir(carte: CarteInfo) -> void:
	var c := _collection()
	var connue := c != null and c.possede(carte)
	var g := find_child("Grande") as CarteVue
	if g:
		g.carte = carte
		g.connue = connue
	var t := find_child("Texte") as Label
	if t:
		t.text = tr(carte.texte) if connue else tr(texte_manquante)
	var d := find_child("Detail") as Label
	if d:
		var lignes := PackedStringArray()
		if connue:
			if carte.detail != "":
				lignes.append(tr(carte.detail))
			if carte.famille:
				lignes.append(tr("Dérive de : %s") % tr(carte.famille.titre))
			if carte.public != "":
				lignes.append(tr("Pour : %s") % tr(carte.public))
		d.text = "\n".join(lignes)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if not visible:
		if event.is_action_pressed("album"):
			var m := get_node_or_null(main)
			if m and (m.commandes_bloquees or not m.disponible()):
				return
			ouvrir()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("tourner_gauche"):
		montrer_serie(serie - 1)
	elif event.is_action_pressed("tourner_droite"):
		montrer_serie(serie + 1)
	elif event.is_action_pressed("album") or event.is_action_pressed("ui_cancel"):
		fermer()
	else:
		return
	get_viewport().set_input_as_handled()
