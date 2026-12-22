class_name Fanion
extends Area3D
## Fanion du parcours chronometre : Woinux le franchit en passant a cote. Le prochain a franchir
## est vif et surmonte d'un rayon ; les autres sont pales.

signal franchi(fanion: Fanion)

@export var couleur_attente := Color(0.55, 0.55, 0.6)
@export var couleur_prochain := Color(1.0, 0.55, 0.1)
@export var couleur_franchi := Color(0.3, 0.75, 0.35)

var _mat: StandardMaterial3D


func _ready() -> void:
	body_entered.connect(func(c): if c is CharacterBody3D: franchi.emit(self))
	var d := get_node_or_null("Drapeau") as MeshInstance3D
	if d and d.mesh:
		_mat = (d.mesh.material as StandardMaterial3D).duplicate()
		d.material_override = _mat
	marquer(0)


## 0 : en attente, 1 : prochain, 2 : franchi.
func marquer(etat: int) -> void:
	if _mat:
		_mat.albedo_color = [couleur_attente, couleur_prochain, couleur_franchi][etat]
	var r := get_node_or_null("Rayon") as Node3D
	if r:
		r.visible = etat == 1
