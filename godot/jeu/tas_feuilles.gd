extends Node3D
## Tas de feuilles mortes, en automne seulement (noeud Saisons). Woinux qui saute dedans ou qui
## fonce dedans en courant les fait voler (particules « Envol ») : le tas s'aplatit, puis les
## feuilles se rassemblent au bout de « reforme » secondes. En marchant, il les froisse a peine.
## Les feuilles du tas (MultiMesh « Feuilles ») sont semees au lancement, en dome.

@export var saisons: NodePath = ^"../../Saisons"
@export var rayon := 0.9
@export var hauteur := 0.5
@export var nombre := 220
@export var couleurs: PackedColorArray = [Color(0.86, 0.46, 0.12), Color(0.7, 0.22, 0.08), Color(0.92, 0.7, 0.2), Color(0.55, 0.3, 0.12)]
## Vitesse horizontale au-dessus de laquelle Woinux « fonce » dans le tas.
@export var vitesse_fonce := 2.2
@export var reforme := 30.0
@export var poser := true

var eparpille := 0.0  # 1 : tas aplati ; revient a 0 en « reforme » secondes
var _automne := true


func _ready() -> void:
	_semer()
	var z := get_node_or_null("Zone") as Area3D
	if z:
		z.body_entered.connect(_entre)
	if poser:
		_poser.call_deferred()


func _poser() -> void:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 30, global_position + Vector3.DOWN * 30, 2)
	var i := get_world_3d().direct_space_state.intersect_ray(q)
	if i:
		global_position.y = i.position.y


func _semer() -> void:
	var mi := get_node_or_null("Feuilles") as MultiMeshInstance3D
	if mi == null or mi.multimesh == null:
		return
	var mm := mi.multimesh
	mm.instance_count = 0
	mm.use_colors = true
	mm.instance_count = nombre
	var rng := RandomNumberGenerator.new()
	rng.seed = 88
	for i in nombre:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * rayon
		var y := hauteur * sqrt(maxf(0.0, 1.0 - (r / rayon) * (r / rayon))) * rng.randf_range(0.7, 1.0)
		var b := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.6, 0.6))
		mm.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * rng.randf_range(0.8, 1.3)), Vector3(cos(a) * r, y, sin(a) * r)))
		mm.set_instance_color(i, couleurs[rng.randi() % couleurs.size()])


func _process(delta: float) -> void:
	var s := get_node_or_null(saisons)
	var automne: bool = s == null or not s.has_method("saison") or s.saison() == 2  # Saison.AUTOMNE
	if automne != _automne:
		_automne = automne
		visible = automne
		var z := get_node_or_null("Zone") as Area3D
		if z:
			z.set_deferred("monitoring", automne)
	if eparpille > 0.0:
		eparpille = maxf(0.0, eparpille - delta / maxf(reforme, 0.1))
		var f := get_node_or_null("Feuilles") as Node3D
		if f:
			var k := 1.0 - eparpille
			f.scale = Vector3(lerpf(1.3, 1.0, k), lerpf(0.15, 1.0, k * k), lerpf(1.3, 1.0, k))


func _entre(corps: Node3D) -> void:
	if not (corps is CharacterBody3D) or not _automne:
		return
	var v: Vector3 = (corps as CharacterBody3D).velocity
	var plat := Vector2(v.x, v.z).length()
	var saute := v.y < -0.5 or not (corps as CharacterBody3D).is_on_floor()
	if saute or plat > vitesse_fonce:
		envoler(Vector3(v.x, 0, v.z) if not saute else Vector3.ZERO, 1.0 if saute else 0.8)
	else:
		_bruit(0.6)


## Les feuilles s'envolent (dans la direction « elan » s'il y en a une).
func envoler(elan := Vector3.ZERO, force := 1.0) -> void:
	if eparpille > 0.6:
		_bruit(0.5)
		return  # deja aplati : il n'y a plus grand-chose a faire voler
	eparpille = 1.0
	var p := get_node_or_null("Envol") as GPUParticles3D
	if p:
		var m := p.process_material as ParticleProcessMaterial
		if m:
			var d := elan.normalized() if elan.length() > 0.1 else Vector3.ZERO
			m.direction = (Vector3.UP * 1.5 + d).normalized()
			m.initial_velocity_min = 2.0 * force
			m.initial_velocity_max = 4.5 * force
		p.restart()
		p.emitting = true
	_bruit(1.0)
	var e := get_tree().root.find_child("Expressions", true, false)
	if e and e.has_method("exprimer"):
		e.exprimer("joie", 1.5)


func _bruit(volume: float) -> void:
	var b := get_node_or_null("Bruit") as AudioStreamPlayer3D
	if b:
		b.volume_db = linear_to_db(maxf(volume, 0.01)) + 4.0
		b.play()
