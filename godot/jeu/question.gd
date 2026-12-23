class_name Question
extends Resource
## Une question a choix (vrai ou faux, QCM) avec sa reponse expliquee : enigmes des gardiens des
## quatre libertes, quiz du village. Ajouter une question = creer un .tres de ce type.

@export_multiline var texte := ""
## Reponses proposees (deux pour un vrai ou faux).
@export var reponses: PackedStringArray = ["Vrai", "Faux"]
## Indice de la bonne reponse (0 : la premiere).
@export var bonne := 0
@export_multiline var explication := ""
## Identifiant, pour les questions sans fichier a elles (format texte, jeu/mods.gd) ; vide : le
## nom du fichier.
@export var id := ""
