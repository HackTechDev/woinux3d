extends Node3D
## Bonhomme de neige a construire en hiver : chaque E (Interaction enfant) roule une boule de plus
## (enfants Base, Ventre puis Tete, avec ses details). Il fond au printemps (evenement parent).

## Noms des parties, dans l'ordre ou elles apparaissent.
@export var parties: PackedStringArray = [&"Base", &"Ventre", &"Tete"]
@export var animation := "Gratter"


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): rouler())
	_poser.call_deferred()
	_montrer()


func _poser() -> void:
	var r := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(r)
	if i:
		global_position.y = i.position.y


func etape() -> int:
	var e: Dictionary = get_parent().etat()
	return e.get("bonshommes", {}).get(String(name), 0)


func rouler() -> void:
	var n := etape()
	if n >= parties.size():
		Partie.annoncer(tr("Ce bonhomme de neige est fini : il a fière allure !"))
		return
	var e: Dictionary = get_parent().etat()
	var b: Dictionary = e.get("bonshommes", {})
	b[String(name)] = n + 1
	e["bonshommes"] = b
	_montrer()
	if n + 1 == parties.size():
		Partie.annoncer(tr("Woinux a fait un bonhomme de neige !"))
	var i := get_node_or_null("Interaction")
	if i:
		i.invite = "finir le bonhomme de neige" if n + 1 < parties.size() else "admirer le bonhomme de neige"


func _montrer() -> void:
	var n := etape()
	for k in parties.size():
		var p := get_node_or_null(parties[k]) as Node3D
		if p:
			p.visible = k < n
	var i := get_node_or_null("Interaction")
	if i:
		i.invite = "faire un bonhomme de neige" if n == 0 else ("finir le bonhomme de neige" if n < parties.size() else "admirer le bonhomme de neige")
