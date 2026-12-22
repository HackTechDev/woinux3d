class_name Espece
extends Resource
## Une entree du carnet de nature : un animal, une plante ou un champignon a photographier.

@export var nom := ""
## Les noeuds de la scene dont le nom commence par ceci sont de cette espece (« Papillon » :
## Papillon1, Papillon2...). Pour un MultiMesh (les fleurs), chaque touffe compte.
@export var prefixe := ""
## Courte fiche, montree dans le carnet une fois l'espece photographiee.
@export_multiline var fiche := ""
