extends Node3D
## Sommeil choisi : a la porte de la cabane (Interaction enfant), le soir, Woinux va se coucher.
## La nuit passe en accelere (l'horloge Journee tourne vite) pendant qu'un reve se joue
## (« reve », interface/reve.tscn) ; au matin, il ressort devant la porte (enfant Reveil),
## reposé, et s'ebroue.

@export var main: NodePath = ^".."
@export var journee: NodePath = ^"../Journee"
## Scene du reve (jeu/reve.gd).
@export var reve: PackedScene = preload("res://interface/reve.tscn")
## On peut se coucher entre ces heures (le soir et la nuit).
@export_range(0.0, 24.0) var heure_coucher := 19.0
@export_range(0.0, 24.0) var heure_lever := 5.0
## Heure du reveil, et duree du reve en secondes.
@export_range(0.0, 24.0) var heure_reveil := 7.0
@export var duree_reve := 14.0
## Geste joue au reveil.
@export var animation_reveil := "Ebrouer"

var _reve: Node
var _vitesse := 1.0
var en_cours := false


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): dormir())


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func peut_dormir() -> bool:
	var h: float = _partie().heure
	return h >= heure_coucher or h < heure_lever


func dormir() -> bool:
	var m := get_node_or_null(main)
	var j := get_node_or_null(journee)
	if en_cours or m == null or j == null:
		return false
	if not peut_dormir():
		m._finir_interaction()
		_partie().annoncer(tr("Woinux n'a pas sommeil : il ira se coucher après %d h.") % int(heure_coucher))
		return false
	en_cours = true
	m.commandes_bloquees = true
	# la nuit doit passer pendant le reve
	var h: float = _partie().heure
	var heures := fmod(heure_reveil - h + 24.0, 24.0)
	_vitesse = j.minutes_par_seconde
	_reve = reve.instantiate()
	add_child(_reve)
	_reve.fini.connect(_reveil)
	_reve.jouer(duree_reve)
	# la nuit file pendant le reve, sans les fondus
	get_tree().create_timer(_reve.fondu).timeout.connect(func():
		j.minutes_par_seconde = heures * 60.0 / maxf(duree_reve - 2.0 * _reve.fondu, 1.0)
		m.get_viewport().disable_3d = true)
	return true


func _reveil() -> void:
	var m := get_node_or_null(main)
	var j := get_node_or_null(journee)
	if j:
		j.minutes_par_seconde = _vitesse
	_partie().heure = heure_reveil
	m.get_viewport().disable_3d = false
	var e := get_tree().get_first_node_in_group("endurance")
	if e:
		e.recuperer(1.0)
	var r := get_node_or_null("Reveil") as Node3D
	m._finir_interaction()
	if r:
		m.joueur.global_position = r.global_position
		m.joueur.rotation.y = r.global_rotation.y
		m.joueur.velocity = Vector3.ZERO
	m.commandes_bloquees = false
	m.faire_geste(animation_reveil)
	_partie().annoncer(tr("Bonjour ! Woinux a bien dormi : il est %s.") % (j.texte(heure_reveil) if j else ""))
	en_cours = false
	_reve.queue_free.call_deferred()
