extends Node
## Pelage de Woinux : sa couleur (et celles du groin et des defenses), choisie dans la garde-robe
## parmi les palettes ci-dessous (Partie.couleurs) ; il devient plus sombre et brillant quand il
## est mouille (pluie, eau de la mare ou du ruisseau), puis seche peu a peu, plus vite au soleil.
## Les materiaux sont copies au lancement (les fichiers de personnage/materiaux/ ne changent pas).

@export var woinux: NodePath = ^"../Woinux"
@export var patauger: NodePath = ^"../Patauger"
@export var meteo: NodePath = ^"../../Meteo"
@export var ciel: NodePath = ^"../../Ciel"
@export var scene: NodePath = ^"../.."
## Materiaux du pelage qui se mouillent, par nom de ressource (resource_name).
@export var materiaux: PackedStringArray = ["Pelage", "Ventre", "Queue"]
@export_group("Couleurs")
## Palettes de la garde-robe : nom -> couleur. La premiere est celle d'origine.
@export var couleurs_pelage: Dictionary[String, Color] = {
	"Brun": Color(0.478, 0.325, 0.2),
	"Roux": Color(0.62, 0.3, 0.12),
	"Sanglier noir": Color(0.2, 0.16, 0.13),
	"Gris cendré": Color(0.45, 0.43, 0.41),
	"Blond": Color(0.78, 0.62, 0.38),
}
@export var couleurs_groin: Dictionary[String, Color] = {
	"Or": Color(0.604, 0.478, 0.208),
	"Rose": Color(0.85, 0.52, 0.55),
	"Brun": Color(0.36, 0.24, 0.16),
	"Gris": Color(0.5, 0.5, 0.52),
}
@export var couleurs_defenses: Dictionary[String, Color] = {
	"Ivoire": Color(0.725, 0.675, 0.627),
	"Blanc": Color(0.95, 0.95, 0.93),
	"Or": Color(0.85, 0.68, 0.25),
}
## Materiaux teints par chaque palette (le premier donne la reference ; les autres gardent leur
## ecart de teinte avec lui).
@export var teints: Dictionary[String, PackedStringArray] = {
	"pelage": ["Pelage", "Queue"],
	"groin": ["Groin", "Groin_bord"],
	"defenses": ["Defenses"],
}
@export_group("Mouille")
## Assombrissement et rugosite quand il est trempe.
@export_range(0.0, 1.0) var assombri := 0.33
@export var rugosite_mouillee := 0.12
## Secondes de pluie pour etre trempe, et pour secher a l'ombre ou au soleil.
@export var duree_pluie := 25.0
@export var sechage_ombre := 90.0
@export var sechage_soleil := 35.0
## Une ebrouee enleve cette part de l'eau.
@export_range(0.0, 1.0) var ebrouement := 0.35

## Mouillure du pelage, de 0 (sec) a 1 (trempe).
var mouille := 0.0
## Copies des materiaux : nom -> [copie, couleur d'origine, rugosite d'origine].
var _copies := {}
var _ebrouait := false


func _ready() -> void:
	_copier.call_deferred()
	_partie().change.connect(_teindre)


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


## Palette d'une partie du corps (pelage, groin, defenses).
func palette(partie_corps: String) -> Dictionary:
	match partie_corps:
		"pelage":
			return couleurs_pelage
		"groin":
			return couleurs_groin
		"defenses":
			return couleurs_defenses
	return {}


## Nom de la couleur portee pour une partie du corps (la premiere de la palette par defaut).
func couleur_choisie(partie_corps: String) -> String:
	var p := palette(partie_corps)
	var n: String = _partie().couleurs.get(partie_corps, "")
	return n if p.has(n) else (p.keys()[0] if p.size() else "")


func _teindre() -> void:
	for partie_corps in teints:
		var p := palette(partie_corps)
		var noms: PackedStringArray = teints[partie_corps]
		if p.is_empty() or noms.is_empty() or not _copies.has(noms[0]):
			continue
		var ref: Color = _copies[noms[0]][3]
		var c: Color = p[couleur_choisie(partie_corps)]
		for nom in noms:
			if _copies.has(nom):
				var o: Color = _copies[nom][3]
				_copies[nom][1] = Color(c.r * o.r / maxf(ref.r, 0.01), c.g * o.g / maxf(ref.g, 0.01), c.b * o.b / maxf(ref.b, 0.01), o.a)
	_appliquer()


func _copier() -> void:
	var w := get_node_or_null(woinux)
	if w == null:
		return
	for mi in w.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for s in m.mesh.get_surface_count():
			var mat := m.get_active_material(s) as StandardMaterial3D
			if mat == null or not (materiaux.has(mat.resource_name) or _teint(mat.resource_name)):
				continue
			if not _copies.has(mat.resource_name):
				var c := mat.duplicate() as StandardMaterial3D
				_copies[mat.resource_name] = [c, mat.albedo_color, mat.roughness, mat.albedo_color]
			m.set_surface_override_material(s, _copies[mat.resource_name][0])
	_teindre()


func _teint(nom: String) -> bool:
	for k in teints:
		if (teints[k] as PackedStringArray).has(nom):
			return true
	return false


## Copie du materiau « nom » (pour d'autres noeuds, comme la couleur du pelage), ou null.
func materiau(nom: String) -> StandardMaterial3D:
	return _copies[nom][0] if _copies.has(nom) else null


## Couleur d'origine du materiau « nom » ; change_couleur la remplace (garde la mouillure).
func couleur(nom: String) -> Color:
	return _copies[nom][1] if _copies.has(nom) else Color.WHITE


func change_couleur(nom: String, c: Color) -> void:
	if _copies.has(nom):
		_copies[nom][1] = c
		_appliquer()


func _process(delta: float) -> void:
	var m := get_node_or_null(meteo)
	var p := get_node_or_null(patauger)
	var c := get_node_or_null(ciel)
	var sc := get_node_or_null(scene)
	var abrite: bool = c != null and "obscurite" in c and c.obscurite > 0.5  # dans la grotte
	if m and m.temps == 1 and not abrite:
		mouille = minf(1.0, mouille + delta / maxf(duree_pluie, 0.01))
	else:
		var soleil: float = c.jour * c.attenuation if c and "jour" in c else 0.0
		mouille = maxf(0.0, mouille - delta / maxf(lerpf(sechage_ombre, sechage_soleil, soleil), 0.01))
	if p and "mouille" in p:
		mouille = maxf(mouille, p.mouille)
	var e: bool = sc != null and "geste" in sc and sc.geste == "Ebrouer"
	if e and not _ebrouait:
		mouille *= 1.0 - ebrouement
	_ebrouait = e
	_appliquer()


func _appliquer() -> void:
	var k := smoothstep(0.0, 1.0, mouille)
	for nom in _copies:
		var d: Array = _copies[nom]
		var mat: StandardMaterial3D = d[0]
		var c: Color = d[1]
		if not materiaux.has(nom):  # groin, defenses : seulement la couleur
			mat.albedo_color = c
			continue
		mat.albedo_color = Color(c.r * (1.0 - assombri * k), c.g * (1.0 - assombri * k), c.b * (1.0 - assombri * k), c.a)
		mat.roughness = lerpf(d[2], rugosite_mouillee, k)
