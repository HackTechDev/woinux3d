extends Node
## Etat de la partie, partage par toute la scene (chargement automatique « Partie »,
## Projet > Parametres du projet > Globals) : panier, objets ramasses.

## Emis a chaque changement (panier, quetes, tenue...) : l'interface se met a jour.
signal change
## Un message a montrer au milieu de l'ecran (noeud Interface/Annonce).
signal annonce(texte: String)
## Une piece de tenue vient d'etre trouvee.
signal piece_trouvee(tenue: String, piece: String, libelle: String)
## Emis a chaque succes ou decouverte (espece, lieu, constellation...) : le journal en fait une page.
## titre et texte sont en francais (traduits a l'affichage).
signal decouverte(id: String, titre: String, texte: String)

## Noms affiches des sortes d'objets a ramasser, au singulier et au pluriel.
const NOMS := {"gland": ["gland", "glands"], "chataigne": ["châtaigne", "châtaignes"], "truffe": ["truffe", "truffes"], "piece": ["pièce", "pièces"]}  # traduire

var panier := {"gland": 0, "chataigne": 0, "truffe": 0, "piece": 0}
## Chemins des objets deja ramasses (/root/Scene/Cueillette/Gland1...) : ils ne reviennent pas.
var ramasses: PackedStringArray = []
## Pieces de tenue trouvees, par tenue ; tenues completes ; tenue et chapeau portes (vide : rien).
var pieces := {}
var tenues_gagnees: PackedStringArray = []
var tenue := ""
var chapeau := ""
## Heure de la partie (0 a 24 ; negative : pas encore fixee par le noeud Journee).
var heure := -1.0
var lucioles := 0
## Objets obtenus au troc du village (Offre.objet).
var objets: PackedStringArray = []
## Couleurs choisies dans la garde-robe : partie du corps (pelage, groin, defenses) -> nom.
var couleurs := {}
## Cases de la carte deja vues (jeu/carte.gd).
var carte := PackedByteArray()
## Jours de jeu passes (jeu/saisons.gd ; -1 : nouvelle partie).
var jour := -1
## Glands plantes (jeu/jardin.gd) : [x, y, z, age en heures de jeu].
var plantations: Array = []
## Succes releves (noms des fichiers de jeu/succes/).
var succes: PackedStringArray = []
## Especes photographiees pour le carnet de nature (noms des fichiers de jeu/carnet/).
var carnet: PackedStringArray = []
## Poissons peches (jeu/menu_peche.gd) : espece -> nombre.
var poissons := {}
## Objets poses dans la clairiere (jeu/construction.gd) : [nom, x, y, z, angle].
var constructions: Array = []
## Forces de Woinux, de 0 (a bout de souffle) a 1 (jeu/endurance.gd).
var endurance := 1.0
## Chasse au tresor (jeu/chasse_tresor.gd) : morceaux trouves (-1 : pas commencee).
var tresor := -1
## Habitants du village (jeu/habitant.gd) : nom -> etape de leurs demandes.
var habitants := {}
## Evenements de saison (jeu/evenement.gd) : nom -> etat de l'annee (oeufs trouves, bonshommes...).
var evenements := {}
## Animaux apprivoisables (jeu/apprivoisable.gd) : nom -> cadeaux recus (negatif : il attend sur place).
var animaux := {}
## Constellations du ciel etoile (jeu/ciel_etoile.gd) : nom du fichier -> liens retrouves.
var constellations := {}
## Pages du journal illustre (jeu/journal.gd) : id, titre, texte, jour, heure, image.
var journal: Array = []
## Cartes a collectionner possedees (jeu/collection.gd) : noms des fichiers de jeu/cartes/.
var cartes: PackedStringArray = []
## Objets que Woinux a ranges dans son sac (jeu/sac.gd) : il ne les sort plus tout seul.
var sac_ranges: PackedStringArray = []
## Diplome d'explorateur du libre (jeu/diplome.gd) : nom du joueur, vide tant qu'il n'est pas fait.
var diplome := ""
## Lettres de la boite aux lettres (jeu/boite_lettres.gd) : jour, recues, lues.
var lettres := {}
## Amitie avec les habitants (jeu/habitant.gd) : nom -> {points, jour, vus}.
var amitie := {}
## Commandes de l'etal (jeu/etal.gd) : jour, ids du jour, ids livrees.
var commandes := {}
## Bonne humeur de Woinux (jeu/humeur.gd), de 0 a 1.
var humeur := 0.7
## Compteurs (jeu/defis.gd) : objets ramasses par sorte, truffes deterrees...
var compteurs := {}
## Defis du jour (jeu/defis.gd) : jour, ids, valeurs de depart, defis reussis.
var defis := {}
## Reserves enterrees par les ecureuils (jeu/ecosysteme.gd) : [x, y, z] de chacune.
var reserves: Array = []
## Records, gardes d'une partie a l'autre dans user://records.cfg : temps de la course aux fanions
## et de la course de luge (en secondes, le plus petit gagne), lancers du tir aux pommes de pin (le moins gagne), points du Spectacle en rythme (le plus grand gagne). 0 : aucun.
var records := {"course": 0.0, "rythme": 0.0, "cache_cache": 0.0, "luge": 0.0, "tir": 0.0}
const RECORDS := "user://records.cfg"


