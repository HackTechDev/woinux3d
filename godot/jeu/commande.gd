class_name Commande
extends Resource
## Commande du village, recue par l'etal (jeu/etal.gd) : un habitant voudrait des glands,
## chataignes ou truffes, et paie en pieces ; les pieces achetent les objets rares de l'etal.

@export var habitant := ""
@export_multiline var texte := ""
@export var glands := 0
@export var chataignes := 0
@export var truffes := 0
@export var pieces := 2


func demande() -> Dictionary:
	var d := {}
	if glands:
		d["gland"] = glands
	if chataignes:
		d["chataigne"] = chataignes
	if truffes:
		d["truffe"] = truffes
	return d


func demande_texte() -> String:
	var p := (Engine.get_main_loop() as SceneTree).root.get_node("Partie")
	var t: PackedStringArray = []
	var d := demande()
	for k in d:
		t.append("%d %s" % [d[k], p.nom(k, d[k])])
	return ", ".join(t)
