extends Control
## Page du diplome d'explorateur du libre (rendue dans un SubViewport par jeu/diplome.gd, pour
## l'imprimer) : textes reglables ici, nom du joueur, nombre de cartes, date et association.

@export var titre := "Explorateur du libre"
@export var texte_pour := "pour avoir réuni les %d cartes du libre (logiciels, distributions, histoire et commandes) en explorant la forêt avec Woinux."
@export var texte_date := "Le %s"
@export var texte_association := "Pour l'association %s"
@export var mois: PackedStringArray = ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"]  # traduire


## Titre et texte vides : ceux du diplome de fin ; sinon ceux du parcours de decouverte.
func remplir(nom: String, cartes: int, association: String, autre_titre := "", autre_pour := "") -> void:
	(find_child("Titre") as Label).text = tr(autre_titre if autre_titre != "" else titre)
	(find_child("Nom") as Label).text = nom if nom != "" else "…"
	(find_child("Pour") as Label).text = tr(autre_pour) if autre_pour != "" else tr(texte_pour) % cartes
	var d := Time.get_date_dict_from_system()
	var date := str(d["day"]) + " " + tr(mois[d["month"] - 1]) + " " + str(d["year"])
	(find_child("Date") as Label).text = tr(texte_date) % date
	var a := find_child("Association") as Label
	a.text = tr(texte_association) % association
	a.visible = association != ""
