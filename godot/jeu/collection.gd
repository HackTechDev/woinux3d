class_name Collection
extends Node
## Cartes a collectionner sur l'informatique libre. Les cartes possedees sont dans Partie.cartes
## (identifiants : noms des fichiers .tres). On en gagne en trouvant les cartes cachees dans la
## foret (jeu/carte_cachee.gd), a chaque succes, et au troc du village (OffreCarte). Chaque nouvelle
## carte s'affiche (Interface/NouvelleCarte) et ajoute une page au journal.

signal carte_obtenue(carte: CarteInfo)

## Toutes les cartes du jeu.
@export var cartes: Array[CarteInfo] = []
## Une carte au hasard pour chaque succes debloque.
@export var carte_par_succes := true
@export var affichage: NodePath = ^"../Interface/NouvelleCarte"
@export var annonce := "Nouvelle carte : %s !"


func _ready() -> void:
	add_to_group("cartes")
	Partie.decouverte.connect(_decouverte)


func _decouverte(id: String, _titre: String, _texte: String) -> void:
	if carte_par_succes and id.begins_with("succes_"):
		var c := au_hasard()
		if c:
			donner(c)


func possede(c: CarteInfo) -> bool:
	return Partie.cartes.has(c.id())


func de_serie(serie: String) -> Array[CarteInfo]:
	var l: Array[CarteInfo] = []
	for c in cartes:
		if serie == "" or serie == "toutes" or c.serie == serie:
			l.append(c)
	return l


func trouvees(serie := "") -> int:
	var n := 0
	for c in de_serie(serie):
		if possede(c):
			n += 1
	return n


## Une carte pas encore possedee (de cette serie, ou de toutes), ou null.
func au_hasard(serie := "") -> CarteInfo:
	var l := de_serie(serie).filter(func(c): return not possede(c))
	return null if l.is_empty() else l.pick_random()


func par_id(id: String) -> CarteInfo:
	for c in cartes:
		if c.id() == id:
			return c
	return null


## Donne la carte (une seule fois) : annonce, affichage, page du journal.
func donner(c: CarteInfo) -> bool:
	if c == null or possede(c):
		return false
	Partie.cartes.append(c.id())
	Partie.change.emit()
	Partie.annoncer(tr(annonce) % tr(c.titre))
	var a := get_node_or_null(affichage)
	if a and a.has_method("montrer"):
		a.montrer(c)
	Partie.decouvrir("carte_" + c.id(), c.titre, c.texte)
	carte_obtenue.emit(c)
	return true
