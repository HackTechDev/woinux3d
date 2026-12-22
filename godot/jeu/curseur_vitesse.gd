extends VBoxContainer
## Petit curseur sur le bord droit de l'ecran pour regler la vitesse de marche de Woinux,
## entre la premiere et la derniere des « allures » du noeud Scene. Il suit aussi les touches
## vitesse_plus et vitesse_moins. Il ne prend pas le clavier : les fleches restent a la camera.

@export var scene: NodePath = ^"../.."
@export var curseur: Range
@export var valeur: Label
## Texte sous le curseur ; %s est le nom de l'allure la plus proche (noms_allures du noeud Scene).
@export var format := "%s"

var _scene: Node


func _ready() -> void:
	_scene = get_node_or_null(scene)
	if _scene == null or curseur == null:
		return
	var a: PackedFloat32Array = _scene.allures
	if a.size():
		curseur.min_value = a[0]
		curseur.max_value = a[a.size() - 1]
	_scene.vitesse_changee.connect(_montrer)
	curseur.value_changed.connect(func(v: float): _scene.regler_vitesse(v))
	_montrer(_scene.vitesse)


func _montrer(v: float) -> void:
	curseur.set_value_no_signal(v)
	if valeur:
		valeur.text = tr(format) % tr(_scene.nom_vitesse(v))
	curseur.tooltip_text = tr("%s m/s (touches A et W)") % String.num(v, 2).replace(".", tr(","))
