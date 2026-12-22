extends Node3D
## Etal du troc, au village : avec E (son Interaction), Woinux ouvre le menu du troc et echange
## glands, chataignes et truffes contre les « offres » de l'etal.

@export var offres: Array[Offre] = []
## Menu du troc (interface/troc.tscn).
@export var menu: NodePath
## Titre du menu a son ouverture (vide : celui du menu).
@export var titre := ""


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): _ouvrir())


func _ouvrir() -> void:
	var m := get_node_or_null(menu)
	if m and m.has_method("ouvrir"):
		m.ouvrir(offres, titre)
