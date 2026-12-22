class_name Prise
extends Resource
## Un poisson a pecher (jeu/peche/*.tres) : son espece au carnet de nature, ou on le trouve,
## combien il est courant et combien il est difficile a ferrer.

@export var espece: Espece
## Coins de peche ou il mord (CoinPeche.lieu : « mare », « ruisseau »...).
@export var lieux: PackedStringArray = ["mare"]
## Chance relative de mordre, face aux autres poissons du meme coin.
@export var frequence := 1.0
## 0 : facile (grande zone, curseur lent), 1 : tres difficile.
@export_range(0.0, 1.0) var difficulte := 0.3
## Taille, en centimetres, au hasard entre les deux.
@export var taille_min := 10.0
@export var taille_max := 25.0
