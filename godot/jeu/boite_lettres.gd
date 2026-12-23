extends Node3D
## Boite aux lettres de la cabane : chaque matin, jusqu'a « par_jour » lettres (ressources Lettre
## du « dossier ») dont la condition est remplie y arrivent, et le drapeau se leve. E (Interaction
## enfant) lit la plus ancienne pas encore lue (panneau « lecteur », interface/lettre.tscn) ;
## un cadeau joint va au panier. Etat dans Partie.lettres (jour, recues, lues).

@export_dir var dossier := "res://jeu/lettres"
@export var par_jour := 1
@export var lecteur: NodePath = ^"../Interface/Lettre"
@export var poser := true
@export var texte_arrivee := "Du courrier dans la boîte aux lettres de la cabane !"
@export var texte_vide := "La boîte aux lettres est vide."
@export var texte_cadeau := "Joint à la lettre : %d %s."

var _t := 0.0


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): lire())
	if poser:
		_poser.call_deferred()


func _poser() -> void:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if r:
		global_position.y = r.position.y


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func toutes() -> Array[Lettre]:
	var l: Array[Lettre] = []
	if dossier == "":
		return l
	var noms := Array(ResourceLoader.list_directory(dossier))
	noms.sort()
	for f in noms:
		var x := load(dossier.path_join(f)) as Lettre
		if x:
			l.append(x)
	return l


func _id(x: Lettre) -> String:
	return x.resource_path.get_file().get_basename()


func _etat() -> Dictionary:
	var p := _partie()
	if p.lettres.is_empty():
		p.lettres = {"jour": -99, "recues": [], "lues": []}
	return p.lettres


func remplie(x: Lettre) -> bool:
	var p := _partie()
	if int(p.jour) < x.jour_min:
		return false
	var c := x.condition.split(":")
	match c[0]:
		"":
			return true
		"commande":
			return int(p.compteurs.get("commande:" + c[1], 0)) > 0
		"amitie":
			for h in get_tree().get_nodes_in_group("habitants"):
				if h.nom == c[1]:
					return h.niveau() >= int(c[2])
			return false
		"pas":
			return not p.ramasses.has(x.condition.substr(4))
		"objet":
			return p.objets.has(c[1])
	return false


func non_lues() -> Array[Lettre]:
	var e := _etat()
	var l: Array[Lettre] = []
	for x in toutes():
		if e["recues"].has(_id(x)) and not e["lues"].has(_id(x)):
			l.append(x)
	return l


## Le facteur passe : les lettres du jour arrivent.
func distribuer() -> void:
	var e := _etat()
	var p := _partie()
	e["jour"] = int(p.jour)
	var n := 0
	for x in toutes():
		if n >= par_jour:
			break
		if not e["recues"].has(_id(x)) and remplie(x):
			e["recues"].append(_id(x))
			n += 1
	if n > 0:
		p.annoncer(tr(texte_arrivee))


func lire() -> void:
	var p := _partie()
	var l := non_lues()
	if l.is_empty():
		p.annoncer(tr(texte_vide))
		return
	var x := l[0]
	_etat()["lues"].append(_id(x))
	var m := get_node_or_null(lecteur)
	if m and m.has_method("montrer"):
		m.montrer(x)
	if x.cadeau_nombre > 0:
		p.panier[x.cadeau] = p.panier.get(x.cadeau, 0) + x.cadeau_nombre
		p.change.emit()
		p.annoncer(tr(texte_cadeau) % [x.cadeau_nombre, p.nom(x.cadeau, x.cadeau_nombre)])


func _process(delta: float) -> void:
	_t += delta
	if _t < 1.0:
		return
	_t = 0.0
	var p := _partie()
	var h: float = p.heure
	if int(_etat()["jour"]) != int(p.jour) and h >= 7.0:  # le facteur passe le matin
		distribuer()
	var d := get_node_or_null("Drapeau") as Node3D
	if d:
		var cible := 0.0 if non_lues().size() > 0 else -PI / 2
		d.rotation.x = lerp_angle(d.rotation.x, cible, 0.5)
