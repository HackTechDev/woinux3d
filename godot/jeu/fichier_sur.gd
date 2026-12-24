class_name FichierSur
extends RefCounted
## Verifie qu'un fichier depose par un joueur (user://mods, user://tenues) ne contient que des
## donnees, avant de le confier a Godot : un .tres, un .tscn ou meme un .cfg peut sinon executer du
## code en se chargeant. On n'y cherche pas des mots interdits (ils s'ecrivent de bien des facons),
## on n'accepte que ce qui est connu : valeurs simples, balises et types permis, renvois permis.
## Tout le reste est refuse.

## Valeurs composees permises : Vector3(...), Color(...)... Jamais Object( ni Resource(.
const VALEURS: Array[StringName] = [&"Vector2", &"Vector2i", &"Vector3", &"Vector3i", &"Vector4", &"Rect2",
	&"Color", &"Quaternion", &"Basis", &"Transform2D", &"Transform3D", &"AABB", &"Plane", &"NodePath",
	&"PackedByteArray", &"PackedInt32Array", &"PackedInt64Array", &"PackedFloat32Array",
	&"PackedFloat64Array", &"PackedStringArray", &"PackedVector2Array", &"PackedVector3Array",
	&"PackedVector4Array", &"PackedColorArray"]
## Noeuds permis dans une tenue .tscn : ce qui se voit, rien qui agit sur le jeu.
const NOEUDS: Array[StringName] = [&"Node3D", &"Marker3D", &"MeshInstance3D", &"MultiMeshInstance3D",
	&"Sprite3D", &"Label3D", &"OmniLight3D", &"SpotLight3D", &"GPUParticles3D", &"CPUParticles3D",
	&"CSGBox3D", &"CSGSphere3D", &"CSGCylinder3D", &"CSGTorus3D", &"CSGPolygon3D", &"CSGMesh3D", &"CSGCombiner3D"]
## Ressources integrees permises dans une tenue .tscn.
const RESSOURCES: Array[StringName] = [&"ArrayMesh", &"BoxMesh", &"SphereMesh", &"CylinderMesh", &"CapsuleMesh",
	&"PrismMesh", &"TorusMesh", &"PlaneMesh", &"QuadMesh", &"TextMesh", &"TubeTrailMesh", &"RibbonTrailMesh", &"MultiMesh",
	&"StandardMaterial3D", &"ORMMaterial3D", &"ShaderMaterial", &"Shader", &"ParticleProcessMaterial",
	&"Image", &"ImageTexture", &"PortableCompressedTexture2D", &"Gradient", &"GradientTexture1D", &"GradientTexture2D",
	&"FastNoiseLite", &"NoiseTexture2D", &"Curve", &"CurveTexture", &"LabelSettings"]
## Fichiers du jeu (res://) auxquels une tenue .tscn peut renvoyer.
const EXTENSIONS: Array[StringName] = [&"png", &"jpg", &"jpeg", &"webp", &"svg", &"tres", &"res", &"gdshader"]
const ATTRIBUTS_NOEUD: Array[StringName] = [&"name", &"type", &"parent", &"index", &"owner", &"groups", &"unique_id", &"parent_id_path"]

var _texte := ""  # le fichier sans commentaires, chaque chaine remplacee par §numero
var _chaines: PackedStringArray = []


## Un .tres (mod) : une seule ressource, sans ressource integree, dont les renvois sont tous dans
## « fichiers » ou sont des .tres des « dossiers ».
static func ressource(chemin: String, fichiers: PackedStringArray, dossiers: PackedStringArray) -> bool:
	var f := FichierSur.new()
	return f._lire(chemin) and f._ressource(fichiers, dossiers)


## Un .tscn (tenue) : des noeuds visibles, sans script, connexion ni autre scene.
static func scene(chemin: String) -> bool:
	var f := FichierSur.new()
	return f._lire(chemin) and f._scene()


## Un .cfg : rien que des valeurs simples.
static func reglages(chemin: String) -> bool:
	var f := FichierSur.new()
	return f._lire(chemin) and f._valeurs([])


