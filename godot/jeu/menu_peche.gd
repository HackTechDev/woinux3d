extends Control
## Petit jeu de la peche (lance par un coin de peche, jeu/coin_peche.gd). Le bouchon flotte ;
## quand il plonge, il faut ferrer (interagir, E) pendant que le curseur qui va et vient passe
## dans la zone verte. Trop tot, trop tard ou a cote : le poisson s'echappe. Un poisson pris est
## compte (Partie.poissons) et son espece entre au carnet de nature. Echap releve la ligne.

@export var main: NodePath = ^"../.."
## Attente avant que ca morde, en secondes : entre les deux, au hasard.
@export var attente_min := 2.0
@export var attente_max := 6.0
## Temps pour ferrer une fois que ca mord.
@export var duree_touche := 2.2
## Largeur de la zone verte (fraction de la jauge) pour un poisson facile, et pour le plus difficile.
@export var zone_facile := 0.32
@export var zone_difficile := 0.1
## Allers-retours du curseur par seconde, poisson facile et difficile.
@export var vitesse_facile := 0.7
@export var vitesse_difficile := 1.8
@export var couleur_jauge := Color(0.15, 0.1, 0.06, 0.75)
@export var couleur_zone := Color(0.35, 0.8, 0.3)
@export var couleur_curseur := Color(1, 0.95, 0.8)
@export var eclaboussure: PackedScene = preload("res://jeu/objets/eclaboussure.tscn")

enum Etat { INACTIF, ATTENTE, TOUCHE }

var etat := Etat.INACTIF
var coin: CoinPeche
var poisson: Prise
var _t := 0.0
var _attente := 0.0
var _zone := Vector2(0.4, 0.6)
var _curseur := 0.0
var _vitesse := 1.0
@onready var _texte: Label = $Panneau/Contenu/Texte
@onready var _jauge: Control = $Panneau/Contenu/Jauge


func _ready() -> void:
	add_to_group("peche")
	visible = false
	_jauge.draw.connect(_dessiner)


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func commencer(c: CoinPeche) -> void:
	if etat != Etat.INACTIF or c.prises_ici().is_empty():
		return
	coin = c
	visible = true
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = true
	coin.ligne_a_l_eau(true)
	_attendre()


func _attendre() -> void:
	etat = Etat.ATTENTE
	_t = 0.0
	_attente = randf_range(attente_min, attente_max)
	poisson = _tirer()
	_texte.text = tr("Le bouchon flotte… Attendez qu'il plonge, puis ferrez avec %s.") % _touche()
	coin.touche = 0.0
	_jauge.queue_redraw()


func _touche() -> String:
	var m := get_node_or_null(main)
	return m._touche("interagir") if m and m.has_method("_touche") else "E"


## Un poisson du coin, au hasard selon sa frequence.
func _tirer() -> Prise:
	var liste := coin.prises_ici()
	var total := 0.0
	for p in liste:
		total += maxf(p.frequence, 0.0)
	var r := randf() * total
	for p in liste:
		r -= maxf(p.frequence, 0.0)
		if r <= 0.0:
			return p
	return liste[-1]


func _process(delta: float) -> void:
	if etat == Etat.INACTIF or get_tree().paused:
		return
	_t += delta
	if etat == Etat.ATTENTE and _t >= _attente:
		etat = Etat.TOUCHE
		_t = 0.0
		var d := poisson.difficulte
		var w := lerpf(zone_facile, zone_difficile, d)
		var sac := get_tree().get_first_node_in_group("sac")
		if sac and sac.utilisable("canne"):  # sa propre canne : zone plus large
			w *= sac.bonus_canne
		var c := randf_range(w / 2.0 + 0.05, 1.0 - w / 2.0 - 0.05)
		_zone = Vector2(c - w / 2.0, c + w / 2.0)
		_vitesse = lerpf(vitesse_facile, vitesse_difficile, d)
		coin.touche = 1.0
		_gerbe()
		_texte.text = tr("Ça mord ! Ferrez (%s) quand le curseur est dans le vert.") % _touche()
	elif etat == Etat.TOUCHE:
		_curseur = pingpong(_t * _vitesse * 2.0, 1.0)
		if _t >= duree_touche:
			_rate(tr("Trop tard, le poisson a filé."))
	_jauge.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if etat == Etat.INACTIF or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel"):
		finir()
	elif event.is_action_pressed("interagir"):
		ferrer()
	else:
		return
	get_viewport().set_input_as_handled()


## Ferre : prend le poisson si le curseur est dans la zone verte. Renvoie true si pris.
func ferrer() -> bool:
	if etat == Etat.ATTENTE:
		_rate(tr("Trop tôt ! Le poisson a eu peur."))
	elif etat == Etat.TOUCHE:
		if _curseur >= _zone.x and _curseur <= _zone.y:
			_prendre()
			return true
		_rate(tr("Raté, le poisson s'est décroché."))
	return false


func _prendre() -> void:
	var p := _partie()
	var id := poisson.espece.resource_path.get_file().get_basename()
	p.poissons[id] = p.poissons.get(id, 0) + 1
	var taille := randf_range(poisson.taille_min, poisson.taille_max)
	var nom := tr(poisson.espece.nom)
	var texte := tr("Woinux a pêché : %s, %d cm !") % [nom, roundi(taille)]
	if not p.carnet.has(id):
		p.carnet.append(id)
		texte += " " + tr("(nouveau dans le carnet)")
		p.decouvrir("espece_" + id, poisson.espece.nom, poisson.espece.fiche)
	p.change.emit()
	p.annoncer(texte)
	_gerbe()
	finir()


func _rate(texte: String) -> void:
	_partie().annoncer(texte)
	finir()


func finir() -> void:
	etat = Etat.INACTIF
	visible = false
	if coin:
		coin.ligne_a_l_eau(false)
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = false


func _gerbe() -> void:
	var b := coin.get_node_or_null(coin.bouchon) as Node3D if coin else null
	if eclaboussure and b:
		var e: Node3D = eclaboussure.instantiate()
		coin.add_child(e)
		e.global_position = b.global_position
		e.scale = Vector3.ONE * 0.5


func _dessiner() -> void:
	var s := _jauge.size
	_jauge.draw_rect(Rect2(Vector2.ZERO, s), couleur_jauge)
	if etat != Etat.TOUCHE:
		return
	_jauge.draw_rect(Rect2(Vector2(_zone.x * s.x, 0), Vector2((_zone.y - _zone.x) * s.x, s.y)), couleur_zone)
	var x := _curseur * s.x
	_jauge.draw_rect(Rect2(Vector2(x - 3, -4), Vector2(6, s.y + 8)), couleur_curseur)