func _ready() -> void:
	var c := ConfigFile.new()
	if c.load(RECORDS) == OK:
		for k in records:
			records[k] = c.get_value(k, "record", 0.0)


## Enregistre valeur si elle bat le record (plus petite si plus_petit, sinon plus grande).
## Remet la partie a zero (nouvelle partie) ; les records restent.
func reinitialiser() -> void:
	panier = {"gland": 0, "chataigne": 0, "truffe": 0, "piece": 0}
	ramasses = PackedStringArray()
	pieces = {}
	tenues_gagnees = PackedStringArray()
	tenue = ""
	chapeau = ""
	heure = -1.0
	lucioles = 0
	carnet = PackedStringArray()
	poissons = {}
	constructions = []
	endurance = 1.0
	tresor = -1
	habitants = {}
	evenements = {}
	animaux = {}
	constellations = {}
	journal = []
	cartes = PackedStringArray()
	reserves = []
	compteurs = {}
	defis = {}
	humeur = 0.7
	sac_ranges = []
	commandes = {}
	amitie = {}
	lettres = {}
	diplome = ""
	objets = PackedStringArray()
	succes = PackedStringArray()
	plantations = []
	jour = -1
	couleurs = {}
	carte = PackedByteArray()
	change.emit()


func battre_record(cle: String, valeur: float, plus_petit := true) -> bool:
	var r: float = records.get(cle, 0.0)
	if r > 0.0 and (valeur >= r if plus_petit else valeur <= r):
		return false
	records[cle] = valeur
	var c := ConfigFile.new()
	c.load(RECORDS)
	c.set_value(cle, "record", valeur)
	c.save(RECORDS)
	change.emit()
	return true


func ramasser(objet: Node, sorte: String, nombre := 1) -> void:
	panier[sorte] = panier.get(sorte, 0) + nombre
	compter(sorte, nombre)
	if objet and objet.is_inside_tree():
		ramasses.append(String(objet.get_path()))
	change.emit()


func compter(cle: String, nombre := 1) -> void:
	compteurs[cle] = compteurs.get(cle, 0) + nombre


func nom(sorte: String, nombre: int) -> String:
	var n: Array = NOMS.get(sorte, [sorte, sorte + "s"])
	return tr(n[0] if nombre == 1 else n[1])


func trouver_piece(objet: Node, nom_tenue: String, piece: String, libelle := "") -> void:
	if not pieces.has(nom_tenue):
		pieces[nom_tenue] = PackedStringArray()
	if not piece in pieces[nom_tenue]:
		pieces[nom_tenue].append(piece)
	if objet and objet.is_inside_tree():
		ramasses.append(String(objet.get_path()))
	piece_trouvee.emit(nom_tenue, piece, libelle if libelle != "" else piece)
	change.emit()


func porter(nom_tenue: String) -> void:
	tenue = nom_tenue
	change.emit()


func teindre(partie_corps: String, nom_couleur: String) -> void:
	couleurs[partie_corps] = nom_couleur
	change.emit()


func coiffer(nom_chapeau: String) -> void:
	chapeau = nom_chapeau
	change.emit()


func attraper_luciole() -> void:
	lucioles += 1
	change.emit()


## Un succes ou une decouverte : le journal illustre y consacre une page (une seule par id).
func decouvrir(id: String, titre: String, texte := "") -> void:
	decouverte.emit(id, titre, texte)


func annoncer(texte: String) -> void:
	annonce.emit(texte)


## Paie un prix en glands, chataignes et truffes du panier ; renvoie false (sans rien prendre) s'il n'y en a pas assez.
func payer(prix: Dictionary) -> bool:
	for k in prix:
		if panier.get(k, 0) < prix[k]:
			return false
	for k in prix:
		panier[k] = panier.get(k, 0) - prix[k]
	change.emit()
	return true
