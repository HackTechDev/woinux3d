class_name Demande
extends Resource
## Petite demande d'un habitant du village : il demande « nombre » « objet » (gland, chataigne,
## truffe) et donne une recompense quand Woinux les lui apporte.

## Ce qu'il dit pour demander, puis pour remercier.
@export_multiline var texte := ""
@export_multiline var merci := ""
@export_enum("gland", "chataigne", "truffe") var objet := "gland"
@export var nombre := 3
@export_enum("gland", "chataigne", "truffe") var recompense := "truffe"
@export var recompense_nombre := 1
## Pour un mod (jeu/mods.gd) : l'habitant qui demande (son nom ; vide : Gaston).
@export var habitant := ""
