extends Node3D
## Branche ou Woinux se suspend (Joueur/Mouvements) : en sautant dessous, il l'attrape ; Q et D le
## font avancer le long, S le lache, Espace le fait sauter en avant. La branche va de son origine
## a « longueur » le long de son axe X local, a sa hauteur.

@export var longueur := 3.6


func _ready() -> void:
	add_to_group("branches")


func debut() -> Vector3:
	return global_position


func fin() -> Vector3:
	return global_transform * Vector3(longueur, 0, 0)


## Fraction (0..1) du point de la branche le plus proche de p, et ce point.
func projeter(p: Vector3) -> float:
	var a := debut()
	var ab := fin() - a
	return clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)


func point(t: float) -> Vector3:
	return debut().lerp(fin(), t)