func _lire(chemin: String) -> bool:
	# a cote du fichier, un .remap ou un .import enverrait Godot en charger un autre
	for ext in [".remap", ".import"]:
		if FileAccess.file_exists(chemin + ext):
			return false
	var octets := FileAccess.get_file_as_bytes(chemin)
	var brut := octets.get_string_from_utf8()
	if octets.is_empty() or brut.to_utf8_buffer() != octets:  # vide, ou octets que Godot lirait autrement
		return false
	var re := RegEx.create_from_string("(?s)\"((?:[^\"\\\\]++|\\\\.)*+)\"|;[^\\n]*+")
	var morceaux := PackedStringArray()
	var ici := 0
	for m in re.search_all(brut):
		morceaux.append(brut.substr(ici, m.get_start() - ici))
		if m.get_string().begins_with(";"):
			morceaux.append(" ")
		else:
			morceaux.append("§%d " % _chaines.size())
			_chaines.append(m.get_string(1))
		ici = m.get_end()
	morceaux.append(brut.substr(ici))
	# hors des chaines : de l'ASCII ordinaire, sans guillemet orphelin ni echappement
	for i in range(0, morceaux.size(), 2):
		if RegEx.create_from_string("[^\\t\\r\\n -~]|[\"\\\\]").search(morceaux[i]):
			return false
	_texte = "".join(morceaux)
	return true


## Toutes les valeurs composees, Nom(...), sont-elles permises ?
func _valeurs(en_plus: Array[StringName]) -> bool:
	for m in RegEx.create_from_string("([A-Za-z_]\\w*)\\s*\\(").search_all(_texte):
		var n := StringName(m.get_string(1))
		if not (VALEURS.has(n) or en_plus.has(n)):
			return false
	return true


## Les balises [nom attribut=valeur ...], ou qu'elles soient : [{"nom", "attributs"}]. Une valeur
## est une chaine, ou null si elle est d'une autre sorte.
func _balises() -> Array[Dictionary]:
	var l: Array[Dictionary] = []
	for m in RegEx.create_from_string("\\[\\s*(gd_\\w+|ext_resource|sub_resource|resource|node|connection|editable)\\b([^\\]]*)").search_all(_texte):
		var a := {}
		for v in RegEx.create_from_string("(\\w+)\\s*=\\s*(?:§(\\d+))?").search_all(m.get_string(2)):
			var cle := v.get_string(1)
			var valeur = _chaines[int(v.get_string(2))] if v.get_string(2) != "" else null
			if a.has(cle) or (valeur != null and valeur.contains("\\")):
				a["?"] = true  # attribut en double ou echappe : personne n'en a besoin
			a[cle] = valeur
		l.append({"nom": m.get_string(1), "attributs": a})
	return l


## Chemin d'un renvoi [ext_resource], ou "" s'il est louche.
func _renvoi(a: Dictionary) -> String:
	var c = a.get("path")
	if not c is String or not c.begins_with("res://") or c.contains(".."):
		return ""
	if a.has("uid"):  # l'uid passe avant le chemin : il doit designer le meme fichier
		if not a["uid"] is String:
			return ""
		var id := ResourceUID.text_to_id(a["uid"])
		if id != ResourceUID.INVALID_ID and ResourceUID.has_id(id) and ResourceUID.get_id_path(id) != c:
			return ""
	return c


func _ressource(fichiers: PackedStringArray, dossiers: PackedStringArray) -> bool:
	if not _texte.begins_with("[gd_resource") or not _valeurs([&"ExtResource", &"Array", &"Dictionary"]):
		return false
	for b in _balises():
		var a: Dictionary = b["attributs"]
		if a.has("?"):
			return false
		match b["nom"]:
			"gd_resource":
				if a.get("type") != &"Resource":
					return false
			"ext_resource":
				var c := _renvoi(a)
				var ok := fichiers.has(c)
				for d in dossiers:
					ok = ok or (c.begins_with(d) and c.get_extension() == "tres")
				if not ok:
					return false
			"resource":
				pass
			_:
				return false
	return true


func _scene() -> bool:
	if not _texte.begins_with("[gd_scene") or not _valeurs([&"ExtResource", &"SubResource", &"Array", &"Dictionary"]):
		return false
	for b in _balises():
		var a: Dictionary = b["attributs"]
		if a.has("?"):
			return false
		match b["nom"]:
			"gd_scene":
				pass
			"ext_resource":
				if not EXTENSIONS.has(StringName(_renvoi(a).get_extension().to_lower())):
					return false
			"sub_resource":
				if not RESSOURCES.has(StringName(str(a.get("type")))):
					return false
			"node":
				if not NOEUDS.has(StringName(str(a.get("type")))):
					return false
				for k in a:
					if not ATTRIBUTS_NOEUD.has(StringName(k)):
						return false
			_:
				return false
	return true
