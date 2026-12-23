class_name Partage
extends Resource
## Partage avec un habitant (jeu/habitant.gd, liste « partages ») : il demande qu'on lui donne
## (glands, chataignes, truffes) ou qu'on lui prete (un objet du troc, rendu ensuite) quelque
## chose ; quelques jours plus tard, il rend davantage, puis un peu chaque jour. Le partage
## rapporte plus que garder : l'idee du logiciel libre, sans discours.

@export_multiline var texte := ""
## Ce qu'on donne : gland, chataigne, truffe (consomme), ou un objet de Partie.objets (prete).
@export var objet := "truffe"
@export var nombre := 1
@export_multiline var merci := ""
## Jours avant le retour.
@export var delai := 1
@export var retour := "truffe"
@export var retour_nombre := 3
@export_multiline var texte_retour := ""
## Ensuite, chaque nouveau jour, l'habitant en redonne un peu (0 : rien).
@export var chaque_jour := 1
@export_multiline var texte_chaque_jour := ""


func prete() -> bool:
	return not objet in ["gland", "chataigne", "truffe"]


func id() -> String:
	return resource_path.get_file().get_basename()
