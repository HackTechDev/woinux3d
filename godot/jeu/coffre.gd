extends Node3D
## Coffre au tresor : son couvercle (enfant « Couvercle ») s'ouvre et se referme en douceur.

@export var angle_ouvert := -110.0
var ouvert := false


func ouvrir() -> void:
	ouvert = true
	_bouger()


func fermer() -> void:
	ouvert = false
	_bouger()


func _bouger() -> void:
	var c := get_node_or_null("Couvercle") as Node3D
	if c:
		create_tween().tween_property(c, "rotation_degrees:x", angle_ouvert if ouvert else 0.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
