extends Node3D
## Panneau d'information le long d'un sentier : son titre est ecrit dessus ; avec E (Interaction
## « Lire »), Woinux lit les deux phrases qui expliquent la notion. Ses freres sont les enfants du
## noeud PanneauxInfo (jeu/panneaux_info.gd), qui donne une carte quand tous sont lus.

@export var titre := "Open source"
@export_multiline var texte := ""
@export var poser := true


func _ready() -> void:
	add_to_group("regardable")
	var l := get_node_or_null("Planche/Titre") as Label3D
	if l:
		l.text = titre
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): get_parent().lire(self))
	if poser:
		_poser.call_deferred()


func _poser() -> void:
	var r := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(r)
	if i:
		global_position.y = i.position.y


func cle() -> String:
	return "panneau:" + String(name)
