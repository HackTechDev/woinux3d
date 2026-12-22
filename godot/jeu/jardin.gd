extends Node3D
## Jardin : l'action « planter » fait gratter la terre a Woinux et planter un gland du panier
## devant lui ; une pousse de chene (le meme modele que les chenes du decor) sort de terre et
## grandit au fil des heures de jeu (horloge Journee). Les plantations sont gardees dans
## Partie.plantations (et dans la sauvegarde) : position et age en heures.

@export var scene: NodePath = ^".."
@export var arbres: NodePath = ^"../Clairiere/Arbres"
@export var chene: PackedScene = preload("res://decor/objets/feuillu_1.tscn")
@export var animation := "Fouiller"
## Taille d'une pousse et d'un chene adulte, et heures de jeu pour passer de l'une a l'autre.
@export var taille_pousse := 0.08
@export var taille_adulte := 0.95
@export var heures_pousse := 24.0
## Ecart minimal avec les autres arbres, et distance maximale au centre de la clairiere.
@export var ecart := 2.6
@export var limite := 40.0

var _heure := -1.0
var _attente := Vector3.INF  # ou planter, a la fin du geste


func _ready() -> void:
	var sc := get_node_or_null(scene)
	if sc and sc.has_signal("geste_fini"):
		sc.geste_fini.connect(_geste_fini)
	_reconstruire.call_deferred()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("planter") or event.is_echo():
		return
	var sc := get_node_or_null(scene)
	if sc == null or sc.commandes_bloquees or not sc.disponible():
		return
	get_viewport().set_input_as_handled()
	var j: Node3D = sc.joueur
	var p: Vector3 = j.global_position + j.global_basis.z * 0.7
	var raison := pourquoi_pas(p)
	if raison != "":
		_partie().annoncer(raison)
		return
	if sc.faire_geste(animation):
		_attente = p


## Vide si on peut planter en p, sinon la raison.
func pourquoi_pas(p: Vector3) -> String:
	if _partie().panier.get("gland", 0) < 1:
		return "Il faut un gland pour planter un chêne."
	if Vector2(p.x, p.z).length() > limite:
		return "Trop loin de la clairière pour planter."
	var a := get_node_or_null(arbres)
	for groupe in [a, self]:
		if groupe:
			for t in groupe.get_children():
				if t is Node3D and Vector2(t.global_position.x - p.x, t.global_position.z - p.z).length() < ecart:
					return "Trop près d'un autre arbre."
	if absf(p.x - load("res://jeu/traces.gd").chemin_x(p.z)) < 1.2 and p.z > -12.0 and p.z < 12.0:
		return "Pas sur le chemin !"
	return ""


func _geste_fini(nom: String, fini: bool) -> void:
	if nom != animation or _attente == Vector3.INF:
		return
	var p := _attente
	_attente = Vector3.INF
	if not fini or not _partie().payer({"gland": 1}):
		return
	_partie().plantations.append([p.x, p.y, p.z, 0.0])
	_partie().change.emit()
	_partie().annoncer("Un gland planté : un chêne poussera ici.")
	_reconstruire()


func _reconstruire() -> void:
	for c in get_children():
		c.queue_free()
	var i := 0
	for pl in _partie().plantations:
		i += 1
		var t: Node3D = chene.instantiate()
		t.name = "Plantation%d" % i
		add_child(t)
		t.global_position = Vector3(pl[0], pl[1], pl[2])
		t.rotation.y = fmod(pl[0] * 7.3 + pl[2] * 3.1, TAU)
		_grandir(t, pl[3])


func _grandir(t: Node3D, age: float) -> void:
	var k := clampf(age / maxf(heures_pousse, 0.01), 0.0, 1.0)
	t.scale = Vector3.ONE * lerpf(taille_pousse, taille_adulte, k * k * (3.0 - 2.0 * k))


func _process(_delta: float) -> void:
	var p := _partie()
	if p.heure < 0.0:
		return
	if _heure < 0.0:
		_heure = p.heure
		return
	var dh := wrapf(p.heure - _heure, -12.0, 12.0)
	_heure = p.heure
	if dh <= 0.0 or p.plantations.is_empty():
		return
	var enfants := get_children()
	for i in p.plantations.size():
		p.plantations[i][3] += dh
		if i < enfants.size():
			_grandir(enfants[i], p.plantations[i][3])
