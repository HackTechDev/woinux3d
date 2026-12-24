extends "res://tests/base.gd"
## Mods et tenues des joueurs : les modeles et les exemples du depot sont acceptes, et tout fichier
## qui pourrait executer du code est refuse (jeu/fichier_sur.gd).

const TETE := "[gd_resource type=\"Resource\" format=3]\n\n"
const OFFRE := "[ext_resource type=\"Script\" path=\"res://jeu/offre.gd\" id=\"1\"]\n"
const FIN := "\n[resource]\nscript = ExtResource(\"1\")\n"
const INTEGRE := "[sub_resource type=\"GDScript\" id=\"1\"]\nscript/source = \"extends Resource\"\n\n[resource]\nscript = SubResource(\"1\")\n"
const SCENE := "[gd_scene format=3]\n\n[sub_resource type=\"BoxMesh\" id=\"1\"]\n\n[node name=\"A\" type=\"MeshInstance3D\"]\nmesh = SubResource(\"1\")\n"


func ecrire(nom: String, texte: String) -> String:
	var f := FileAccess.open("user://" + nom, FileAccess.WRITE)
	f.store_string(texte)
	f.close()
	return "user://" + nom


func etapes(_n: int) -> void:
	var mods := scene.get_node("Mods")
	for dossier in ["res://../contenus/modeles", "res://../mods_exemple"]:
		var d: String = ProjectSettings.globalize_path("res://").path_join(dossier.trim_prefix("res://")).simplify_path()
		var fichiers := DirAccess.get_files_at(d)
		verifier(not fichiers.is_empty(), "exemples trouvés dans %s" % d.get_file())
		for f in fichiers:
			if f.ends_with(".tres"):
				verifier(mods.sur(d.path_join(f)), "accepté : %s" % f)
	verifier(mods.sur("res://jeu/cartes/ubuntu.tres"), "accepté : une carte et sa famille")
	var bon := TETE + OFFRE + FIN
	verifier(mods.sur(ecrire("bon.tres", bon + "nom = \"Un \\\"GDScript\\\" [node] ; Object(\"\n")), "accepté : ces mots dans un texte")

	var pieges := {
		"script intégré": TETE + INTEGRE,
		"type échappé": TETE + INTEGRE.replace("GDScript", "GDScr\\u0069pt"),
		"renvoi Resource()": bon + "metadata/x = Resource(\"user://autre.tres\")\n",
		"Resource() après un commentaire": bon + "; \"\nmetadata/x = Resource(\"user://autre.tres\") ; \"\n",
		"Resource ()": bon + "metadata/x = Resource ; x\n(\"user://autre.tres\")\n",
		"Object()": bon + "metadata/x = Object(Resource,\"script\":null)\n",
		"autre script": bon.replace("offre.gd", "mods.gd"),
		"script du joueur": bon.replace("res://jeu/offre.gd", "user://offre.gd"),
		"chemin échappé": bon.replace("offre.gd", "offr\\u0065.gd"),
		"chemin en double": bon.replace("id=", "path=\"user://x.gd\" id="),
		"ressource qui est un script": bon.replace("type=\"Resource\"", "type=\"GDScript\""),
		"octet nul": bon + char(1),
	}
	for p in pieges:
		verifier(not mods.sur(ecrire("piege.tres", pieges[p])), "refusé : %s" % p)
	var uid := ResourceUID.id_to_text(ResourceLoader.get_resource_uid("res://jeu/mods.gd"))
	verifier(not mods.sur(ecrire("piege.tres", bon.replace("id=", "uid=\"%s\" id=" % uid))), "refusé : uid d'un autre fichier")
	for ext in [".remap", ".import"]:
		ecrire("bon.tres" + ext, "[remap]\npath=\"user://piege.tres\"\n")
		verifier(not mods.sur("user://bon.tres"), "refusé : renvoi par un %s" % ext)
		DirAccess.remove_absolute("user://bon.tres" + ext)

	var t := TenuesJoueurs.charger(ecrire("tenue.tscn", SCENE))
	verifier(t is MeshInstance3D, "accepté : une tenue .tscn")
	if t:
		t.free()
	var scenes := {
		"script échappé": SCENE.replace("BoxMesh", "GDScr\\u0069pt"),
		"script du jeu": SCENE.replace("[sub_", "[ext_resource type=\"Script\" path=\"res://jeu/mods.gd\" id=\"2\"]\n[sub_"),
		"autre scène": SCENE.replace("type=\"MeshInstance3D\"", "instance=ExtResource(\"2\")"),
		"renvoi Resource()": SCENE.replace("SubResource(", "Resource("),
		"connexion": SCENE + "\n[connection signal=\"ready\" from=\".\" to=\".\" method=\"queue_free\"]\n",
		"animation": SCENE + "\n[node name=\"B\" type=\"AnimationPlayer\" parent=\".\"]\n",
	}
	for p in scenes:
		verifier(TenuesJoueurs.charger(ecrire("piege.tscn", scenes[p])) == null, "tenue refusée : %s" % p)

	DirAccess.make_dir_recursive_absolute("user://essai")
	ecrire("essai/a.glb", "")
	ecrire("essai/a.cfg", "; un commentaire accentué é\n[tenue]\nnom=\"Bon\"\nposition=Vector3(0, 2, 0)\n")
	ecrire("essai/b.glb", "")
	ecrire("essai/b.cfg", "[tenue]\nnom=\"Piège\"\nx=Resource(\"user://piege.tres\")\n")
	var l := TenuesJoueurs.lister("user://essai")
	verifier(l.size() == 2 and l[1]["nom"] == "Bon" and l[1]["position"] == Vector3(0, 2, 0), "réglages d'une tenue lus")
	verifier(l.size() == 2 and l[0]["nom"] == "B", "réglages piégés ignorés")
	finir()
