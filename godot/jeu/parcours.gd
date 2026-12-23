extends Node3D
## Parcours de cinq minutes pour les stands (bouton « Découverte » du menu de depart) : Woinux
## trouve une carte cachee, lit un panneau d'information puis repond a une question, guide par
## une fleche au-dessus de chaque but (et un repere sur la boussole). Les trois etapes faites,
## un petit diplome « decouverte » s'ouvre (jeu/diplome.gd). La carte et le panneau sont les plus
## proches de Woinux parmi ceux qui restent ; une etape sans but possible est sautee.

signal fini(reussi: bool)

## Duree du parcours en secondes (0 : sans limite) ; a la fin du temps, le parcours s'arrete.
@export var duree := 300.0
@export var joueur: NodePath = ^"../Joueur"
@export var cartes_cachees: NodePath = ^"../CartesCachees"
@export var collection: NodePath = ^"../Cartes"
@export var panneaux: NodePath = ^"../PanneauxInfo"
@export var fenetre_question: NodePath = ^"../Interface/Question"
@export var diplome: NodePath = ^"../Interface/Diplome"
@export var hud: NodePath = ^"../Interface/Parcours"
## Question posee a la troisieme etape.
@export var question: Question = preload("res://jeu/parcours/question.tres")
## Hauteur (m) de la fleche au-dessus du but.
@export var hauteur_fleche := 2.6
@export var consignes: PackedStringArray = [
	"Trouve la carte qui brille et passe dessus.",
	"Lis le panneau d'information (touche E).",
	"Réponds à la question de Woinux.",
]
@export var titre_question := "Question de Woinux"
@export var texte_etape := "Découverte — étape %d/%d"
@export var texte_bravo := "Bravo, parcours terminé !"
@export var texte_temps := "Le temps est écoulé ! Reviens quand tu veux pour finir le parcours."

var actif := false
var etape := 0
var reste := 0.0
var _cible: Node3D = null


func _ready() -> void:
	var f := get_node_or_null("Fleche") as Node3D
	if f:
		f.visible = false
	var c := get_node_or_null(collection)
	if c:
		c.carte_obtenue.connect(func(_c): if actif and etape == 0: suivante())
	var p := get_node_or_null(panneaux)
	if p and p.has_signal("lu"):
		p.lu.connect(func(_pa): if actif and etape == 1: suivante())
	var q := get_node_or_null(fenetre_question)
	if q:
		q.repondu.connect(func(_j): if actif and etape == 2: suivante())
	_montrer_hud(false)


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func commencer() -> void:
	actif = true
	reste = duree
	etape = -1
	suivante()


func arreter() -> void:
	actif = false
	_cible = null
	var f := get_node_or_null("Fleche") as Node3D
	if f:
		f.visible = false
		f.remove_from_group("objectif")
	_montrer_hud(false)


func suivante() -> void:
	etape += 1
	_cible = null
	if etape >= consignes.size():
		arreter()
		_partie().annoncer(tr(texte_bravo))
		fini.emit(true)
		var d := get_node_or_null(diplome)
		if d and d.has_method("ouvrir_decouverte"):
			d.ouvrir_decouverte.call_deferred()
		return
	match etape:
		0:
			_cible = _plus_proche(_cartes())
		1:
			var p := get_node_or_null(panneaux)
			if p:
				var l: Array = p.panneaux()
				var non_lus := l.filter(func(x): return not _partie().ramasses.has(x.cle()))
				_cible = _plus_proche(non_lus if not non_lus.is_empty() else l)
		2:
			_poser_question.call_deferred()
	if etape < 2 and _cible == null:
		suivante()  # plus rien a trouver : etape sautee
		return
	_montrer_hud(true)


func _cartes() -> Array:
	var c := get_node_or_null(cartes_cachees)
	if c == null:
		return []
	return c.get_children().filter(func(x): return x is Node3D and not x.is_queued_for_deletion())


func _plus_proche(l: Array) -> Node3D:
	var j := get_node_or_null(joueur) as Node3D
	var meilleur: Node3D = null
	for n in l:
		if j == null or meilleur == null or n.global_position.distance_to(j.global_position) < meilleur.global_position.distance_to(j.global_position):
			meilleur = n
	return meilleur


func _poser_question() -> void:
	var q := get_node_or_null(fenetre_question)
	if q and question:
		q.poser(question, titre_question)


func _montrer_hud(oui: bool) -> void:
	var h := get_node_or_null(hud) as Control
	if h == null:
		return
	h.visible = oui
	if oui:
		(h.find_child("Etape") as Label).text = tr(texte_etape) % [etape + 1, consignes.size()]
		(h.find_child("Consigne") as Label).text = tr(consignes[etape])
		_temps()


func _temps() -> void:
	var h := get_node_or_null(hud) as Control
	var t := h.find_child("Temps") as Label if h else null
	if t:
		t.visible = duree > 0.0
		var s := maxi(ceili(reste), 0)
		t.text = "%d:%02d" % [s / 60, s % 60]


func _process(delta: float) -> void:
	if not actif:
		return
	var f := get_node_or_null("Fleche") as Node3D
	if f:
		var voir := _cible != null and is_instance_valid(_cible) and not _cible.is_queued_for_deletion()
		f.visible = voir
		if voir:
			f.global_position = _cible.global_position + Vector3.UP * (hauteur_fleche + 0.15 * sin(Time.get_ticks_msec() * 0.005))
			if not f.is_in_group("objectif"):
				f.add_to_group("objectif")
		elif f.is_in_group("objectif"):
			f.remove_from_group("objectif")
	if etape == 0 and _cible != null and (not is_instance_valid(_cible) or _cible.is_queued_for_deletion()):
		suivante()  # carte ramassee (deja possedee : pas de nouvelle carte)
		return
	if duree > 0.0:
		reste -= delta
		_temps()
		if reste <= 0.0:
			arreter()
			_partie().annoncer(tr(texte_temps))
			fini.emit(false)
