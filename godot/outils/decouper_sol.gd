extends SceneTree
## Decoupe le sol de la clairiere (decor/modeles/sol.res, une grille d'un seul tenant) en DALLES x
## DALLES morceaux, enregistres dans decor/sol_dalles.scn et instancies sous le noeud Sol de
## decor/clairiere.tscn. Chaque dalle n'est dessinee que si elle est dans le champ de la camera,
## et seules les dalles proches d'une lumiere (feu de camp, lanterne) sont redessinees pour
## elle : en rendu Compatibilite (version web), chaque lumiere ponctuelle redessine les objets
## qu'elle touche, et le sol entier l'etait a chaque fois. Les sommets, normales et couleurs sont
## repris tels quels : pas de couture entre les dalles. Le sol ne projette pas d'ombre (il ne
## fait que la recevoir), ce qui l'ote des passes d'ombre du soleil.
##
##   godot --headless --path godot -s outils/decouper_sol.gd
##
## A relancer apres outils/generer_decor.gd, qui recree sol.res et le noeud Sol.

const SOURCE := "res://decor/modeles/sol.res"
const SORTIE := "res://decor/sol_dalles.scn"
const CLAIRIERE := "res://decor/clairiere.tscn"
const DALLES := 8


func _initialize() -> void:
	var m: ArrayMesh = load(SOURCE)
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var no: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var co: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var cote := int(round(sqrt(v.size())))  # sommets par cote (n + 1)
	var n := cote - 1
	assert(cote * cote == v.size() and n % DALLES == 0, "grille inattendue")
	var k := n / DALLES
	var materiau := m.surface_get_material(0)
	var racine := Node3D.new()
	racine.name = "Dalles"
	for tj in DALLES:
		for ti in DALLES:
			var sv := PackedVector3Array()
			var sn := PackedVector3Array()
			var sc := PackedColorArray()
			for j in k + 1:
				for i in k + 1:
					var s := (tj * k + j) * cote + ti * k + i
					sv.append(v[s])
					sn.append(no[s])
					sc.append(co[s])
			var idx := PackedInt32Array()
			for j in k:
				for i in k:
					var b := j * (k + 1) + i
					idx.append_array([b, b + 1, b + k + 1, b + 1, b + k + 2, b + k + 1])
			var arr := []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = sv
			arr[Mesh.ARRAY_NORMAL] = sn
			arr[Mesh.ARRAY_COLOR] = sc
			arr[Mesh.ARRAY_INDEX] = idx
			var dm := ArrayMesh.new()
			dm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			dm.surface_set_material(0, materiau)
			var mi := MeshInstance3D.new()
			mi.name = "Dalle_%d_%d" % [ti, tj]
			mi.mesh = dm
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			racine.add_child(mi)
			mi.owner = racine
	var ps := PackedScene.new()
	ps.pack(racine)
	ResourceSaver.save(ps, SORTIE)
	racine.free()
	_brancher()
	print("Sol découpé en %d dalles : %s" % [DALLES * DALLES, SORTIE])
	quit()


## Dans clairiere.tscn : le noeud Sol perd son maillage d'un tenant et recoit les dalles.
func _brancher() -> void:
	var t := FileAccess.get_file_as_string(CLAIRIERE)
	if t.contains(SORTIE):
		return
	var re := RegEx.create_from_string("\\[ext_resource type=\"ArrayMesh\" path=\"" + SOURCE + "\" id=\"([^\"]+)\"\\]\\n")
	var r := re.search(t)
	if r:
		t = t.replace(r.get_string(0), "")
		t = t.replace("[node name=\"Sol\" type=\"MeshInstance3D\" parent=\".\"", "[node name=\"Sol\" type=\"Node3D\" parent=\".\"")
		t = RegEx.create_from_string("(\\[node name=\"Sol\" type=\"Node3D\"[^\\n]*\\n)mesh = ExtResource\\(\"" + r.get_string(1) + "\"\\)\\n").sub(t, "$1")
	t = t.replace("[gd_scene format=3]\n\n", "[gd_scene format=3]\n\n[ext_resource type=\"PackedScene\" path=\"" + SORTIE + "\" id=\"1_sol_dalles\"]\n")
	t = t.replace("[node name=\"Collision\" type=\"StaticBody3D\" parent=\"Sol\"", "[node name=\"Dalles\" parent=\"Sol\" instance=ExtResource(\"1_sol_dalles\")]\n\n[node name=\"Collision\" type=\"StaticBody3D\" parent=\"Sol\"")
	var f := FileAccess.open(CLAIRIERE, FileAccess.WRITE)
	f.store_string(t)
