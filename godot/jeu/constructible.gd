class_name Constructible
extends Resource
## Un objet a poser dans la clairiere (jeu/constructions/*.tres), une fois obtenu au troc.

@export var nom := ""
## Objet du troc qu'il faut avoir (Partie.objets) ; vide : toujours disponible.
@export var objet := ""
@export var scene: PackedScene
## Nombre d'exemplaires qu'on peut poser ; au-dela, poser deplace le plus ancien.
@export var nombre_max := 1
## Distance devant Woinux ou l'objet se pose.
@export var distance := 2.2
