extends Node3D
## Quetes des tenues : chaque enfant porte le nom d'une tenue (cle de GardeRobe.tenues) et contient
## ses pieces (PieceTenue), au bout d'une des directions du panneau. Toutes trouvees : Woinux la porte.
## Ajouter, deplacer ou supprimer des pieces dans l'editeur change la quete.

## Nombre de pieces de chaque tenue, compte au lancement.
var total := {}


func _ready() -> void:
	for groupe in get_children():
		for p in groupe.get_children():
			if p is PieceTenue:
				total[p.tenue] = total.get(p.tenue, 0) + 1
	Partie.piece_trouvee.connect(_trouvee)


func _trouvee(tenue: String, _piece: String, libelle: String) -> void:
	var n: int = Partie.pieces.get(tenue, []).size()
	var t: int = total.get(tenue, n)
	if n < t:
		Partie.annoncer(tr("Woinux a trouvé %s (%d/%d)") % [tr(libelle), n, t])
	elif not tenue in Partie.tenues_gagnees:
		Partie.tenues_gagnees.append(tenue)
		Partie.annoncer(tr("Tenue %s complète : Woinux la porte !") % tr(tenue))
		Partie.porter(tenue)
