class_name CarteInfo
extends Resource
## Une carte a collectionner sur l'informatique libre (logiciel, distribution, date, commande).
## Son identifiant est le nom du fichier .tres. L'illustration est dessinee par jeu/carte_vue.gd a
## partir de la couleur et du symbole (pas de logo : ce sont souvent des marques deposees).

@export var titre := ""
@export_enum("logiciels", "distributions", "histoire", "commandes") var serie := "logiciels"
## Ce que c'est, ce que ca fait (deux ou trois phrases, verifiables).
@export_multiline var texte := ""
## Ligne mise en avant : logiciel remplace, exemple de commande...
@export var detail := ""
## Annee de creation (0 : inconnue). Sert aussi a la bataille de cartes (anciennete).
@export var annee := 0
## Distributions : public conseille (débutant, curieux, expert) et carte dont elle derive.
@export_placeholder("débutant, curieux ou expert") var public := ""
@export var famille: CarteInfo
## Difficulte ou rarete, de 1 a 5 etoiles.
@export_range(1, 5) var etoiles := 1
## Force pour la bataille de cartes (valeur de jeu, pas une mesure).
@export_range(1, 10) var force := 5
## Illustration : couleur de fond et symbole ecrit au milieu.
@export var couleur := Color(0.3, 0.5, 0.8)
@export var symbole := ""
## Carte speciale : jamais tiree au hasard, elle se gagne par une quete precise.
@export var speciale := false


func id() -> String:
	return resource_path.get_file().get_basename()
