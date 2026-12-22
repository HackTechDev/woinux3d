extends CPUParticles3D
## Nuee de lucioles du decor : des dizaines de petites lumieres qui flottent la nuit, aux saisons
## chaudes (« saisons » : printemps, ete, automne, hiver). Elles ne s'attrapent pas : celles de la
## chasse aux lucioles sont a part (jeu/chasse_lucioles.gd).

@export_range(0.0, 24.0, 0.5) var debut := 20.5
@export_range(0.0, 24.0, 0.5) var fin := 5.0
@export var saisons_actives: Array[bool] = [true, true, false, false]
@export var saisons: NodePath = ^"../../Saisons"


func _process(_delta: float) -> void:
	var h: float = Partie.heure
	var nuit := (h >= debut and h < fin) if debut <= fin else (h >= debut or h < fin)
	var s := get_node_or_null(saisons)
	var saison_ok: bool = s == null or saisons_actives[s.saison()]
	var oui := nuit and saison_ok
	if oui != emitting:
		emitting = oui
	visible = oui or emitting
