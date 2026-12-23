extends OmniLight3D
## Lanterne de Woinux, obtenue au troc : elle s'allume la nuit (entre « allumage » et « extinction »).

@export var objet := "lanterne"
@export var allumage := 20.0
@export var extinction := 6.5
@export var energie := 1.6


func _process(_delta: float) -> void:
	var p := get_tree().root.get_node("Partie")
	var h: float = p.heure
	var nuit := h >= allumage or (h >= 0.0 and h < extinction)
	var sac := get_tree().get_first_node_in_group("sac")
	var a: bool = sac.utilisable(objet) if sac else p.objets.has(objet)  # rangee dans le sac : eteinte
	var cible := energie if a and nuit else 0.0
	light_energy = move_toward(light_energy, cible, energie * _delta_s())
	visible = light_energy > 0.01


func _delta_s() -> float:
	return get_process_delta_time()
