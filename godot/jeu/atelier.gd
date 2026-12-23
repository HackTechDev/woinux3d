extends Node3D
## Atelier de reparation du village : deux objets en panne. L'horloge a un « code ouvert » : son
## plan est lisible a l'interieur (une Question : quelle etape corriger ?), et une bonne reponse
## la repare (ses aiguilles repartent). La boite a musique est scellee : impossible de l'ouvrir
## ni de la reparer. La difference entre code ouvert et code ferme.

@export var question: Question
@export var fenetre: NodePath = ^"../Interface/Question"
@export var dialogue: NodePath = ^"../Interface/Dialogue"
@export var titre_horloge := "L'horloge au code ouvert"
@export var glands := 4
@export var texte_reparee := "L'horloge tourne de nouveau, grâce à son plan ouvert."
@export var titre_boite := "La boîte à musique scellée"
@export_multiline var texte_boite := "Cette boîte à musique est scellée : impossible de l'ouvrir pour voir ce qui cloche, et son fabricant interdit de le faire. Seul lui pourrait la réparer… s'il le veut bien. C'est comme un logiciel propriétaire : sans son code source, personne d'autre ne peut le corriger."
@export var vitesse := 1.0

var _t := 0.0


func _ready() -> void:
	var h := get_node_or_null("Horloge/Interaction")
	if h:
		h.declenchee.connect(func(_j): ouvrir_horloge())
	var b := get_node_or_null("Boite/Interaction")
	if b:
		b.declenchee.connect(func(_j): ouvrir_boite())
	_poser.call_deferred()


func _poser() -> void:
	var r := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(r)
	if i:
		global_position.y = i.position.y


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func reparee() -> bool:
	return _partie().ramasses.has("atelier:horloge")


func ouvrir_horloge() -> void:
	if reparee():
		_partie().annoncer(tr(texte_reparee))
		return
	var f := get_node_or_null(fenetre)
	if f == null or question == null:
		return
	if not f.repondu.is_connected(_repondu):
		f.repondu.connect(_repondu, CONNECT_ONE_SHOT)
	f.poser(question, titre_horloge)


func _repondu(juste: bool) -> void:
	if not juste or reparee():
		return
	var p := _partie()
	p.ramasses.append("atelier:horloge")
	p.panier["gland"] = p.panier.get("gland", 0) + glands
	p.change.emit()
	p.annoncer(tr("Horloge réparée ! +%d glands") % glands)
	p.decouvrir("code_ouvert", tr(titre_horloge), tr(question.explication))


func ouvrir_boite() -> void:
	var p := _partie()
	p.decouvrir("code_ferme", tr(titre_boite), tr(texte_boite))
	var d := get_node_or_null(dialogue)
	if d and d.has_method("dire"):
		d.dire(tr(titre_boite), tr(texte_boite), get_node_or_null("Boite"))
	else:
		p.annoncer(tr(texte_boite))


func _process(delta: float) -> void:
	var a := get_node_or_null("Horloge/Cadran/Aiguilles") as Node3D
	var g := get_node_or_null("Horloge/Cadran/Aiguilles/Grande") as Node3D
	if a == null:
		return
	if reparee():
		_t += delta * vitesse
		a.rotation.z = -_t * 0.1
		if g:
			g.rotation.z = -_t * 1.2
	else:  # en panne : les aiguilles tremblent sur place
		a.rotation.z = 0.6 + sin(Time.get_ticks_msec() * 0.02) * 0.03
