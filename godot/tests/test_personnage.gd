extends "res://tests/base.gd"
## Woinux a ses modificateurs de squelette (l'editeur les a deja perdus en reenregistrant
## main.tscn) : le regard (jeu/regard.gd) et les expressions du visage (jeu/expressions.gd).
## Tux a ses roles : le compagnon de passage (jeu/tux.gd), le libraire (jeu/tux_libraire.gd) et le
## rival de la luge (perdu lui aussi par l'editeur, 9a0b8ef).


func etapes(n: int) -> void:
	var sk := scene.get_node("Joueur/Woinux/Squelette/Skeleton3D")
	match n:
		1:
			verifier(sk.get_node_or_null("Regard") != null, "Woinux a son regard")
			var e := sk.get_node_or_null("Expressions")
			verifier(e != null, "Woinux a ses expressions")
			if e:
				e.exprimer("joie", 1.0)
			var t := scene.get_node("Animaux/Tux")
			verifier("chemin" in t and "etat" in t, "Tux compagnon de passage")
			verifier(scene.get_node("LibrairieTux").has_method("ouvrir"), "Tux libraire")
			verifier(scene.has_node("PisteLuge/Course/Rival"), "Tux rival de la course de luge")
		10:
			var e := sk.get_node_or_null("Expressions")
			verifier(e != null and e.actuelle == "joie", "une expression se joue")
			finir()
