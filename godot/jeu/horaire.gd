class_name Horaire
extends Resource
## Un moment de la journee d'un habitant du village (jeu/habitant.gd) : de « debut » a « fin »
## (en heures ; fin < debut passe minuit), il se tient au repere « lieu » (enfant de Habitants/Lieux).

@export_range(0.0, 24.0, 0.25) var debut := 8.0
@export_range(0.0, 24.0, 0.25) var fin := 12.0
## Nom du repere (Marker3D) sous Habitants/Lieux.
@export var lieu := ""
## Ce qu'il fait la (« pétrit son pain »), dit quand Woinux lui parle.
@export var activite := ""
## Il est chez lui (on ne le voit plus, on ne peut plus lui parler).
@export var chez_lui := false


func maintenant(h: float) -> bool:
	return (h >= debut and h < fin) if debut <= fin else (h >= debut or h < fin)
