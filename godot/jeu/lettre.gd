class_name Lettre
extends Resource
## Lettre deposee dans la boite aux lettres de la cabane (jeu/boite_lettres.gd) : une invitation,
## un remerciement ou un indice, arrivee le matin quand sa condition est remplie.

@export var expediteur := ""
@export var titre := ""
@export_multiline var texte := ""
@export_enum("invitation", "remerciement", "indice") var sorte := "invitation"
## Premier jour ou elle peut arriver.
@export var jour_min := 0
## Condition (vide : aucune) : « commande:Nom » une commande livree a cet habitant ;
## « amitie:Nom:n » niveau d'amitie n avec lui ; « pas:cle » tant que Partie.ramasses n'a pas
## cette cle (un indice sur un tresor pas encore trouve) ; « objet:id » Woinux a cet objet.
@export var condition := ""
@export_enum("gland", "chataigne", "truffe", "piece") var cadeau := "gland"
@export var cadeau_nombre := 0
