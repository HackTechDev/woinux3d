extends CanvasLayer
## Gouttes de pluie sur l'objectif (shaders/gouttes.gdshader) : elles apparaissent quand il pleut
## et sechent doucement ensuite. Cachees hors de la pluie (rien a calculer).

@export var meteo: NodePath = ^"../Meteo"
@export var apparition := 6.0
@export var sechage := 10.0
@export var maximum := 0.75

var intensite := 0.0


func _process(delta: float) -> void:
	var m := get_node_or_null(meteo)
	var pleut: bool = m != null and m.temps == 1  # Temps.PLUIE
	var cible := maximum if pleut else 0.0
	intensite = move_toward(intensite, cible, delta / (apparition if pleut else sechage))
	var e := get_node_or_null("Ecran") as ColorRect
	if e:
		e.visible = intensite > 0.005
		(e.material as ShaderMaterial).set_shader_parameter("intensite", intensite)
