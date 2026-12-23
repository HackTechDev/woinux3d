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
## Annonce et page du journal quand toutes les distributions d'une famille sont trouvees.
@export var annonce_famille := "Arbre de la famille %s complété !"
@export var titre_famille := "Famille %s"
## Recompense de chaque serie complete : un chapeau ou une tenue de la garde-robe (par son nom).
@export var recompenses: Dictionary[String, String] = {
	"logiciels": "Casque de chantier", "distributions": "openSUSE",
	"histoire": "Couronne de laurier", "commandes": "Bonnet du terminal",
}
## Recompense de chaque famille de distributions complete (carte racine -> chapeau ou tenue).
@export var recompenses_familles: Dictionary[String, String] = {"debian": "Debian", "arch": "Arch Linux"}
@export var garde_robe: NodePath = ^"../Joueur/GardeRobe"
@export var annonce_serie := "Série complète ! Récompense : %s"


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
	var l := de_serie(serie).filter(func(c): return not possede(c) and not c.speciale)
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
	if trouvees(c.serie) == de_serie(c.serie).size():
		recompenser(c.serie)
	var r := racine(c)
	if not enfants(r).is_empty() and famille_complete(r):
		Partie.annoncer(tr(annonce_famille) % tr(r.titre))
		Partie.decouvrir("famille_" + r.id(), tr(titre_famille) % tr(r.titre), arbre(r))
		_accorder(recompenses_familles.get(r.id(), ""))
	return true


## Donne la recompense d'une serie (une seule fois) : chapeau (Partie.objets) ou tenue.
func recompenser(serie: String) -> void:
	if not recompense_obtenue(serie):
		_accorder(recompenses.get(serie, ""))


## Donne un chapeau (Partie.objets) ou une tenue de la garde-robe, par son nom (une seule fois).
func _accorder(nom: String) -> void:
	if nom == "" or nom in Partie.tenues_gagnees or nom in Partie.objets:
		return
	var g := get_node_or_null(garde_robe)
	if g and g.tenues.has(nom):
		Partie.tenues_gagnees.append(nom)
	else:
		Partie.objets.append(nom)
	Partie.change.emit()
	Partie.annoncer(tr(annonce_serie) % tr(nom))


## Toutes les series sont-elles completes (chaque carte de chaque serie trouvee) ?
func toutes_completes() -> bool:
	return not cartes.is_empty() and trouvees() == cartes.size()


func recompense_obtenue(serie: String) -> bool:
	var nom: String = recompenses.get(serie, "")
	return nom != "" and (nom in Partie.tenues_gagnees or nom in Partie.objets)


## Ancetre le plus lointain d'une carte (elle-meme si elle ne derive de rien).
func racine(c: CarteInfo) -> CarteInfo:
	var r := c
	while r.famille != null and r.famille != r:
		r = r.famille
	return r


## Cartes qui derivent directement de celle-ci.
func enfants(c: CarteInfo) -> Array[CarteInfo]:
	var l: Array[CarteInfo] = []
	for e in cartes:
		if e.famille != null and e.famille.resource_path == c.resource_path:
			l.append(e)
	return l


## Toute la famille (la racine et ses descendants) est-elle possedee ?
func famille_complete(r: CarteInfo) -> bool:
	if not possede(r):
		return false
	for e in enfants(r):
		if not famille_complete(e):
			return false
	return true


## Arbre genealogique en texte : une ligne par carte, decalee selon la generation.
func arbre(r: CarteInfo, profondeur := 0) -> String:
	var t := "    ".repeat(profondeur) + ("└ " if profondeur > 0 else "") + "%s (%d)" % [tr(r.titre), r.annee]
	for e in enfants(r):
		t += "\n" + arbre(e, profondeur + 1)
	return t
