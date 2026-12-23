class_name TextePanneau
extends Resource
## Panneau d'information ecrit par un membre (jeu/mods.gd) : il est plante dans la foret a
## « position » (la hauteur est trouvee toute seule), tourne de « lacet » degres, et compte
## avec les autres panneaux du noeud PanneauxInfo.

@export var titre := ""
@export_multiline var texte := ""
@export var position := Vector3.ZERO
@export var lacet := 0.0
