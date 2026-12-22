class_name Recette
extends Offre
## Une recette du feu de camp (jeu/recettes/*.tres) : comme une offre du troc, elle coute des
## glands, chataignes et truffes du panier, mais elle se mange tout de suite et donne des bonus
## pour un temps (noeud Bonus, jeu/bonus.gd).

## Bonus donnes (noms connus du noeud Bonus : « course », « saut », « nuit »...).
@export var bonus: PackedStringArray = []
## Duree des bonus, en secondes.
@export var duree := 120.0
## Forces rendues (endurance, fraction de la jauge).
@export_range(0.0, 1.0) var energie := 0.3
