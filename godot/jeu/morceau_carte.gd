class_name MorceauCarte
extends Marker3D
## Morceau de la carte au tresor (enfant de ChasseTresor) : il est enterre ici, et l'enigme dit ou.
## Fouiller (F) a moins de « rayon » le deterre.

@export_multiline var enigme := ""
@export var rayon := 2.5
