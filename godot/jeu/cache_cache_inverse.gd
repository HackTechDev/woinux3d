extends Node3D
## Cache-cache inverse : au puits du village, E (Interaction enfant) lance la partie. Un habitant
## (« habitant ») compte, les yeux fermes, pendant que Woinux se cache dans un des buissons
## (enfants « Buissons », jeu/buisson.gd). Puis il le cherche de buisson en buisson : Woinux hors
## d'un buisson, a moins de « vue » metres, est trouve ; cache, il n'est trouve que s'il bouge
## quand l'habitant est tout pres. S'il tient jusqu'a la fin, il gagne des glands.

@export var habitant: NodePath = ^"../Habitants/Mirabelle"
@export var joueur: NodePath = ^"../Joueur"
@export var affichage: NodePath = ^"../Interface/CacheCache"
@export var duree_compte := 10.0
@export var duree_recherche := 45.0
@export var vitesse := 1.5
## Distance a laquelle l'habitant voit Woinux a decouvert, et l'entend bouger dans un buisson.
@export var vue := 7.0
@export var oreille := 2.2
## Secondes a fouiller chaque buisson.
@export var fouille := 1.5
@export var glands := 2
@export var texte_compte := "%s compte jusqu'à 10… Cache-toi dans un buisson et ne bouge plus !"
@export var texte_cherche := "« Prêt ou pas, j'arrive ! »"
@export var texte_vu := "« Je te vois, Woinux ! » Trouvé…"
@export var texte_bouge := "« Ce buisson a bougé… Trouvé ! »"
@export var texte_gagne := "%s ne t'a pas trouvé ! +%d glands."
@export var etiquette_compte := "Cache-cache : %s compte… %d"
@export var etiquette_cherche := "Cache-cache : reste caché ! %d s"

enum Etat { REPOS, COMPTE, RECHERCHE }
var etat := Etat.REPOS
var temps := 0.0
var trouve := false
var _ordre: Array[Node3D] = []
var _but := 0
var _pause := 0.0
var _t := 0.0


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): commencer())


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _habitant() -> Node3D:
	return get_node_or_null(habitant) as Node3D


func buissons() -> Array[Node3D]:
	var l: Array[Node3D] = []
	var b := get_node_or_null("Buissons")
	if b:
		for c in b.get_children():
			if c.has_method("contient"):
				l.append(c)
	return l


func cache() -> bool:
	var j := get_node_or_null(joueur) as Node3D
	for b in buissons():
		if b.contient(j):
			return true
	return false


func commencer() -> void:
	var h := _habitant()
	if etat != Etat.REPOS or h == null:
		return
	etat = Etat.COMPTE
	temps = duree_compte
	trouve = false
	h.conduit = self
	h.visible = true
	h.global_position = global_position + global_basis.z * 0.6
	h.rotation.y = rotation.y  # face au puits, les yeux fermes
	_partie().annoncer(tr(texte_compte) % h.nom)


func _process(delta: float) -> void:
	if etat == Etat.REPOS:
		return
	_t += delta
	temps -= delta
	var h := _habitant()
	if h == null:
		_finir()
		return
	if etat == Etat.COMPTE:
		_afficher(tr(etiquette_compte) % [h.nom, ceili(maxf(temps, 0.0))])
		if temps <= 0.0:
			etat = Etat.RECHERCHE
			temps = duree_recherche
			_ordre = buissons()
			_ordre.shuffle()
			_but = 0
			_pause = 0.0
			_partie().annoncer(tr(texte_cherche))
		return
	_afficher(tr(etiquette_cherche) % ceili(maxf(temps, 0.0)))
	_chercher(h, delta)
	_guetter(h)
	if etat == Etat.RECHERCHE and temps <= 0.0:
		var p := _partie()
		p.panier["gland"] = p.panier.get("gland", 0) + glands
		p.change.emit()
		p.annoncer(tr(texte_gagne) % [h.nom, glands])
		_finir()


func _chercher(h: Node3D, delta: float) -> void:
	var modele := h.get_node_or_null("Modele") as Node3D
	if _ordre.is_empty():
		return
	if _pause > 0.0:
		_pause -= delta
		if modele:
			modele.rotation.z = lerpf(modele.rotation.z, 0.0, 5.0 * delta)
			modele.position.y = 0.0
		h.rotation.y += sin(_t * 2.0) * delta  # il regarde autour
		return
	var b := _ordre[_but % _ordre.size()]
	var but := b.global_position + (h.global_position - b.global_position).normalized() * 1.1
	var d := but - h.global_position
	d.y = 0.0
	if d.length() < 0.2:
		_pause = fouille
		_but += 1
		return
	h.global_position += d.normalized() * minf(d.length(), vitesse * delta)
	if h.has_method("sol"):
		h.global_position.y = h.sol(h.global_position.x, h.global_position.z, h.global_position.y)
	h.rotation.y = lerp_angle(h.rotation.y, atan2(d.x, d.z), minf(1.0, 6.0 * delta))
	if modele:
		modele.rotation.z = sin(_t * 8.0) * 0.08
		modele.position.y = absf(sin(_t * 8.0)) * 0.05


func _guetter(h: Node3D) -> void:
	var j := get_node_or_null(joueur) as CharacterBody3D
	if j == null:
		return
	var dist := Vector2(j.global_position.x - h.global_position.x, j.global_position.z - h.global_position.z).length()
	var bouge := Vector2(j.velocity.x, j.velocity.z).length() > 0.2
	if not cache() and dist < vue:
		_trouve(texte_vu)
	elif cache() and bouge and dist < oreille:
		_trouve(texte_bouge)


func _trouve(texte: String) -> void:
	trouve = true
	_partie().annoncer(tr(texte))
	_finir()


func _finir() -> void:
	etat = Etat.REPOS
	_afficher("")
	var h := _habitant()
	if h:
		h.conduit = null  # il retourne a ses occupations


func _afficher(t: String) -> void:
	var l := get_node_or_null(affichage) as Label
	if l:
		l.text = t
