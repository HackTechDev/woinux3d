extends SceneTree
## Cree jeu/animaux.tscn : papillons, oiseaux, une grenouille sur un nenuphar, un ecureuil au pied
## du feuillu le plus proche et Tux de passage. Ensuite, chaque animal se deplace dans l'editeur.
##
##   godot --headless --path godot -s outils/placer_animaux.gd
##
## Attention : le relancer ecrase jeu/animaux.tscn et donc les retouches faites dans l'editeur.

const GRAINE := 42
const D := "res://jeu/animaux/"


func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = GRAINE
	var clairiere: Node3D = load("res://decor/clairiere.tscn").instantiate()
	var relief := Relief.new(clairiere)
	var racine := Node3D.new()
	racine.name = "Animaux"
	var mare: Vector3 = clairiere.get_node("Mare").position
	var poser := func(scene: String, nom: String, p: Vector3, lacet := 0.0, hauteur := INF) -> void:
		var a: Node3D = load(D + scene).instantiate()
		a.name = nom
		a.position = Vector3(p.x, relief.hauteur(p.x, p.z) if hauteur == INF else hauteur, p.z)
		a.rotation.y = lacet
		racine.add_child(a)
		a.owner = racine
	for i in 8:
		var a := rng.randf() * TAU
		var r := rng.randf_range(3.0, 10.0)
		poser.call("papillon.tscn", "Papillon%d" % (i + 1), Vector3(cos(a) * r, 0, sin(a) * r))
	for i in 4:
		var a := rng.randf() * TAU
		var r := rng.randf_range(4.0, 9.0)
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		if p.distance_to(Vector3(mare.x, 0, mare.z)) < 3.0:
			p = -p
		poser.call("oiseau.tscn", "Oiseau%d" % (i + 1), p, rng.randf() * TAU)
	var nenuphar: Node3D = clairiere.get_node("Mare/Nenuphar2")
	var pn := mare + nenuphar.position
	poser.call("grenouille.tscn", "Grenouille", pn, atan2(-nenuphar.position.x, -nenuphar.position.z), mare.y + nenuphar.position.y + 0.02)
	var feuillus: Array = clairiere.get_node("Arbres").get_children().filter(func(t): return String(t.name).begins_with("Feuillu"))
	feuillus.sort_custom(func(a, b): return Vector2(a.position.x, a.position.z).length() < Vector2(b.position.x, b.position.z).length())
	var arbre: Node3D = feuillus[0]
	var vers_centre := -Vector3(arbre.position.x, 0, arbre.position.z).normalized()
	var pe := arbre.position + vers_centre * 0.55
	poser.call("ecureuil.tscn", "Ecureuil", pe, atan2(vers_centre.x, vers_centre.z))
	poser.call("tux.tscn", "Tux", Vector3(-24, 0, 6))
	var ps := PackedScene.new()
	ps.pack(racine)
	print("animaux -> ", ResourceSaver.save(ps, "res://jeu/animaux.tscn"), "  ecureuil au pied de ", arbre.name, " en ", arbre.position)
	clairiere.free()
	racine.free()
	quit()
