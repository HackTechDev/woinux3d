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
## Pieces gagnees avec les commandes du village (jeu/commande.gd) : pour les objets rares.
@export var pieces := 0


func prix() -> Dictionary:
	var p := {"gland": glands, "chataigne": chataignes, "truffe": truffes}
	if pieces:
		p["piece"] = pieces
	return p


func prix_texte() -> String:
	var t: PackedStringArray = []
	if glands:
		t.append("%d %s" % [glands, Partie.nom("gland", glands)])
	if chataignes:
		t.append("%d %s" % [chataignes, Partie.nom("chataigne", chataignes)])
	if truffes:
		t.append("%d %s" % [truffes, Partie.nom("truffe", truffes)])
	if pieces:
		t.append("%d %s" % [pieces, Partie.nom("piece", pieces)])
	return ", ".join(t) if t.size() else TranslationServer.translate("gratuit")  # traduire
