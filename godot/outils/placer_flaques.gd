extends SceneTree
## Cree jeu/flaques.tscn : des flaques dans les ornieres du chemin et au bord de la mare, montrees
## quand il a plu (noeud Meteo). Ensuite, chaque flaque se deplace dans l'editeur.
##
##   godot --headless --path godot -s outils/placer_flaques.gd
##
## Attention : le relancer ecrase jeu/flaques.tscn et donc les retouches faites dans l'editeur.


## Abscisse du chemin a la profondeur z (comme outils/generer_decor.gd).
func chemin_x(z: float) -> float:
	return 2.4 * sin(-z * 0.13) + 0.6 * sin(-z * 0.37)


func _initialize() -> void:
	var clairiere: Node3D = load("res://decor/clairiere.tscn").instantiate()
	var relief := Relief.new(clairiere)
	var mare: Vector3 = clairiere.get_node("Mare").position
	var racine := Node3D.new()
	racine.name = "Flaques"
	var modele: PackedScene = load("res://jeu/objets/flaque.tscn")
	var places: Array[Vector3] = []
	for z in [-9.0, -14.5, -19.0, -24.5, -29.0, -34.0]:
		places.append(Vector3(chemin_x(z) + 0.3 * sin(z), 0, z))
	for a in [200.0, 250.0, 320.0]:
		places.append(mare + Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a))) * 2.6)
	for i in places.size():
		var p := places[i]
		var f: Node3D = modele.instantiate()
		f.name = "Flaque%d" % (i + 1)
		f.position = Vector3(p.x, relief.hauteur(p.x, p.z) + 0.03, p.z)
		f.rotation.y = i * 1.3
		racine.add_child(f)
		f.owner = racine
	var ps := PackedScene.new()
	ps.pack(racine)
	print("flaques -> ", ResourceSaver.save(ps, "res://jeu/flaques.tscn"))
	clairiere.free()
	racine.free()
	quit()
