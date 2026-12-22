extends OmniLight3D
## Lumiere qui s'allume la nuit (entre « allumage » et « extinction », heure de la partie).

@export var allumage := 19.5
@export var extinction := 6.5
@export var energie := 1.4
## Materiau qui luit avec la lumiere (sa couleur d'emission suit l'allumage) ; vide : aucun.
@export var materiau: StandardMaterial3D


func _process(delta: float) -> void:
	var h: float = get_tree().root.get_node("Partie").heure
	var nuit := h >= allumage or (h >= 0.0 and h < extinction)
	light_energy = move_toward(light_energy, energie if nuit else 0.0, energie * delta)
	visible = light_energy > 0.01
	if materiau:
		materiau.emission_energy_multiplier = light_energy / maxf(energie, 0.01) * 2.0
