extends Node3D
## Chauves-souris : « nombre » chauves-souris (modele « modele ») volettent en zigzags rapides
## autour de ce noeud, au crepuscule et la nuit (de « debut » a « fin »).

@export var modele: PackedScene = preload("res://jeu/animaux/chauve_souris.tscn")
@export var nombre := 5
@export_range(0.0, 24.0, 0.5) var debut := 19.5
@export_range(0.0, 24.0, 0.5) var fin := 5.5
@export var rayon := 5.0
## Hauteur de vol au-dessus de ce noeud (minimum, maximum).
@export var hauteur_min := 2.5
@export var hauteur_max := 5.5
@export var vitesse := 1.0

var _t := 0.0
var _phases: Array[Vector3] = []


func _ready() -> void:
	for i in nombre:
		var c := modele.instantiate() as Node3D
		c.name = "ChauveSouris%d" % (i + 1)
		add_child(c)
		_phases.append(Vector3(randf() * TAU, randf_range(0.7, 1.3), randf_range(0.6, 1.0)))


func dehors() -> bool:
	var h: float = Partie.heure
	return (h >= debut and h < fin) if debut <= fin else (h >= debut or h < fin)


func _process(delta: float) -> void:
	visible = dehors()
	if not visible:
		return
	_t += delta * vitesse
	var i := 0
	for n in get_children():
		if not n is Node3D or i >= _phases.size():
			continue
		var c := n as Node3D
		var p := _phases[i]
		var t := _t * p.y + p.x
		var avant := c.position
		# trajectoire en huit, avec des crochets brusques
		c.position = Vector3(sin(t) * rayon * p.z + sin(t * 3.7) * 0.6, lerpf(hauteur_min, hauteur_max, 0.5 + 0.5 * sin(t * 1.3 + p.x)), sin(t * 2.0) * rayon * 0.6 + cos(t * 4.3) * 0.5)
		var d := c.position - avant
		if d.length() > 0.0001:
			c.rotation.y = atan2(d.x, d.z)
		var battement := sin(_t * 28.0 + p.x * 5.0) * 0.9
		var g := c.get_node_or_null("AileG") as Node3D
		var dr := c.get_node_or_null("AileD") as Node3D
		if g:
			g.rotation.z = battement
		if dr:
			dr.rotation.z = -battement
		i += 1
