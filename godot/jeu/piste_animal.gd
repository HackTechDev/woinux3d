@tool
extends Path3D
## Piste d'empreintes d'un animal : des empreintes (scene « empreinte ») posees au sol le long de
## la courbe, un pied a gauche, un pied a droite, jusqu'a l'animal (enfant « animal », place au
## bout de la piste). La courbe se modifie dans l'editeur. Quand Woinux arrive au debut de la
## piste, une annonce l'invite a la suivre sans courir.

@export var empreinte: PackedScene:
	set(v):
		empreinte = v
		_refaire()
@export var pas := 0.6:
	set(v):
		pas = v
		_refaire()
## Taille des empreintes (agrandies pour se voir dans l'herbe).
@export var taille := 2.2
## Ecart a gauche et a droite de la courbe.
@export var ecart := 0.1
@export var animal: NodePath = ^"Animal"
## Annonce faite au debut de la piste.
@export var texte := "Des empreintes ! Suis-les sans courir…"
@export var rayon_annonce := 2.5

var _annoncee := false
var _joueur: Node3D


func _ready() -> void:
	if not curve_changed.is_connected(_refaire):
		curve_changed.connect(_refaire)
	_refaire.call_deferred()


func _refaire() -> void:
	if not is_inside_tree() or curve == null:
		return
	var e := get_node_or_null("Empreintes")
	if e:
		remove_child(e)
		e.free()
	e = Node3D.new()
	e.name = "Empreintes"
	add_child(e)  # pas de proprietaire : regeneree, pas enregistree dans la scene
	var longueur := curve.get_baked_length()
	var monde := get_world_3d()
	var espace := monde.direct_space_state if monde and not Engine.is_editor_hint() else null
	var n := int(longueur / maxf(pas, 0.05))
	for i in n:
		var t := curve.sample_baked_with_rotation(i * pas, true)
		var cote := t.basis.x.normalized() * (ecart if i % 2 == 0 else -ecart)
		var p := t.origin + cote
		var g := to_global(p)
		if espace:
			var q := PhysicsRayQueryParameters3D.create(g + Vector3.UP * 20, g + Vector3.DOWN * 20, 2)
			var r := espace.intersect_ray(q)
			if r:
				g = r.position + Vector3.UP * 0.02
		if empreinte:
			var m: Node3D = empreinte.instantiate()
			e.add_child(m)
			m.global_position = g
			m.scale = Vector3.ONE * taille
			var avant := (to_global(t.origin - t.basis.z) - to_global(t.origin)).normalized()
			m.global_rotation.y = atan2(avant.x, avant.z)
	var a := get_node_or_null(animal) as Node3D
	if a and curve.point_count > 0 and not Engine.is_editor_hint():
		a.position = curve.get_point_position(curve.point_count - 1)
		a.rotation.y = rotation.y
		if a.has_method("_poser"):
			a._poser()


func _process(_delta: float) -> void:
	if Engine.is_editor_hint() or _annoncee or curve == null or curve.point_count == 0:
		return
	if _joueur == null:
		_joueur = get_tree().root.find_child("Joueur", true, false) as Node3D
		if _joueur == null:
			return
	var j := _joueur
	var debut := to_global(curve.get_point_position(0))
	if Vector2(j.global_position.x - debut.x, j.global_position.z - debut.z).length() < rayon_annonce:
		_annoncee = true
		get_tree().root.get_node("Partie").annoncer(tr(texte))
