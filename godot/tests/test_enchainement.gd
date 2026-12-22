extends "res://tests/base.gd"
## Enchainement (touche 0) : les animations de la liste « enchainement » se suivent dans l'ordre.

var vues: Array[String] = []


func etapes(n: int) -> void:
	limite = 60 * 120
	if n == 10:
		action("enchainement", true)
	elif n == 11:
		action("enchainement", false)
	elif n > 11:
		var nom: String = scene.anim.current_animation
		if nom != "" and (vues.is_empty() or vues[-1] != nom or scene.etape != _derniere):
			if vues.is_empty() or scene.etape != _derniere:
				vues.append(nom)
				_derniere = scene.etape
		if scene.etape == scene.enchainement.size() - 1 and vues.size() >= scene.enchainement.size():
			var attendu := Array(scene.enchainement)
			verifier(vues.slice(0, attendu.size()) == attendu, "ordre joué %s" % ", ".join(vues))
			verifier(scene.mode == scene.Mode.ENCHAINEMENT, "toujours en mode enchaînement")
			finir()

var _derniere := -1
