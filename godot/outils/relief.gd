class_name Relief
extends RefCounted
## Hauteur du sol de la clairiere, lue dans la forme de collision du relief (HeightMapShape3D,
## un point par metre, centree sur l'origine). Sert aux outils qui posent des objets au sol.

var forme: HeightMapShape3D


func _init(clairiere: Node) -> void:
	forme = (clairiere.get_node("Sol/Collision/Relief") as CollisionShape3D).shape


func hauteur(x: float, z: float) -> float:
	var w := forme.map_width
	var d := forme.map_depth
	var u := clampf(x + (w - 1) / 2.0, 0.0, w - 1.001)
	var v := clampf(z + (d - 1) / 2.0, 0.0, d - 1.001)
	var i := int(u)
	var j := int(v)
	var fu := u - i
	var fv := v - j
	var m := forme.map_data
	var a := lerpf(m[j * w + i], m[j * w + i + 1], fu)
	var b := lerpf(m[(j + 1) * w + i], m[(j + 1) * w + i + 1], fu)
	return lerpf(a, b, fv)
