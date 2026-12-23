extends "res://tests/base.gd"
## Woinux a ses modificateurs de squelette (l'editeur les a deja perdus en reenregistrant
## main.tscn) : le regard (jeu/regard.gd) et les expressions du visage (jeu/expressions.gd).


func etapes(n: int) -> void:
	var sk := scene.get_node("Joueur/Woinux/Squelette/Skeleton3D")
	match n:
		1:
			verifier(sk.get_node_or_null("Regard") != null, "Woinux a son regard")
			var e := sk.get_node_or_null("Expressions")
			verifier(e != null, "Woinux a ses expressions")
			if e:
				e.exprimer("joie", 1.0)
		10:
			var e := sk.get_node_or_null("Expressions")
			verifier(e != null and e.actuelle == "joie", "une expression se joue")
			finir()
