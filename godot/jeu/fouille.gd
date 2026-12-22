extends Node
## Action « fouiller » (F) : Woinux fouille la terre avec le groin. Il deterre parfois une truffe,
## plus souvent sous les chenes (les feuillus du decor). Un endroit deja fouille ne donne plus rien.

## Animation jouee, dans personnage/animations/.
@export var animation := "Fouiller"
## Chance de trouver une truffe pres d'un chene, et ailleurs.
@export_range(0.0, 1.0) var chance_chene := 0.5
@export_range(0.0, 1.0) var chance_ailleurs := 0.1
## Distance au tronc en dessous de laquelle on est « sous un chene ».
@export var rayon_chene := 3.5
## Arbres consideres comme des chenes : enfants de ce noeud dont le nom commence par le prefixe.
@export var arbres: NodePath = ^"../Clairiere/Arbres"
@export var prefixe_chene := "Feuillu"
## Ecart minimal avec un trou deja creuse pour avoir une chance.
@export var ecart_trous := 1.5
## Endroit montre par un compagnon (Tux) : une truffe y est sure, a moins de rayon_indice.
var indice := Vector3.INF
@export var rayon_indice := 1.6
## Emis quand Woinux fouille a l'endroit montre.
signal indice_trouve
## Objet deterre, et motte de terre laissee sur place (disparait au bout de duree_motte secondes).
@export var truffe: PackedScene = preload("res://jeu/objets/truffe.tscn")
@export var motte_couleur := Color(0.27, 0.19, 0.12)
@export var duree_motte := 40.0

@onready var scene: Node3D = get_parent()
var trous: Array[Vector3] = []
var _rng := RandomNumberGenerator.new()
## Emis a la fin de chaque fouille : truffe trouvee ou non.
signal fouille_finie(trouve: bool)
## Woinux commence a fouiller.
signal fouille_commencee

var _en_cours := false  # le geste en cours est une fouille (pas une plantation)


func _ready() -> void:
	_rng.randomize()
	scene.geste_fini.connect(_fin)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("fouiller") and not event.is_echo():
		if scene.faire_geste(animation):
			_en_cours = true
			fouille_commencee.emit()
			get_viewport().set_input_as_handled()


func _devant() -> Vector3:
	var j: Node3D = scene.joueur
	return j.global_position + j.global_basis.z * 0.55


## Chance de trouver une truffe a cet endroit.
func chance(p: Vector3) -> float:
	for t in trous:
		if Vector2(t.x - p.x, t.z - p.z).length() < ecart_trous:
			return 0.0
	if indice != Vector3.INF and Vector2(indice.x - p.x, indice.z - p.z).length() < rayon_indice:
		return 1.0
	var a := get_node_or_null(arbres)
	if a:
		for c in a.get_children():
			if String(c.name).begins_with(prefixe_chene) and Vector2(c.global_position.x - p.x, c.global_position.z - p.z).length() < rayon_chene:
				return chance_chene
	return chance_ailleurs


func _fin(nom: String, fini: bool) -> void:
	if nom != animation or not _en_cours:
		return
	_en_cours = false
	if not fini:
		return
	var p := _devant()
	var trouve := _rng.randf() < chance(p)
	if indice != Vector3.INF and Vector2(indice.x - p.x, indice.z - p.z).length() < rayon_indice:
		indice = Vector3.INF
		indice_trouve.emit()
	trous.append(p)
	_motte(p)
	scene.titre.text = "Woinux : une truffe !" if trouve else "Woinux : rien ici…"
	fouille_finie.emit(trouve)
	if trouve:
		var t: Node3D = truffe.instantiate()
		t.name = "TruffeDeterree%d" % trous.size()
		scene.add_child(t)
		t.global_position = p
		t.set_deferred("monitoring", false)  # on la voit sortir de terre avant de la prendre
		t.scale = Vector3.ONE * 0.2
		var tw := t.create_tween()
		tw.tween_property(t, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.6)
		tw.tween_callback(func(): t.monitoring = true)


func _motte(p: Vector3) -> void:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.32
	s.height = 0.16
	s.is_hemisphere = true
	var mat := StandardMaterial3D.new()
	mat.albedo_color = motte_couleur
	mat.roughness = 1.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.material = mat
	m.mesh = s
	m.name = "Motte%d" % trous.size()
	scene.add_child(m)
	m.global_position = p + Vector3(0, -0.02, 0)
	m.scale = Vector3(1, 0.5, 1)
	var tw := m.create_tween()
	tw.tween_interval(duree_motte)
	tw.tween_property(mat, "albedo_color:a", 0.0, 3.0)
	tw.tween_callback(m.queue_free)
