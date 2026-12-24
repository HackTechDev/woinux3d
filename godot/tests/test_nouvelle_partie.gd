extends "res://tests/base.gd"
## Nouvelle partie (menu) demande confirmation avant d'effacer la sauvegarde.


func etapes(_n: int) -> void:
	var s := scene.get_node("Sauvegarde")
	var menu := scene.get_node("Interface/Menu")
	var b: Button = menu.get_node("Choix/Nouvelle")
	s.enregistrer()
	menu.ouvrir()
	b.grab_focus()
	b.pressed.emit()
	verifier(s.existe() and b.text == menu.texte_confirmer, "un premier appui demande confirmation")
	menu.get_node("Choix/Jouer").grab_focus()
	verifier(b.text == menu.texte_nouvelle, "passer à un autre bouton y renonce")
	b.grab_focus()
	b.pressed.emit()
	verifier(s.existe(), "il faut confirmer à nouveau")
	b.pressed.emit()
	verifier(not s.existe(), "un second appui efface la partie")
	finir()
