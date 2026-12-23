class_name Amitie
extends Resource
## Un palier d'amitie avec un habitant (jeu/habitant.gd, liste « amities ») : atteint ce niveau,
## l'habitant confie ce dialogue, offre ce cadeau et ajoute un chapitre de son histoire au journal.

@export_range(1, 4) var niveau := 1
@export_multiline var texte := ""
@export_enum("gland", "chataigne", "truffe", "piece") var cadeau := "truffe"
@export var cadeau_nombre := 1
## Chapitre de son histoire, ajoute au journal.
@export var titre := ""
@export_multiline var detail := ""
