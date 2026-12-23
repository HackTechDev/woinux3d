extends Node
## Saisons : elles changent tous les « jours_par_saison » jours de jeu (comptes par l'horloge Journee). Elles
## reglent des parametres globaux des shaders : chenes roux a l'automne et nus l'hiver (materiau
## decor/materiaux/feuillage_caduc.tres), herbe plus ou moins verte, fleurs plus ou moins
## nombreuses. Le jour et la saison sont gardes dans Partie (et dans la sauvegarde).

enum Saison { PRINTEMPS, ETE, AUTOMNE, HIVER }
const NOMS := ["printemps", "été", "automne", "hiver"]  # traduire
const ANNONCES := ["C'est le printemps !", "C'est l'été !", "C'est l'automne !", "C'est l'hiver !"]

## Emis quand le temps qui passe change la saison (pas en la choisissant).
signal changee(ancienne: int, nouvelle: int)

## Saison d'une nouvelle partie.
@export var saison_depart := Saison.ETE
@export var jours_par_saison := 2
## Heures de jeu pour passer d'une saison a l'autre (fondu).
@export var transition := 6.0
## Teinte de l'herbe et part des fleurs ouvertes, par saison (printemps, ete, automne, hiver).
@export var teintes_herbe: Array[Color] = [Color(0.95, 1.08, 0.85), Color(1, 1, 1), Color(1.2, 0.95, 0.6), Color(0.85, 0.82, 0.7)]
@export var floraison := PackedFloat32Array([1.0, 0.75, 0.25, 0.0])
## Meteo, et neige mise quand l'hiver arrive (retiree au printemps).
@export var meteo: NodePath = ^"../Meteo"
@export var neige_en_hiver := true

var _heure := -1.0
var _saison := -1
## Saison montree sans toucher au jour (menu vivant, jeu/menu_vivant.gd) ; -1 : celle du jour.
var apercu := -1
var _melange := 0.0  # 0 : saison precedente, 1 : saison en cours


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func saison() -> int:
	if apercu >= 0:
		return apercu
	var p := _partie()
	if p.jour < 0:
		return saison_depart
	return (saison_depart + p.jour / maxi(jours_par_saison, 1)) % 4


func nom() -> String:
	return NOMS[saison()]


## Montre la saison s sans changer le jour (-1 : revient a celle du jour), sans annonce ni signal.
func apercevoir(s: int) -> void:
	apercu = s
	_melange = 1.0
	_saison = saison()
	_appliquer()


## Passe directement a la saison s (pour les essais, ou depuis un autre noeud).
func choisir(s: int) -> void:
	var p := _partie()
	var d := ((s - saison_depart) % 4 + 4) % 4
	p.jour = d * maxi(jours_par_saison, 1)
	_melange = 1.0
	_saison = saison()
	_appliquer()


func _ready() -> void:
	if _partie().jour < 0:
		_partie().jour = 0
	_melange = 1.0
	_saison = saison()
	_appliquer()


func _process(delta: float) -> void:
	var p := _partie()
	if p.jour < 0:  # nouvelle partie
		p.jour = 0
		_melange = 1.0
		_saison = saison()
	if p.heure >= 0.0:
		if saison() != _saison:  # le jour (compte par Journee) a fait changer la saison
			var avant := _saison
			_saison = saison()
			changee.emit(avant, _saison)
			_melange = 0.0
			p.annoncer(tr(ANNONCES[saison()]))
			var m := get_node_or_null(meteo)
			if neige_en_hiver and saison() == Saison.HIVER and m and m.has_method("_changer"):
				m._changer(3, false)
			elif neige_en_hiver and saison() == Saison.PRINTEMPS and m and m.temps == 3:
				m._changer(0, false)  # la neige fond au printemps
		var dh := wrapf(p.heure - _heure, -12.0, 12.0) if _heure >= 0.0 else 0.0
		_heure = p.heure
		if _melange < 1.0:
			_melange = minf(1.0, _melange + maxf(dh, 0.0) / maxf(transition, 0.01) + delta * 0.002)
	_appliquer()


func _valeurs(s: int) -> Array:
	return [1.0 if s == Saison.PRINTEMPS else 0.0, 1.0 if s == Saison.AUTOMNE else 0.0, 1.0 if s == Saison.HIVER else 0.0]


func _appliquer() -> void:
	var s := saison()
	var a := (s + 3) % 4
	var k := _melange
	var va := _valeurs(a)
	var vs := _valeurs(s)
	# l'automne roussit d'abord, puis les feuilles tombent pendant l'hiver
	RenderingServer.global_shader_parameter_set("printemps", lerpf(va[0], vs[0], k))
	RenderingServer.global_shader_parameter_set("automne", maxf(lerpf(va[1], vs[1], k), vs[2]))
	RenderingServer.global_shader_parameter_set("hiver", lerpf(va[2], vs[2], k))
	var t: Color = teintes_herbe[a].lerp(teintes_herbe[s], k)
	RenderingServer.global_shader_parameter_set("teinte_herbe", Vector3(t.r, t.g, t.b))
	RenderingServer.global_shader_parameter_set("floraison", lerpf(floraison[a], floraison[s], k))
