class_name ZoneEau
extends Area3D
## Eau ou Woinux peut patauger (mare, ruisseau) : la forme de collision donne son etendue.
## Le noeud Joueur/Patauger la remarque quand Woinux y entre (groupe « eau »).

## Surface de l'eau (sa hauteur sert aux eclaboussures) ; sans elle, l'eau est juste au-dessus du sol.
@export var surface: Node3D
## Hauteur de l'eau au-dessus du sol, quand il n'y a pas de « surface ».
@export var au_dessus_du_sol := 0.06
## Materiau de l'eau qui sait faire des rides (parametres ondes_centre et ondes_age), ou rien.
@export var rides: ShaderMaterial


func _ready() -> void:
	add_to_group("eau")
	monitorable = false


## Hauteur de la surface de l'eau au-dessus d'un point du fond.
func niveau(fond: Vector3) -> float:
	return surface.global_position.y if surface else fond.y + au_dessus_du_sol
