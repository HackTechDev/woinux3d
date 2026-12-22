class_name Offre
extends Resource
## Une offre de l'etal du troc : ce qu'on obtient, et ce qu'il coute en glands, chataignes, truffes.

@export var nom := ""
@export_multiline var description := ""
## Identifiant de l'objet obtenu, garde dans Partie.objets (un chapeau : son nom dans la garde-robe).
@export var objet := ""
@export var glands := 0
@export var chataignes := 0
@export var truffes := 0


func prix() -> Dictionary:
	return {"gland": glands, "chataigne": chataignes, "truffe": truffes}


func prix_texte() -> String:
	var t: PackedStringArray = []
	if glands:
		t.append("%d gland%s" % [glands, "s" if glands > 1 else ""])
	if chataignes:
		t.append("%d châtaigne%s" % [chataignes, "s" if chataignes > 1 else ""])
	if truffes:
		t.append("%d truffe%s" % [truffes, "s" if truffes > 1 else ""])
	return ", ".join(t) if t.size() else "gratuit"
