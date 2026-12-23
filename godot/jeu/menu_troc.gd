extends Control
## Menu du troc (ouvert par un etal, jeu/etal.gd) : chaque offre, avec son prix ; « Échanger »
## paie avec le panier et donne l'objet (Partie.objets). Le jeu ne repond plus aux commandes
## tant que le menu est ouvert. Il sert aussi de menu de la cuisine (feu de camp) : une recette
## (jeu/recette.gd) se mange tout de suite et donne ses bonus (noeud du groupe « bonus »).

@export var main: NodePath = ^"../.."
@export var deja := "Déjà à vous"
## Texte du bouton d'une offre, et d'une recette.
@export var bouton := "Échanger"
@export var bouton_recette := "Cuisiner"
## Commandes du village (quand le menu est ouvert par un etal qui en a).
@export var titre_commandes := "Commandes du village"
@export var titre_offres := "Troc"
@export var bouton_livrer := "Livrer"
@export var texte_livree := "Livrée, merci !"

@onready var _liste: VBoxContainer = find_child("Liste")
var _offres: Array[Offre] = []
var _etal: Node = null  # etal qui a ouvert le menu : ses commandes du village sont montrees
var _titre_defaut := ""


func _ready() -> void:
	visible = false
	$Panneau/Contenu/Fermer.pressed.connect(fermer)


## Ouvre le menu sur ces offres ; « titre » remplace un moment celui du menu (vide : le sien).
func ouvrir(offres: Array[Offre], titre := "", etal: Node = null) -> void:
	_etal = etal
	var t := find_child("Titre") as Label
	if t:
		if _titre_defaut == "":
			_titre_defaut = t.text
		t.text = titre if titre != "" else _titre_defaut
	_offres = offres
	visible = true
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = true
	_remplir()
	$Panneau/Contenu/Fermer.grab_focus()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = false


func _unhandled_input(event: InputEvent) -> void:
	if visible and not event.is_echo() and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("interagir")):
		fermer()
		get_viewport().set_input_as_handled()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func echanger(o: Offre) -> bool:
	var p := _partie()
	if o is Recette:
		if not p.payer(o.prix()):
			return false
		var b := get_tree().get_first_node_in_group("bonus")
		if b:
			b.manger(o)
		if visible:
			_remplir()
		return true
	if o is OffreCarte:  # une carte a collectionner, tant qu'il en reste a gagner
		if o.epuisee(get_tree()) or not p.payer(o.prix()):
			return false
		o.donner(get_tree())
		if visible:
			_remplir()
		return true
	if p.objets.has(o.objet) or not p.payer(o.prix()):
		return false
	p.objets.append(o.objet)
	p.change.emit()
	p.annoncer(tr("Troc : %s !") % tr(o.nom))
	if visible:
		_remplir()
	return true


func _remplir() -> void:
	for n in _liste.get_children():
		_liste.remove_child(n)
		n.queue_free()
	var p := _partie()
	if _etal and _etal.has_method("du_jour"):
		_commandes(p)
	for o in _offres:
		var titre := Label.new()
		titre.text = "%s — %s" % [tr(o.nom), o.prix_texte()]
		_liste.add_child(titre)
		var d := Label.new()
		d.text = o.description
		d.theme_type_variation = &"Discret"
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size.x = 380
		_liste.add_child(d)
		var b := Button.new()
		var a: bool = (o.epuisee(get_tree()) if o is OffreCarte else p.objets.has(o.objet)) and not o is Recette
		var assez := true
		var prix := o.prix()
		for k in prix:
			assez = assez and p.panier.get(k, 0) >= prix[k]
		b.text = deja if a else ((bouton_recette if o is Recette else bouton) if assez else "Pas assez dans le panier")
		b.disabled = a or not assez
		b.pressed.connect(func(): echanger(o))
		_liste.add_child(b)


func _commandes(p: Node) -> void:
	var l: Array = _etal.du_jour()
	if l.is_empty():
		return
	var t := Label.new()
	t.text = tr(titre_commandes)
	t.theme_type_variation = &"Titre"
	_liste.add_child(t)
	for c: Commande in l:
		var titre := Label.new()
		titre.text = "%s — %s → %d %s" % [c.habitant, c.demande_texte(), c.pieces, p.nom("piece", c.pieces)]
		_liste.add_child(titre)
		var d := Label.new()
		d.text = tr(c.texte)
		d.theme_type_variation = &"Discret"
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size.x = 380
		_liste.add_child(d)
		var b := Button.new()
		var faite: bool = _etal.livree(c)
		var assez := true
		var dem := c.demande()
		for k in dem:
			assez = assez and p.panier.get(k, 0) >= dem[k]
		b.text = tr(texte_livree) if faite else tr(bouton_livrer) if assez else tr("Pas assez dans le panier")
		b.disabled = faite or not assez
		b.pressed.connect(func():
			if _etal.livrer(c):
				_remplir())
		_liste.add_child(b)
	var s := Label.new()
	s.text = tr(titre_offres)
	s.theme_type_variation = &"Titre"
	_liste.add_child(s)
