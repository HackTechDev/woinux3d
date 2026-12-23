extends Node
## Humeur de Woinux (Partie.humeur, de 0 a 1, jauge « affichage ») : elle monte quand il mange,
## danse (Spectacle), rit, salue, se roule dans la boue ou passe du temps pres de ses amis (les
## habitants, Tux) ; elle baisse doucement avec le temps, sous la pluie et a bout de souffle.
## De bonne humeur, il sourit souvent et rit tout seul quand il attend ; de mauvaise humeur, il
## boude et baille.

@export var scene: NodePath = ^"../.."
@export var affichage: NodePath = ^"../../Interface/Humeur"
@export var expressions: NodePath = ^"../Woinux/Squelette/Skeleton3D/Expressions"
@export var endurance: NodePath = ^"../Endurance"
@export var boue: NodePath = ^"../Boue"
@export var meteo: NodePath = ^"../../Meteo"
## Amis : enfants de « habitants », et ces noeuds.
@export var habitants: NodePath = ^"../../Habitants"
@export var amis: Array[NodePath] = [^"../../Animaux/Tux"]
@export var distance_amis := 4.0
@export_group("Gains et pertes")
@export var gain_repas := 0.12
## Gestes qui rendent heureux, et ce qu'ils rapportent.
@export var gestes: Dictionary[String, float] = {"Spectacle": 0.2, "Rire": 0.06, "Saluer": 0.04, "Rouler": 0.1}
## Par seconde : en se roulant dans la boue, pres d'un ami.
@export var gain_boue := 0.06
@export var gain_amis := 0.012
## Par seconde : toujours, sous la pluie, a bout de souffle.
@export var perte := 0.0025
@export var perte_pluie := 0.003
@export var perte_essouffle := 0.01
@export_group("Effets")
@export_range(0.0, 1.0) var seuil_joie := 0.75
@export_range(0.0, 1.0) var seuil_bouderie := 0.3
## Secondes entre deux expressions, et d'attente avant un geste spontane.
@export var periode := 7.0
@export var attente_geste := 12.0
@export var geste_joie := "Rire"
@export var geste_ennui := "Bailler"

var _boue_avant := 0.0
var _t := 0.0
var _immobile := 0.0
@onready var _scene: Node = get_node_or_null(scene)


func _ready() -> void:
	var e := get_node_or_null(endurance)
	if e and e.has_signal("mange"):
		e.mange.connect(func(_s): changer(gain_repas))
	if _scene and _scene.has_signal("geste_fini"):
		_scene.geste_fini.connect(_geste)
	_afficher()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func valeur() -> float:
	return _partie().humeur


func changer(quantite: float) -> void:
	var p := _partie()
	p.humeur = clampf(p.humeur + quantite, 0.0, 1.0)
	_afficher()


func _geste(nom: String, fini: bool) -> void:
	if fini and gestes.has(nom):
		changer(gestes[nom])


func _process(delta: float) -> void:
	if _scene == null or _scene.en_pause or get_tree().paused or _scene.mode != 2:  # en jouant librement
		return
	var d := -perte
	var b := get_node_or_null(boue)
	if b and "quantite" in b:
		if b.quantite > _boue_avant + 0.0001:
			d += gain_boue
		_boue_avant = b.quantite
	var m := get_node_or_null(meteo)
	var sac := get_tree().get_first_node_in_group("sac")
	if m and m.temps == 1 and not (sac and sac.abrite()):  # pluie (et orage), sans parapluie
		d -= perte_pluie
	var e := get_node_or_null(endurance)
	if e and e.essouffle:
		d -= perte_essouffle
	if _pres_d_un_ami():
		d += gain_amis
	changer(d * delta)
	_effets(delta)


func _pres_d_un_ami() -> bool:
	var j: Node3D = _scene.joueur
	var liste: Array[Node] = []
	var h := get_node_or_null(habitants)
	if h:
		liste.append_array(h.get_children())
	for a in amis:
		var n := get_node_or_null(a)
		if n:
			liste.append(n)
	for n in liste:
		if n is Node3D and n.is_visible_in_tree() and j.global_position.distance_to(n.global_position) < distance_amis:
			return true
	return false


func _effets(delta: float) -> void:
	var h := valeur()
	_t += delta
	if _t >= periode:
		_t = 0.0
		var ex := get_node_or_null(expressions)
		if ex:
			if h >= seuil_joie:
				ex.exprimer("joie", 2.5)
			elif h <= seuil_bouderie:
				ex.exprimer("bouderie", 2.5)
	var j: CharacterBody3D = _scene.joueur
	var bouge := Vector2(j.velocity.x, j.velocity.z).length() > 0.1
	_immobile = 0.0 if bouge or _scene.commandes_bloquees else _immobile + delta
	if _immobile >= attente_geste:
		_immobile = 0.0
		if h >= seuil_joie:
			_scene.faire_geste(geste_joie)
		elif h <= seuil_bouderie:
			_scene.faire_geste(geste_ennui)


func _afficher() -> void:
	var b := get_node_or_null(affichage) as Range
	if b:
		b.value = valeur() * 100.0
		b.modulate = Color(1, 1, 1) if valeur() > seuil_bouderie else Color(0.7, 0.75, 1.0)
