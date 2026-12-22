extends SceneTree
## Convertit woinux.glb (exporte de Blender par scripts/godot.py) en scene Godot native,
## modifiable dans l'editeur : personnage/woinux.tscn, avec
##   personnage/animations/*.tres  les animations (Repos, Saluer, Marcher, Spectacle) et leur bibliotheque,
##   personnage/materiaux/*.tres   les matieres (brun, ventre, groin, yeux...),
##   personnage/maillages/*.res    les maillages, deformes par le squelette.
## Les tenues (noeuds Tenue_*) sont cachees : le noeud GardeRobe de la scene principale les montre.
##
##   godot --headless --path godot -s outils/importer_woinux.gd
##
## Attention : relancer ce script ecrase personnage/ et donc les retouches faites dans l'editeur.

const D := "res://personnage/"

var deja := {}  # ressource importee -> copie enregistree, pour ne sauver chaque ressource qu'une fois


func _initialize() -> void:
	for d in ["animations", "materiaux", "maillages"]:
		DirAccess.make_dir_recursive_absolute(D + d)
	var w: Node3D = (load("res://woinux.glb") as PackedScene).instantiate()
	w.name = "Woinux"
	w.scene_file_path = ""
	_localiser(w, w)
	_animations(w)
	var p := PackedScene.new()
	assert(p.pack(w) == OK)
	assert(ResourceSaver.save(p, D + "woinux.tscn") == OK)
	w.free()
	print("personnage enregistre dans ", D)
	quit()


func _sauver(r: Resource, chemin: String) -> Resource:
	if deja.has(r):
		return deja[r]
	var copie := r.duplicate()
	assert(ResourceSaver.save(copie, chemin) == OK, chemin)
	deja[r] = load(chemin)
	return deja[r]


## Donne chaque noeud a la scene et remplace maillages et matieres importes par des fichiers modifiables.
func _localiser(n: Node, racine: Node) -> void:
	for c in n.get_children():
		c.owner = racine
		c.scene_file_path = ""
		if c is MeshInstance3D:
			if String(c.name).begins_with("Tenue_"):
				c.visible = false
			var m: Mesh = c.mesh
			for i in m.get_surface_count():
				var mat := m.surface_get_material(i)
				if mat:
					m.surface_set_material(i, _sauver(mat, D + "materiaux/%s.tres" % mat.resource_name.to_snake_case()))
			c.mesh = _sauver(m, D + "maillages/%s.res" % String(c.name).to_snake_case())
		_localiser(c, racine)


func _animations(w: Node) -> void:
	var ap: AnimationPlayer = w.find_child("AnimationPlayer")
	var bib := AnimationLibrary.new()
	for nom in ap.get_animation_list():
		var a: Animation = ap.get_animation(nom).duplicate(true)
		assert(ResourceSaver.save(a, D + "animations/%s.tres" % String(nom).to_lower()) == OK)
		bib.add_animation(nom, load(D + "animations/%s.tres" % String(nom).to_lower()))
	assert(ResourceSaver.save(bib, D + "animations/bibliotheque.tres") == OK)
	for b in ap.get_animation_library_list():
		ap.remove_animation_library(b)
	ap.add_animation_library("", load(D + "animations/bibliotheque.tres"))
