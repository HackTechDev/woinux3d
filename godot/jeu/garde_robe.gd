extends Node
## Montre sur Woinux la tenue et le chapeau choisis (Partie.tenue, Partie.chapeau).
## Les maillages des tenues sont dans personnage/woinux.tscn, caches (noeuds Tenue_*).

## Personnage habille.
@export var personnage: NodePath = ^"../Woinux"
## Pieces de chaque tenue : noms des maillages ; la derniere est la coiffe, cachee sous un chapeau.
@export var tenues := {
	"Arch Linux": ["Tenue_Arch_Vetement", "Tenue_Arch_Coiffe"],
	"FreeBSD": ["Tenue_FreeBSD_Vetement", "Tenue_FreeBSD_Coiffe"],
	"NetHack": ["Tenue_NetHack_Vetement", "Tenue_NetHack_Coiffe"],
}
## Chapeaux : noms des maillages.
@export var chapeaux := {
	"Casque gaulois": ["Tenue_Casque_gaulois"],
	"Bonnet de Noël": ["Tenue_Bonnet_Noel"],
}


func _ready() -> void:
	Partie.change.connect(habiller)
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
