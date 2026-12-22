extends Node3D
## Objet qui n'apparait qu'une fois obtenu au troc (Partie.objets contient « objet »).

@export var objet := ""


func _ready() -> void:
	var p := get_tree().root.get_node("Partie")
	p.change.connect(_montrer)
	_montrer()


func _montrer() -> void:
	visible = get_tree().root.get_node("Partie").objets.has(objet)
	process_mode = Node.PROCESS_MODE_INHERIT if visible else Node.PROCESS_MODE_DISABLED
