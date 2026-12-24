class_name TenuesJoueurs
extends RefCounted
## Tenues et chapeaux ajoutes par les joueurs : chaque fichier .glb, .gltf ou .tscn du dossier
## (user://tenues) devient une piece de la garde-robe. Un fichier .cfg du meme nom peut la regler :
##
##   [tenue]
##   nom="Chapeau pointu"        ; nom dans la garde-robe (sinon le nom du fichier)
##   genre="chapeau"             ; chapeau (sur la tete) ou tenue
##   os="tete"                   ; os de Woinux qui la porte : tete, corps, aileron_D...
##   position=Vector3(0, 0.98, 0)
##   rotation=Vector3(0, 0, 0)   ; en degres
##   echelle=1.0
##
## Sans .cfg, c'est un chapeau pose sur la tete. Par securite, une scene .tscn
## n'est acceptee que si elle n'a que des noeuds visibles, sans script, animation ni autre scene, et un
## .cfg que s'il n'a que des valeurs simples (jeu/fichier_sur.gd). Un .glb garde tout.

const EXTENSIONS := ["glb", "gltf", "tscn"]

## Reglages par defaut selon le genre.
const DEFAUT := {
	"chapeau": {"os": "tete", "position": Vector3(0, 0.98, 0)},
	"tenue": {"os": "corps", "position": Vector3.ZERO},
}


## Liste des pieces trouvees : [{nom, genre, os, position, rotation, echelle, chemin}], par nom.
static func lister(dossier: String) -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	var d := DirAccess.open(dossier)
	if d == null:
		return r
	for f in d.get_files():
		if not f.get_extension().to_lower() in EXTENSIONS:
			continue
		var chemin := dossier.path_join(f)
		var c := ConfigFile.new()
		var cfg := chemin.get_basename() + ".cfg"
		if FileAccess.file_exists(cfg):
			if FichierSur.reglages(cfg):
				c.load(cfg)
			else:
				push_warning("Réglages de tenue refusés (autre chose que des valeurs simples) : %s" % cfg)
		var genre: String = c.get_value("tenue", "genre", "chapeau")
		if not DEFAUT.has(genre):
			genre = "chapeau"
		r.append({
			"nom": c.get_value("tenue", "nom", f.get_basename().replace("_", " ").capitalize()),
			"genre": genre,
			"os": c.get_value("tenue", "os", DEFAUT[genre]["os"]),
			"position": c.get_value("tenue", "position", DEFAUT[genre]["position"]),
			"rotation": c.get_value("tenue", "rotation", Vector3.ZERO),
			"echelle": float(c.get_value("tenue", "echelle", 1.0)),
			"chemin": chemin,
		})
	r.sort_custom(func(a, b): return a["nom"] < b["nom"])
	return r


## Charge le modele d'une piece (null si le fichier est illisible ou refuse).
static func charger(chemin: String) -> Node3D:
	var ext := chemin.get_extension().to_lower()
	if ext == "tscn":
		if not FichierSur.scene(chemin):
			push_warning("Tenue refusée (la scène contient autre chose que des nœuds visibles) : %s" % chemin)
			return null
		var s := ResourceLoader.load(chemin, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
		var n := s.instantiate() if s else null
		if n is Node3D:
			return n
		if n:
			n.free()
		return null
	var doc := GLTFDocument.new()
	var etat := GLTFState.new()
	if doc.append_from_file(chemin, etat) != OK:
		push_warning("Tenue illisible : %s" % chemin)
		return null
	return doc.generate_scene(etat) as Node3D
