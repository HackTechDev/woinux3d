extends Node3D
## Brasero de la fete des chataignes : E (Interaction) fait gouter des marrons chauds a Woinux,
## qui reprend des forces et recoit « cadeau » chataignes, une fois par jour de fete.

@export var cadeau := 3
@export var flammes: NodePath = ^"Flammes"

var _t := 0.0


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): gouter())


func gouter() -> void:
	var ev := get_parent() as Evenement
	var e: Dictionary = ev.etat() if ev else {}
	var en := get_tree().get_first_node_in_group("endurance")
	if en and en.has_method("recuperer"):
		en.recuperer(0.5)
	if e.get("jour", -1) == Partie.jour:
		Partie.annoncer(tr("Des marrons chauds tout juste grillés : Woinux reprend des forces."))
		return
	e["jour"] = Partie.jour
	Partie.panier["chataigne"] = Partie.panier.get("chataigne", 0) + cadeau
	Partie.change.emit()
	Partie.annoncer(tr("Bonne fête des châtaignes ! Woinux reçoit %d châtaignes grillées.") % cadeau)


func _process(delta: float) -> void:
	_t += delta
	var f := get_node_or_null(flammes) as Node3D
	if f:
		f.scale = Vector3(1, 1.0 + sin(_t * 11.0) * 0.12 + sin(_t * 17.0) * 0.06, 1)
