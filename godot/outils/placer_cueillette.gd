extends SceneTree
## Cree jeu/cueillette.tscn : glands et chataignes au pied des feuillus, quelques truffes.
## Chaque objet est ensuite un noeud a deplacer, dupliquer ou supprimer dans l'editeur.
##
##   godot --headless --path godot -s outils/placer_cueillette.gd
##
## Attention : le relancer ecrase jeu/cueillette.tscn et donc les retouches faites dans l'editeur.

const GRAINE := 1871
const PORTEE := 34.0  # pas d'objet au-dela : Woinux ne va pas plus loin que 40


func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = GRAINE
	var clairiere: Node3D = load("res://decor/clairiere.tscn").instantiate()
	var relief := Relief.new(clairiere)
	var racine := Node3D.new()
	racine.name = "Cueillette"
	var scenes := {}
	for s in ["gland", "chataigne", "truffe"]:
		scenes[s] = load("res://jeu/objets/%s.tscn" % s)
	var compte := {"gland": 0, "chataigne": 0, "truffe": 0}
	var arbres: Array = clairiere.get_node("Arbres").get_children().filter(func(a): return String(a.name).begins_with("Feuillu") and Vector2(a.position.x, a.position.z).length() < PORTEE)
	arbres.sort_custom(func(a, b): return Vector2(a.position.x, a.position.z).length() < Vector2(b.position.x, b.position.z).length())
	for k in arbres.size():
		var a: Node3D = arbres[k]
		# sous chaque feuillu : un ou deux glands, une chataigne sur deux arbres, une truffe sur cinq
		var sortes := ["gland"]
		if rng.randf() < 0.5: sortes.append("gland")
		if k % 2 == 0: sortes.append("chataigne")
		if k % 5 == 2: sortes.append("truffe")
		for s in sortes:
			var ang := rng.randf() * TAU
			var r := rng.randf_range(0.9, 2.2)
			var p := Vector3(a.position.x + cos(ang) * r, 0, a.position.z + sin(ang) * r)
			p.y = relief.hauteur(p.x, p.z)
			compte[s] += 1
			var o: Node3D = scenes[s].instantiate()
			o.name = "%s%d" % [String(s).capitalize(), compte[s]]
			o.position = p
			racine.add_child(o)
			o.owner = racine
	var ps := PackedScene.new()
	ps.pack(racine)
	print("cueillette : ", compte, " sous ", arbres.size(), " feuillus -> ", ResourceSaver.save(ps, "res://jeu/cueillette.tscn"))
	clairiere.free()
	racine.free()
	quit()
