extends Node
## Etat de la partie, partage par toute la scene (chargement automatique « Partie »,
## Projet > Parametres du projet > Globals) : panier, objets ramasses.

## Emis a chaque changement (panier, quetes, tenue...) : l'interface se met a jour.
signal change

## Noms affiches des sortes d'objets a ramasser, au singulier et au pluriel.
const NOMS := {"gland": ["gland", "glands"], "chataigne": ["châtaigne", "châtaignes"], "truffe": ["truffe", "truffes"]}

var panier := {"gland": 0, "chataigne": 0, "truffe": 0}
## Chemins des objets deja ramasses (/root/Scene/Cueillette/Gland1...) : ils ne reviennent pas.
var ramasses: PackedStringArray = []


func ramasser(objet: Node, sorte: String, nombre := 1) -> void:
	panier[sorte] = panier.get(sorte, 0) + nombre
	if objet and objet.is_inside_tree():
		ramasses.append(String(objet.get_path()))
	change.emit()


func nom(sorte: String, nombre: int) -> String:
	var n: Array = NOMS.get(sorte, [sorte, sorte + "s"])
	return n[0] if nombre == 1 else n[1]
