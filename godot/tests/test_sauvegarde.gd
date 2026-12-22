extends "res://tests/base.gd"
## Sauvegarde : le panier, l'heure et la tenue sont gardes puis relus.


func etapes(n: int) -> void:
	var s := scene.get_node("Sauvegarde")
	match n:
		0:
			partie.panier["gland"] = 7
			partie.heure = 15.5
			partie.tenues_gagnees.append("FreeBSD")
			partie.porter("FreeBSD")
			s.enregistrer()
			verifier(s.existe(), "la partie est enregistrée")
			partie.reinitialiser()
			verifier(partie.panier.get("gland", 0) == 0, "nouvelle partie : panier vide")
		1:
			s._enter_tree()  # relit le fichier comme au lancement
			verifier(partie.panier.get("gland", 0) == 7, "glands relus (%d)" % partie.panier.get("gland", 0))
			verifier(absf(partie.heure - 15.5) < 0.01, "heure relue")
			verifier(partie.tenue == "FreeBSD", "tenue relue")
			finir()
