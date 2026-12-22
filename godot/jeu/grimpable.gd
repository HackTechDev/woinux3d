class_name Grimpable
extends Interaction
## Prise d'escalade, au pied d'un rocher ou d'une souche : avec E, Woinux grimpe jusqu'au
## « sommet » (un Marker3D, en haut, la ou il se retrouve debout). Le noeud du groupe « escalade »
## (Joueur/Escalade, jeu/escalade.gd) mene la grimpe.

@export var sommet: NodePath = ^"../Sommet"


func _init() -> void:
	animation = "Repos"
	invite = "grimper"


func declencher(j: Node3D) -> void:
	super(j)
	var e := get_tree().get_first_node_in_group("escalade")
	var s := get_node_or_null(sommet) as Node3D
	if e and s:
		e.grimper(s.global_position)
