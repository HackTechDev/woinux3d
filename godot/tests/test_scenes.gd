extends "res://tests/base.gd"
## Toutes les scenes des lieux et de l'interface se chargent et s'instancient.


func etapes(n: int) -> void:
	if n != 0:
		return
	for dossier in ["res://lieux", "res://interface", "res://jeu", "res://jeu/objets", "res://jeu/animaux"]:
		for f in DirAccess.get_files_at(dossier):
			if f.ends_with(".tscn"):
				var s := load(dossier.path_join(f)) as PackedScene
				var n2 := s.instantiate() if s else null
				verifier(n2 != null, "%s/%s" % [dossier.get_file(), f])
				if n2:
					n2.free()
	finir()
