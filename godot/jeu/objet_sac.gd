class_name ObjetSac
extends Resource
## Objet du sac de Woinux (jeu/sac.gd) : il le sort tout seul quand il en a besoin (« quand »),
## s'il l'a (Partie.objets contient « id ») et qu'il ne l'a pas range dans le sac.

@export var id := ""
@export var nom := ""
@export_multiline var texte := ""
## nuit : de « debut » a « fin » (heures) ; pluie : sous la pluie ; peche : en pechant.
@export_enum("nuit", "pluie", "peche") var quand := "nuit"
@export var debut := 20.0
@export var fin := 6.5
## Modele tenu en main, accroche a l'os « os » du squelette et decale de « position » ; il reste
## droit et tourne comme Woinux, incline de « rotation_degres » (axes de Woinux, qui regarde +Z).
@export var modele: PackedScene
@export var os := "main_D"
@export var position := Vector3.ZERO
@export var rotation_degres := Vector3.ZERO
## Ou l'obtenir, montre dans le sac tant qu'il ne l'a pas.
@export var detail := ""
