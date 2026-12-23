extends Node
## Montre sur Woinux la tenue et le chapeau choisis (Partie.tenue, Partie.chapeau).
## Les maillages des tenues sont dans personnage/woinux.tscn, caches (noeuds Tenue_*).
## S'y ajoutent les tenues des joueurs, lues dans « dossier » (voir jeu/tenues_joueurs.gd).

## Personnage habille.
@export var personnage: NodePath = ^"../Woinux"
## Pieces de chaque tenue : noms des maillages ; la derniere est la coiffe, cachee sous un chapeau.
@export var tenues := {
	"Arch Linux": ["Tenue_Arch_Vetement", "Tenue_Arch_Coiffe"],
	"FreeBSD": ["Tenue_FreeBSD_Vetement", "Tenue_FreeBSD_Coiffe"],
	"NetHack": ["Tenue_NetHack_Vetement", "Tenue_NetHack_Coiffe"],
	"Debian": ["Tenue_Debian_Echarpe", "Tenue_Debian_Bonnet"],
	"openSUSE": ["Tenue_openSUSE_Echarpe", "Tenue_openSUSE_Bonnet"],
}
## Chapeaux : noms des maillages.
@export var chapeaux := {
	"Casque gaulois": ["Tenue_Casque_gaulois"],
	"Bonnet de Noël": ["Tenue_Bonnet_Noel"],
	"Chapeau de paille": ["Tenue_Chapeau_paille"],
	"Casque de chantier": ["Tenue_Casque_chantier"],
	"Bonnet du terminal": ["Tenue_Bonnet_terminal"],
	"Couronne de laurier": ["Tenue_Couronne_laurier"],
}
## Chapeaux qu'il faut d'abord obtenir (troc du village, series de cartes completes : Partie.objets).
@export var chapeaux_a_gagner: PackedStringArray = ["Chapeau de paille", "Casque de chantier", "Bonnet du terminal", "Couronne de laurier"]
## Ou gagner une tenue ou un chapeau, montre dans le menu tant qu'il n'est pas gagne.
@export var indices: Dictionary[String, String] = {
	"Casque de chantier": "album : série Logiciels", "Bonnet du terminal": "album : série Commandes",
	"Couronne de laurier": "album : série Histoire", "Debian": "album : famille Debian",
	"openSUSE": "album : toutes les distributions",
}
## Dossier des tenues ajoutees par les joueurs (vide : aucune).
@export var dossier := "user://tenues"

## Noms des tenues et chapeaux ajoutes par les joueurs (toujours permis).
var ajoutees: PackedStringArray = []


## Le chapeau peut-il etre porte ?
func chapeau_permis(c: String) -> bool:
	return ajoutees.has(c) or not chapeaux_a_gagner.has(c) or Partie.objets.has(c)


## La tenue peut-elle etre portee ?
func tenue_permise(t: String) -> bool:
	return ajoutees.has(t) or t in Partie.tenues_gagnees


func _ready() -> void:
	tenues = tenues.duplicate(true)
	chapeaux = chapeaux.duplicate(true)
	charger_ajoutees()
	Partie.change.connect(habiller)
	habiller()


## (Re)lit le dossier des tenues des joueurs et les accroche aux os de Woinux, cachees.
func charger_ajoutees() -> void:
	var p := get_node_or_null(personnage)
	for n in ajoutees:
		tenues.erase(n)
		chapeaux.erase(n)
	ajoutees.clear()
	if p:
		for n in p.find_children("Ajout_*", "", true, false):
			n.get_parent().remove_child(n)
			n.queue_free()
	if dossier == "" or not p:
		return
	DirAccess.make_dir_recursive_absolute(dossier)
	var squelette := p.find_child("Skeleton3D", true, false) as Skeleton3D
	for t in TenuesJoueurs.lister(dossier):
		if tenues.has(t["nom"]) or chapeaux.has(t["nom"]) or squelette == null:
			continue
		var os_i := squelette.find_bone(t["os"])
		if os_i < 0:
			push_warning("Tenue %s : os inconnu « %s »" % [t["nom"], t["os"]])
			continue
		var modele := TenuesJoueurs.charger(t["chemin"])
		if modele == null:
			continue
		var accroche := BoneAttachment3D.new()
		accroche.bone_name = t["os"]
		accroche.name = "Ajout_" + str(t["nom"]).validate_node_name()
		squelette.add_child(accroche)
		var piece := Node3D.new()
		piece.name = "Piece"
		piece.position = t["position"]
		piece.rotation_degrees = t["rotation"]
		piece.scale = Vector3.ONE * t["echelle"]
		accroche.add_child(piece)
		piece.add_child(modele)
		accroche.visible = false
		var liste := tenues if t["genre"] == "tenue" else chapeaux
		liste[t["nom"]] = [accroche.name]
		ajoutees.append(t["nom"])
	habiller()


func habiller() -> void:
	var p := get_node_or_null(personnage)
	if not p:
		return
	for t in tenues:
		var liste: Array = tenues[t]
		for i in liste.size():
			var coiffe := i == liste.size() - 1 and liste.size() > 1
			_montrer(p, liste[i], t == Partie.tenue and not (coiffe and Partie.chapeau != ""))
	for c in chapeaux:
		for n in chapeaux[c]:
			_montrer(p, n, c == Partie.chapeau)


func _montrer(p: Node, nom: String, oui: bool) -> void:
	var n := p.find_child(nom, true, false) as Node3D
	if n:
		n.visible = oui
