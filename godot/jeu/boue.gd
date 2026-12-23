extends Node
## Boue sur le pelage de Woinux : elle s'accumule quand il se roule dans une bauge (Interaction du
## groupe « bauge »), puis s'en va dans l'eau (noeud Patauger), sous la pluie (Meteo), et un peu
## en s'ebrouant. Elle est dessinee par un materiau en surimpression (shaders/boue_pelage.gdshader)
## pose sur les maillages de Woinux, sauf ceux dont le nom commence par un des « propres ».

@export var scene: Node
@export var woinux: Node3D
@export var patauger: Node
@export var meteo: Node
@export var surimpression: ShaderMaterial
## Maillages jamais salis (yeux, paupieres...), par debut de nom.
@export var propres: PackedStringArray = ["Oeil", "Pupille", "Reflet", "Paupiere", "Arcade", "Narine", "Defense"]
## Secondes de roulade pour etre couvert de boue.
@export var duree_bain := 3.0
## Boue enlevee par seconde : dans l'eau, sous la pluie.
@export var lavage_eau := 0.5
@export var lavage_pluie := 0.04
## Boue enlevee par un ebrouement.
@export var ebrouement := 0.15

var quantite := 0.0:
	set(q):
		quantite = clampf(q, 0.0, 1.0)
		if surimpression:
			surimpression.set_shader_parameter("quantite", quantite)
var _ebrouait := false


func _ready() -> void:
	if woinux and surimpression:
		_poser(woinux)
	quantite = quantite


func _poser(n: Node) -> void:
	for c in n.get_children():
		if c is MeshInstance3D and not Array(propres).any(func(p): return String(c.name).begins_with(p)):
			c.material_overlay = surimpression
		_poser(c)


func _process(delta: float) -> void:
	if scene == null:
		return
	var z: Node = scene.zone
	if z and z.is_in_group("bauge") and scene.anim.current_animation == z.animation:
		quantite += delta / maxf(duree_bain, 0.01)
	if patauger and patauger.dans:
		quantite -= lavage_eau * delta
	var sac := get_tree().get_first_node_in_group("sac")
	if meteo and meteo.temps == 1 and not (sac and sac.abrite()):  # sous le parapluie, il reste sale
		quantite -= lavage_pluie * delta
	var e: bool = scene.geste == "Ebrouer"
	if e and not _ebrouait:
		quantite -= ebrouement
	_ebrouait = e
