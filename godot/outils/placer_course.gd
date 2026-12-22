extends SceneTree
## Cree jeu/course.tscn : une boucle de fanions dans la foret autour de la clairiere,
## qui evite les arbres et la mare. Ensuite, chaque fanion se deplace dans l'editeur.
##
##   godot --headless --path godot -s outils/placer_course.gd
##
## Attention : le relancer ecrase jeu/course.tscn et donc les retouches faites dans l'editeur.

## Fanions : angle autour du centre (degres) et distance au centre. Depart et arrivee pres du chemin.
const PARCOURS := [[95.0, 9.0], [140.0, 14.0], [185.0, 19.0], [230.0, 16.0], [275.0, 21.0], [320.0, 17.0], [5.0, 23.0], [45.0, 15.0], [80.0, 9.5]]


func _initialize() -> void:
	var clairiere: Node3D = load("res://decor/clairiere.tscn").instantiate()
	var relief := Relief.new(clairiere)
	var obstacles: Array = clairiere.get_node("Arbres").get_children().map(func(a): return Vector2(a.position.x, a.position.z))
	obstacles += clairiere.get_node("Rochers").get_children().map(func(a): return Vector2(a.position.x, a.position.z))
	var mare: Vector3 = clairiere.get_node("Mare").position
	var racine := Node3D.new()
	racine.name = "Course"
	racine.set_script(load("res://jeu/course.gd"))
	var modele: PackedScene = load("res://jeu/objets/fanion.tscn")
	for i in PARCOURS.size():
		var a: float = deg_to_rad(PARCOURS[i][0])
		var r: float = PARCOURS[i][1]
		var p := Vector2(sin(a), cos(a)) * r
		for essai in 30:  # loin des troncs, des rochers et de la mare
			var libre := p.distance_to(Vector2(mare.x, mare.z)) > 3.5
			for o in obstacles:
				if o.distance_to(p) < 1.8:
					libre = false
			if libre:
				break
			p = p.rotated(deg_to_rad(4.0))
		var f: Node3D = modele.instantiate()
		f.name = "Fanion%d" % (i + 1)
		f.position = Vector3(p.x, relief.hauteur(p.x, p.y), p.y)
		racine.add_child(f)
		f.owner = racine
	var ps := PackedScene.new()
	ps.pack(racine)
	print("course -> ", ResourceSaver.save(ps, "res://jeu/course.tscn"))
	clairiere.free()
	racine.free()
	quit()
