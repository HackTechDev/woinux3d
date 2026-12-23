class_name Bouche
extends Node
## Ouvre et ferme la bouche de Woinux. Les pieces de la bouche (ventre, paroi, levres, langue, dents)
## portent la cle de forme « Fermee », creee par scripts/woinux.py : 0 bouche ouverte, 1 fermee.
## L'ouverture vient, dans l'ordre : d'un appel a ouvrir() ou macher(), de l'animation en cours
## (bailler, rire, dormir...), de l'expression du visage (joie, surprise...), de la voix (la bouche bat
## pendant chaque grognement), sinon de l'ouverture au repos.

## Squelette sous lequel chercher les pieces qui ont la cle de forme.
@export var squelette: NodePath = ^"../Woinux/Squelette/Skeleton3D"
## Nom de la cle de forme de la bouche fermee.
@export var cle := &"Fermee"
## Ouverture au repos : 0 bouche fermee, 1 grande ouverte.
@export_range(0.0, 1.0) var repos := 0.0
## Ouverture pendant ces animations (une animation absente de la liste laisse decider les suivants).
@export var animations: Dictionary[String, float] = {
	"Bailler": 1.0, "Rire": 1.0, "Sursauter": 0.9, "Spectacle": 0.8, "Saluer": 0.5,
	"Eclabousser": 0.7, "Dormir": 0.0,
}
@export var melange: NodePath = ^"../Woinux/Melange"
## Ouverture pour chaque expression du visage (noeud Expressions).
@export var expressions: Dictionary[String, float] = {"joie": 0.7, "surprise": 1.0, "fatigue": 0.0, "bouderie": 0.0, "inquiet": 0.15}
@export var noeud_expressions: NodePath = ^"../Woinux/Squelette/Skeleton3D/Expressions"
## Pendant un grognement de la voix, la bouche bat entre ces deux ouvertures, a cette cadence (par seconde).
@export var voix: NodePath = ^"../Voix"
@export var voix_min := 0.25
@export var voix_max := 0.9
@export var cadence_voix := 4.5
## Mastication (macher) : ouverture maximale et cadence.
@export var macher_max := 0.45
@export var cadence_macher := 2.5
## Vitesse a laquelle la bouche suit l'ouverture voulue.
@export var souplesse := 14.0

## Ouverture actuelle, de 0 (fermee) a 1 (ouverte).
var ouverture := 0.0

var _pieces: Array = []  # [MeshInstance3D, indice de la cle]
var _force := 0.0
var _reste_force := 0.0
var _reste_macher := 0.0
var _t := 0.0


func _ready() -> void:
	add_to_group("bouche")
	ouverture = repos
	_trouver.call_deferred()


func _trouver() -> void:
	_pieces.clear()
	var s := get_node_or_null(squelette)
	if s == null:
		return
	for n in s.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		if m.mesh:
			var i := m.find_blend_shape_by_name(cle)
			if i >= 0:
				_pieces.append([m, i])
	_appliquer()


## Garde la bouche a cette ouverture pendant « duree » secondes.
func ouvrir(valeur: float, duree: float) -> void:
	_force = clampf(valeur, 0.0, 1.0)
	_reste_force = duree


## Woinux mache pendant « duree » secondes.
func macher(duree: float) -> void:
	_reste_macher = duree


## Ouverture voulue en ce moment, avant adoucissement.
func voulue() -> float:
	if _reste_force > 0.0:
		return _force
	if _reste_macher > 0.0:
		return macher_max * absf(sin(_t * PI * cadence_macher))
	var c := repos
	var a := get_node_or_null(melange)
	var nom := String(a.current_animation) if a and "current_animation" in a else ""
	if animations.has(nom):
		c = animations[nom]
	else:
		var e := get_node_or_null(noeud_expressions)
		if e and "affichee" in e and expressions.has(e.affichee):
			c = maxf(c, expressions[e.affichee])
	var v := get_node_or_null(voix) as AudioStreamPlayer3D
	if v and v.playing and nom != "Dormir":
		c = maxf(c, lerpf(voix_min, voix_max, absf(sin(_t * PI * cadence_voix))))
	return c


func _process(delta: float) -> void:
	_t += delta
	_reste_force = maxf(0.0, _reste_force - delta)
	_reste_macher = maxf(0.0, _reste_macher - delta)
	ouverture = lerpf(ouverture, voulue(), clampf(souplesse * delta, 0.0, 1.0))
	_appliquer()


func _appliquer() -> void:
	for p in _pieces:
		var m: MeshInstance3D = p[0]
		if is_instance_valid(m):
			m.set_blend_shape_value(p[1], 1.0 - ouverture)
