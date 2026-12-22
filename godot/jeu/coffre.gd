extends Node3D
## Vieux coffre : E (Interaction enfant) l'ouvre une fois pour toutes et donne son contenu.
## Il reste ouvert ; « objet » est garde dans Partie.objets (et dans la sauvegarde).

@export var objet := "coffre de la grotte"
@export var glands := 4
@export var chataignes := 4
@export var truffes := 2
## Ouverture du couvercle, en degres.
@export var ouverture := 105.0


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): ouvrir())
	if _partie().objets.has(objet):
		_couvercle(1.0)


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _couvercle(k: float) -> void:
	var c := get_node_or_null("Couvercle") as Node3D
	if c:
		c.rotation.x = -deg_to_rad(ouverture) * k


func ouvrir() -> void:
	var p := _partie()
	if p.objets.has(objet):
		p.annoncer("Le coffre est vide.")
		return
	p.objets.append(objet)
	var t := []
	for s in [["gland", glands], ["chataigne", chataignes], ["truffe", truffes]]:
		if s[1] > 0:
			p.ramasser(null, s[0], s[1])
			t.append("%d %s" % [s[1], p.nom(s[0], s[1])])
	p.annoncer(tr("Un trésor ! %s") % ", ".join(t))
	create_tween().tween_method(_couvercle, 0.0, 1.0, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
