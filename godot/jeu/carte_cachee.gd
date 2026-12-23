extends Area3D
## Carte cachee dans la foret : posee sur le relief, elle flotte et tourne sur elle-meme ; Woinux la
## ramasse en passant dessus et gagne une carte qu'il n'a pas encore (de la serie choisie, sinon
## de n'importe quelle serie).

@export_enum("toutes", "logiciels", "distributions", "histoire", "commandes") var serie := "toutes"
@export var vitesse := 1.5

var _t := 0.0


func _ready() -> void:
	add_to_group("regardable")
	_t = randf() * TAU
	if Partie.ramasses.has(_cle()):
		queue_free()
		return
	body_entered.connect(func(c): if c is CharacterBody3D and c.name == &"Joueur": _prendre())
	_poser.call_deferred()


func _poser() -> void:
	var r := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(r)
	if i:
		global_position.y = i.position.y


func _cle() -> String:
	return "carte:" + String(name)


func _process(delta: float) -> void:
	_t += delta
	var m := get_node_or_null("Carte") as Node3D
	if m:
		m.rotation.y = _t * vitesse
		m.position.y = 0.6 + 0.08 * sin(_t * 2.0)


func _prendre() -> void:
	var c := get_tree().get_first_node_in_group("cartes")
	if c == null:
		return
	var carte: CarteInfo = c.au_hasard(serie)
	if carte == null:
		carte = c.au_hasard()
	Partie.ramasses.append(_cle())
	if carte:
		c.donner(carte)
	else:
		Partie.annoncer(tr("Une carte en double : tu as déjà toute la collection !"))
	queue_free()
