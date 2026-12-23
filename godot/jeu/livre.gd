class_name Livre
extends Resource
## Livre de la librairie de Tux (jeu/librairie.gd) : on l'emprunte librement ; le lire la premiere
## fois donne une copie de sa carte (copier ne prive personne).

@export var titre := ""
@export_multiline var texte := ""
@export var carte: CarteInfo
@export var couleur := Color(0.6, 0.3, 0.2)
