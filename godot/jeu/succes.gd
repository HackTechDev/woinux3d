extends Node
## Succes : de petits defis (« liste », ressources de jeu/succes/), verifies deux fois par seconde.
## Un succes releve est annonce et garde dans Partie.succes (et dans la sauvegarde). Chaque
## condition est ecrite ci-dessous, dans « atteint », d'apres le nom du fichier de la ressource.

@export var liste: Array[SuccesDef] = []
@export var scene: NodePath = ^".."
@export var meteo: NodePath = ^"../Meteo"
@export var cueillette: NodePath = ^"../Cueillette"
@export var carnet: NodePath = ^"../Carnet"
@export var chasse: NodePath = ^"../ChasseLucioles"
@export var tux: NodePath = ^"../Animaux/Tux"
@export var garde_robe: NodePath = ^"../Joueur/GardeRobe"
@export var boue: NodePath = ^"../Joueur/Boue"
@export var patauger: NodePath = ^"../Joueur/Patauger"
@export var glissade: NodePath = ^"../Joueur/Glissade"
@export var etal: NodePath = ^"../Etal"
## Truffes dans le panier pour « trufficulteur », et distance de glissade pour « manchot ».
@export var truffes := 5
@export var glissade_neige := 10.0

var _t := 0.0


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func releves() -> int:
	return liste.filter(func(s): return _partie().succes.has(id(s))).size()


static func id(s: SuccesDef) -> String:
	return s.resource_path.get_file().get_basename()


func _process(delta: float) -> void:
	_t += delta
	if _t < 0.5:
		return
	_t = 0.0
	var sc := get_node_or_null(scene)
	if sc == null or sc.mode != 2:  # seulement en jouant librement
		return
	for s in liste:
		var i := id(s)
		if not _partie().succes.has(i) and atteint(i):
			_partie().succes.append(i)
			_partie().change.emit()
			_partie().annoncer(tr("Succès : %s !") % tr(s.nom))
			_partie().decouvrir("succes_" + i, s.nom, s.description)
			break  # un a la fois, pour que chaque annonce se lise


func _n(p: NodePath) -> Node:
	return get_node_or_null(p)


## La condition du succes « i » est-elle remplie ?
func atteint(i: String) -> bool:
	var p := _partie()
	var sc := _n(scene)
	match i:
		"cueilleur":
			var c := _n(cueillette)
			return c != null and c.get_child_count() == 0  # chaque objet ramasse quitte la scene
		"trufficulteur":
			return p.panier.get("truffe", 0) >= truffes
		"pluie":
			var m := _n(meteo)
			return m != null and m.temps == 1 and Input.is_action_pressed("courir") and sc.allure > sc.vitesse + 0.2
		"belle_etoile":
			return sc.endormi() and (p.heure >= 21.0 or (p.heure >= 0.0 and p.heure < 5.0))
		"boueux":
			var b := _n(boue)
			return b != null and b.quantite >= 0.99
		"patauge":
			var e := _n(patauger)
			return e != null and e.dans != null
		"manchot":
			var g := _n(glissade)
			return g != null and g.sur_la_neige() and g.distance >= glissade_neige
		"ami_tux":
			var t := _n(tux)
			return t != null and "etat" in t and t.etat in [1, 2]
		"naturaliste":
			var c := _n(carnet)
			return c != null and c.especes.size() > 0 and c.trouvees() >= c.especes.size()
		"commercant":
			var e := _n(etal)
			return e != null and e.offres.size() > 0 and e.offres.all(func(o): return p.objets.has(o.objet))
		"elegant":
			var g := _n(garde_robe)
			return g != null and g.tenues.keys().all(func(t): return p.tenues_gagnees.has(t))
		"lucioles":
			var c := _n(chasse)
			return c != null and p.lucioles >= c.objectif
		"cache_cache":
			return p.records.get("cache_cache", 0.0) > 0.0
		"chasseur_tresor":
			var c := sc.get_node_or_null("ChasseTresor")
			return c != null and p.tresor > c.morceaux.size()
	return false
