extends Node3D
## Piste de luge : une butte avec sa plateforme (on y grimpe par l'arriere, prise d'escalade) et sa
## pente, verte l'ete et enneigee l'hiver (« materiau »). En haut, E (Interaction Depart) lance la
## luge (noeud du groupe « luge ») vers le bas de la pente, l'hiver seulement. La course chronometree
## (enfant Course, jeu/course.gd, avec son fantome) part du fanion Depart.

@export var saisons: NodePath = ^"../Saisons"
## Materiau du sol de la butte, et ses couleurs.
@export var materiau: StandardMaterial3D
@export var couleur_neige := Color(0.93, 0.95, 1.0)
@export var couleur_herbe := Color(0.33, 0.5, 0.2)
## Direction de la descente, dans le repere de la piste.
@export var descente := Vector3(1, 0, 0)

var _hiver := -1


func _ready() -> void:
	var d := get_node_or_null("Depart")
	if d:
		d.declenchee.connect(func(_j): partir())


func hiver() -> bool:
	var s := get_node_or_null(saisons)
	return s != null and s.saison() == 3


func partir() -> void:
	if not hiver():
		get_tree().root.get_node("Partie").annoncer(tr("La piste de luge attend la neige de l'hiver."))
		return
	var l := get_tree().get_first_node_in_group("luge")
	if l:
		l.partir(global_basis * descente)


func _process(_delta: float) -> void:
	var h := 1 if hiver() else 0
	if h != _hiver and materiau:
		_hiver = h
		materiau.albedo_color = couleur_neige if h else couleur_herbe
		materiau.roughness = 0.6 if h else 1.0
