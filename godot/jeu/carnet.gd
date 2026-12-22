class_name Carnet
extends Node
## Carnet de nature : chaque photo (noeud Photo) ajoute au carnet les especes visibles a l'image,
## assez pres de la camera. Les especes sont les ressources « especes » (jeu/carnet/*.tres) ; ce
## qui a ete photographie est garde dans Partie.carnet (et dans la sauvegarde). Les especes sans
## « prefixe » ne se photographient pas : elles entrent au carnet autrement (les poissons, a la peche).

@export var especes: Array[Espece] = []
@export var photo: NodePath = ^"../Photo"
## Ou chercher les sujets.
@export var racine: NodePath = ^".."
## Un sujet compte s'il est a moins de cette distance de la camera, et dans le champ.
@export var distance_max := 14.0


func _ready() -> void:
	var p := get_node_or_null(photo)
	if p and p.has_signal("prise"):
		p.prise.connect(func(_chemin): photographier())


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func trouvees() -> int:
	return especes.filter(func(e): return _partie().carnet.has(e.resource_path.get_file().get_basename())).size()


## Les especes a l'image ; les nouvelles sont ajoutees au carnet et annoncees. Renvoie leurs noms.
func photographier() -> PackedStringArray:
	var cam := get_viewport().get_camera_3d()
	var r := get_node_or_null(racine)
	var nouvelles: PackedStringArray = []
	if cam == null or r == null:
		return nouvelles
	for e in especes:
		var id := e.resource_path.get_file().get_basename()
		if e.prefixe == "" or _partie().carnet.has(id):
			continue
		if _en_vue(r, e.prefixe, cam):
			_partie().carnet.append(id)
			nouvelles.append(tr(e.nom))
			_partie().decouvrir("espece_" + id, e.nom, e.fiche)
	if not nouvelles.is_empty():
		_partie().change.emit()
		var quoi := tr(" et ").join(nouvelles) if nouvelles.size() <= 2 else tr("%d nouvelles espèces") % nouvelles.size()
		_partie().annoncer(tr("Carnet de nature : %s (%d/%d)") % [quoi, trouvees(), especes.size()])
	return nouvelles


func _en_vue(n: Node, prefixe: String, cam: Camera3D) -> bool:
	for c in n.get_children():
		if c is Node3D and String(c.name).begins_with(prefixe) and (c as Node3D).is_visible_in_tree():
			if c is MultiMeshInstance3D:
				var mm := (c as MultiMeshInstance3D).multimesh
				for i in mini(mm.instance_count, 4000):
					if _visible(c.global_transform * mm.get_instance_transform(i).origin, cam):
						return true
			elif _visible((c as Node3D).global_position, cam):
				return true
		if c.get_child_count() and _en_vue(c, prefixe, cam):
			return true
	return false


func _visible(p: Vector3, cam: Camera3D) -> bool:
	return cam.global_position.distance_to(p) < distance_max and cam.is_position_in_frustum(p) and not cam.is_position_behind(p)
