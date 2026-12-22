extends Node3D
## Feu de camp : avec E (son Interaction), Woinux s'assoit et ouvre le menu de la cuisine
## (« menu », interface/cuisine.tscn) pour preparer les « recettes » avec ce qu'il a ramasse.
## Les flammes (enfants Flammes/*) dansent et la lumiere (enfant Lumiere) vacille.

@export var recettes: Array[Recette] = []
@export var menu: NodePath
@export var vacillement := 0.35

var _t := 0.0
var _energie := 1.0
@onready var _lumiere := get_node_or_null("Lumiere") as OmniLight3D


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): ouvrir())
	if _lumiere:
		_energie = _lumiere.light_energy


func ouvrir() -> void:
	var m := get_node_or_null(menu)
	if m and m.has_method("ouvrir"):
		var offres: Array[Offre] = []
		offres.assign(recettes)
		m.ouvrir(offres)


func _process(delta: float) -> void:
	_t += delta
	if _lumiere:
		_lumiere.light_energy = _energie * (1.0 - vacillement * (0.5 + 0.5 * sin(_t * 13.0) * sin(_t * 7.3 + 1.0)))
	var f := get_node_or_null("Flammes")
	if f:
		for i in f.get_child_count():
			var c := f.get_child(i) as Node3D
			var k := 1.0 + 0.18 * sin(_t * (9.0 + i * 2.3) + i)
			c.scale = Vector3(1.0 / sqrt(k), k, 1.0 / sqrt(k))
