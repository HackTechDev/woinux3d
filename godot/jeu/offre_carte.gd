class_name OffreCarte
extends Offre
## Offre du troc qui donne une carte a collectionner pas encore possedee (de la serie choisie, ou
## de toutes). Elle reste proposee tant qu'il reste des cartes a gagner.

@export_enum("toutes", "logiciels", "distributions", "histoire", "commandes") var serie := "toutes"


func _collection(arbre: SceneTree) -> Node:
	return arbre.get_first_node_in_group("cartes")


func epuisee(arbre: SceneTree) -> bool:
	var c := _collection(arbre)
	return c == null or c.au_hasard(serie) == null


func donner(arbre: SceneTree) -> void:
	var c := _collection(arbre)
	if c:
		c.donner(c.au_hasard(serie))
