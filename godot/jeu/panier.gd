extends Label
## Compteur du panier, en haut a droite : se met a jour quand Woinux ramasse quelque chose.

## Les pieces (commandes du village) n'apparaissent qu'une fois gagnees.
const PIECE := &"piece"

## Sortes montrees, dans l'ordre.
@export var sortes: PackedStringArray = ["gland", "chataigne", "truffe", "piece"]


func _ready() -> void:
	Partie.change.connect(_maj)
	_maj()


func _maj() -> void:
	var t := ""
	for s in sortes:
		var n: int = Partie.panier.get(s, 0)
		if s == PIECE and n == 0:
			continue  # les pieces n'apparaissent qu'une fois gagnees
		t += "%d %s   " % [n, Partie.nom(s, n)]
	var avant := text
	text = t.strip_edges()
	if avant != "" and avant != text:  # petit sursaut a chaque prise
		pivot_offset = size / 2.0
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2.ONE * 1.15, 0.1)
		tw.tween_property(self, "scale", Vector2.ONE, 0.2)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():  # langue changee
		_maj()
