extends SceneTree
## Convertit woinux.glb (exporte de Blender par scripts/godot.py) en scene Godot native,
## modifiable dans l'editeur, en gardant les retouches deja faites :
##   personnage/woinux_genere.tscn  la scene tiree de Blender, refaite a chaque conversion ;
##   personnage/woinux.tscn         la scene utilisee par le jeu, heritee de la precedente : c'est
##                                  elle qu'on retouche dans l'editeur, et elle n'est jamais refaite ;
##   personnage/animations/*.tres   les animations et leur bibliotheque ;
##   personnage/materiaux/*.tres    les matieres (pelage, ventre, groin, yeux...) ;
##   personnage/maillages/*.res     les maillages, deformes par le squelette.
## Une animation, une matiere ou un maillage modifie dans l'editeur depuis la derniere conversion
## est garde tel quel (empreintes dans personnage/generation.cfg) ; les animations ajoutees a la
## bibliotheque dans l'editeur y restent. Avec « -- --forcer », tout est refait depuis Blender.
## Les tenues (noeuds Tenue_*) sont cachees : le noeud GardeRobe de la scene principale les montre.
##
##   godot --headless --path godot -s outils/importer_woinux.gd [-- --forcer]
##
## Ou, depuis Blender jusqu'a Godot en une commande : scripts/vers_godot.sh

const D := "res://personnage/"
const GENERE := D + "woinux_genere.tscn"
const SCENE := D + "woinux.tscn"
const EMPREINTES := D + "generation.cfg"

var deja := {}  # ressource importee -> fichier enregistre (ou garde), pour ne traiter chacune qu'une fois
var empreintes := ConfigFile.new()
var forcer := false
var gardes: PackedStringArray = []
var refaits := 0


func _initialize() -> void:
	forcer = "--forcer" in OS.get_cmdline_user_args()
	empreintes.load(EMPREINTES)
	for d in ["animations", "materiaux", "maillages"]:
		DirAccess.make_dir_recursive_absolute(D + d)
	var w: Node3D = (load("res://woinux.glb") as PackedScene).instantiate()
	w.name = "Woinux"
	w.scene_file_path = ""
	_localiser(w, w)
	_animations(w)
	var p := PackedScene.new()
	assert(p.pack(w) == OK)
	assert(ResourceSaver.save(p, GENERE) == OK)
	w.free()
	_scene_heritee()
	assert(empreintes.save(EMPREINTES) == OK)
	print("personnage : %d fichiers refaits depuis Blender, %d gardes (retouches dans l'editeur)%s" % [
		refaits, gardes.size(), "" if gardes.is_empty() else " :\n  " + "\n  ".join(gardes)])
	quit()


## Le fichier a-t-il ete modifie depuis qu'on l'a ecrit ? (sans empreinte : non, on le refait)
func _retouche(chemin: String) -> bool:
	if forcer or not FileAccess.file_exists(chemin) or not empreintes.has_section_key("empreintes", chemin):
		return false
	return FileAccess.get_md5(chemin) != empreintes.get_value("empreintes", chemin)


func _ecrire(r: Resource, chemin: String) -> void:
	assert(ResourceSaver.save(r, chemin) == OK, chemin)
	empreintes.set_value("empreintes", chemin, FileAccess.get_md5(chemin))
	refaits += 1


## Enregistre la copie d'une ressource importee, sauf si le fichier a ete retouche : on le garde.
func _sauver(r: Resource, chemin: String) -> Resource:
	if deja.has(r):
		return deja[r]
	if _retouche(chemin):
		gardes.append(chemin.trim_prefix(D))
	else:
		_ecrire(r.duplicate(), chemin)
	deja[r] = ResourceLoader.load(chemin, "", ResourceLoader.CACHE_MODE_REPLACE)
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


## Animations de Blender dans la bibliotheque, fusionnee avec celle deja en place : les animations
## ajoutees dans l'editeur y restent.
func _animations(w: Node) -> void:
	var ap: AnimationPlayer = w.find_child("AnimationPlayer")
	var chemin_bib := D + "animations/bibliotheque.tres"
	var bib: AnimationLibrary = null
	if FileAccess.file_exists(chemin_bib) and not forcer:
		bib = ResourceLoader.load(chemin_bib, "", ResourceLoader.CACHE_MODE_REPLACE)
	if bib == null:
		bib = AnimationLibrary.new()
	for nom in ap.get_animation_list():
		var a: Animation = ap.get_animation(nom).duplicate(true)
		var chemin := D + "animations/%s.tres" % String(nom).to_lower()
		if _retouche(chemin):
			gardes.append(chemin.trim_prefix(D))
		else:
			_ecrire(a, chemin)
		if bib.has_animation(nom):
			bib.remove_animation(nom)
		bib.add_animation(nom, ResourceLoader.load(chemin, "", ResourceLoader.CACHE_MODE_REPLACE))
	assert(ResourceSaver.save(bib, chemin_bib) == OK)
	for b in ap.get_animation_library_list():
		ap.remove_animation_library(b)
	ap.add_animation_library("", ResourceLoader.load(chemin_bib, "", ResourceLoader.CACHE_MODE_REPLACE))


## personnage/woinux.tscn herite de la scene generee ; on ne la cree que si elle manque, ou si
## c'est encore l'ancienne scene generee d'un bloc (avant cet outil).
func _scene_heritee() -> void:
	if FileAccess.file_exists(SCENE) and FileAccess.get_file_as_string(SCENE).contains(GENERE) and not forcer:
		return
	var f := FileAccess.open(SCENE, FileAccess.WRITE)
	f.store_string("[gd_scene format=3]\n\n[ext_resource type=\"PackedScene\" path=\"%s\" id=\"1_genere\"]\n\n" % GENERE
		+ "[node name=\"Woinux\" instance=ExtResource(\"1_genere\")]\n")
	f.close()
	print("personnage/woinux.tscn : scene heritee de woinux_genere.tscn, a retoucher dans l'editeur")
