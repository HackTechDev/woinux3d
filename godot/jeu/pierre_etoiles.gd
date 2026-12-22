extends Node3D
## Pierre plate pour regarder les etoiles : la nuit (de « debut » a « fin »), E (Interaction)
## allonge Woinux et ouvre le ciel etoile (noeud du groupe « ciel_etoile », jeu/ciel_etoile.gd).

@export_range(0.0, 24.0, 0.5) var debut := 21.0
@export_range(0.0, 24.0, 0.5) var fin := 5.0


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): regarder())


func regarder() -> void:
	var h: float = Partie.heure
	var nuit := (h >= debut and h < fin) if debut <= fin else (h >= debut or h < fin)
	if not nuit:
		Partie.annoncer(tr("Les étoiles ne se montrent que la nuit, après %d h.") % int(debut))
		return
	var c := get_tree().get_first_node_in_group("ciel_etoile")
	if c:
		c.ouvrir()
