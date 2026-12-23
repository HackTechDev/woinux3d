extends Node3D
## Gardien d'une des quatre libertes du logiciel libre : avec E (son Interaction), il pose son
## enigme (une Question). Une bonne reponse valide sa liberte ; sinon on peut reessayer.
## Ses freres sont les enfants du meme noeud QuatreLibertes (jeu/quete_libertes.gd).

@export_range(0, 3) var liberte := 0
@export var nom := "Gardien de la liberté 0"
@export var question: Question
@export var couleur := Color(0.4, 0.7, 1.0)
## Se pose sur le relief au demarrage.
@export var poser := true


func _ready() -> void:
	add_to_group("regardable")
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): parler())
	var n := get_node_or_null("Numero") as Label3D
	if n:
		n.text = str(liberte)
		n.modulate = couleur
	var r := get_node_or_null("Rune") as MeshInstance3D
	if r:
		var m := StandardMaterial3D.new()
		m.albedo_color = couleur
		m.emission_enabled = true
		m.emission = couleur
		m.emission_energy_multiplier = 1.2
		r.material_override = m
	if poser:
		_poser.call_deferred()


func _poser() -> void:
	var r := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(r)
	if i:
		global_position.y = i.position.y


func valide() -> bool:
	return get_tree().root.get_node("Partie").ramasses.has(cle())


func cle() -> String:
	return "liberte:%d" % liberte


func parler() -> void:
	var q := get_parent()
	if q and q.has_method("parler"):
		q.parler(self)
