extends Node
## Pelage de Woinux : il devient plus sombre et brillant quand il est mouille (pluie, eau de la
## mare ou du ruisseau), puis seche peu a peu, plus vite au soleil. Les materiaux du pelage sont
## copies au lancement (les fichiers de personnage/materiaux/ ne changent pas).

@export var woinux: NodePath = ^"../Woinux"
@export var patauger: NodePath = ^"../Patauger"
@export var meteo: NodePath = ^"../../Meteo"
@export var ciel: NodePath = ^"../../Ciel"
@export var scene: NodePath = ^"../.."
## Materiaux du pelage, par nom de ressource (resource_name).
@export var materiaux: PackedStringArray = ["Pelage", "Ventre", "Queue"]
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
			if mat == null or not materiaux.has(mat.resource_name):
				continue
			if not _copies.has(mat.resource_name):
				var c := mat.duplicate() as StandardMaterial3D
				_copies[mat.resource_name] = [c, mat.albedo_color, mat.roughness]
			m.set_surface_override_material(s, _copies[mat.resource_name][0])
	_appliquer()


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
		mat.albedo_color = Color(c.r * (1.0 - assombri * k), c.g * (1.0 - assombri * k), c.b * (1.0 - assombri * k), c.a)
		mat.roughness = lerpf(d[2], rugosite_mouillee, k)
