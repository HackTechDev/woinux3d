extends "res://tests/base.gd"
## Sauvegarde abimee : la copie .bak prend le relais, et le fichier abime n'est jamais ecrase.

const ABIMEE := "[partie]\n\npanier={\"gland\": 1"


func abimer(chemin: String) -> void:
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(ABIMEE)
	f.close()


func etapes(_n: int) -> void:
	var s := scene.get_node("Sauvegarde")
	var annonces: Array[String] = []
	partie.annonce.connect(func(t): annonces.append(t))
	s.effacer(s.emplacement)
	partie.panier["gland"] = 5
	s.enregistrer()
	partie.panier["gland"] = 7
	s.enregistrer()
	verifier(not FileAccess.file_exists(s.fichier + ".tmp"), "pas de fichier provisoire oublié")

	abimer(s.fichier)
	verifier(s.infos(s.emplacement)["existe"], "le menu Parties montre encore la partie")
	partie.reinitialiser()
	s._enter_tree()  # relit comme au lancement
	verifier(partie.panier.get("gland", 0) == 5, "la copie prend le relais (%d glands)" % partie.panier.get("gland", 0))
	verifier(FileAccess.get_file_as_string(s.fichier + ".illisible") == ABIMEE, "le fichier abîmé est mis de côté")
	s._process(0.0)
	verifier(annonces.has(s.texte_copie), "le joueur est prévenu")
	s.enregistrer()
	verifier(s._lire(s.fichier) != null, "la partie s'enregistre à nouveau")
	s._enter_tree()
	verifier(partie.panier.get("gland", 0) == 5, "et se relit")

	s.effacer(s.emplacement)
	verifier(not s.existe(), "effacer retire aussi la copie")
	abimer(s.fichier)
	s._enter_tree()
	verifier(not s.existe() and FileAccess.file_exists(s.fichier + ".illisible"), "sans copie : nouvelle partie, fichier abîmé gardé")

	partie.panier["gland"] = 9
	s.enregistrer()
	DirAccess.make_dir_recursive_absolute(s.fichier + ".tmp")  # empeche d'ecrire
	partie.panier["gland"] = 10
	s.enregistrer()
	var c: ConfigFile = s._lire(s.fichier)
	verifier(c != null and c.get_value("partie", "panier")["gland"] == 9, "un enregistrement raté garde la sauvegarde")
	s._process(0.0)
	verifier(annonces.has(s.texte_echec), "et prévient le joueur")
	finir()
