extends SceneTree
## Repartit dans la foret ce que Woinux peut pousser (jeu/roulants.tscn) : des pommes de pin au
## pied des epiceas et des cailloux ronds dans la clairiere et au bord du ruisseau, pres du gue.
## Chaque objet est un noeud a deplacer, copier ou effacer dans l'editeur.
##
##   godot --headless --path godot -s outils/placer_roulants.gd
##
## Relancer ce script ecrase jeu/roulants.tscn et donc les retouches faites dans l'editeur.

const RUISSEAU_X := [-12.0, -7.0, 12.0, 17.0, 24.0]


func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 38
	var clairiere: Node3D = (load("res://decor/clairiere.tscn") as PackedScene).instantiate()
	var relief := Relief.new(clairiere)
	var pomme: PackedScene = load("res://jeu/objets/pomme_de_pin.tscn")
	var caillou: PackedScene = load("res://jeu/objets/caillou_roulant.tscn")
	var r := Node3D.new()
	r.name = "Roulants"
	var k := 0
	for a in clairiere.get_node("Arbres").get_children():
		if not String(a.name).begins_with("Epicea") or Vector2(a.position.x, a.position.z).length() > 30.0:
			continue
		for i in rng.randi_range(0, 2):
			var d := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(1.0, 2.2)
			k += 1
			_poser(r, pomme, "PommeDePin%d" % k, relief, a.position.x + d.x, a.position.z + d.y, 0.12, rng)
	var c := 0
	for p in [Vector2(-3, 6), Vector2(6, 9), Vector2(-10, -7), Vector2(11, -2), Vector2(2, -11)]:
		c += 1
		_poser(r, caillou, "Caillou%d" % c, relief, p.x, p.y, 0.3, rng)
	for x in RUISSEAU_X:  # au bord de l'eau, cote clairiere : a pousser dans le ruisseau
		c += 1
		var z: float = 43.0 + 2.5 * sin((x - 3.0) * 0.09) - 2.6
		_poser(r, caillou, "Caillou%d" % c, relief, x, z, 0.3, rng)
	var p := PackedScene.new()
	assert(p.pack(r) == OK)
	assert(ResourceSaver.save(p, "res://jeu/roulants.tscn") == OK)
	print("%d pommes de pin et %d cailloux dans jeu/roulants.tscn" % [k, c])
	r.free()
	clairiere.free()
	quit()


func _poser(r: Node3D, modele: PackedScene, nom: String, relief: Relief, x: float, z: float, h: float, rng: RandomNumberGenerator) -> void:
	var n: Node3D = modele.instantiate()
	n.name = nom
	n.position = Vector3(x, relief.hauteur(x, z) + h, z)
	n.rotation = Vector3(PI / 2.0 if n is RigidBody3D and nom.begins_with("Pomme") else 0.0, rng.randf() * TAU, 0.0)
	var s := rng.randf_range(0.8, 1.25)
	(n.get_node("Modele") as Node3D).scale = Vector3.ONE * s
	r.add_child(n)
	n.owner = r
	for e in n.get_children():
		e.owner = r
