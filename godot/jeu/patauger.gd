extends Node
## Woinux dans l'eau (zones du groupe « eau », voir ZoneEau) : il y avance moins vite, chaque pas
## eclabousse, fait un bruit mouille et des rides ; en ressortant, il s'ebroue des qu'il s'arrete.
## « mouille » dit combien son pelage est encore trempe (1 en sortant de l'eau, puis seche).

@export var scene: Node = null
@export var corps: CharacterBody3D
@export var pas: BruitPas
## Son des pas dans l'eau.
@export var son_eau: AudioStream
## Gerbe de gouttes lancee a chaque pas.
@export var eclaboussure: PackedScene
## Vitesse dans l'eau, en fraction de la vitesse sur la terre ferme.
@export var ralenti := 0.6
## Geste joue en sortant de l'eau, apres y etre reste au moins « duree_trempe » secondes.
@export var animation_ebrouer := "Ebrouer"
@export var duree_trempe := 1.0
## Temps pour secher, en secondes.
@export var sechage := 40.0

var dans: ZoneEau = null  # l'eau ou se trouve Woinux
var mouille := 0.0
var _trempe := 0.0
var _ebrouer := false
var _age_rides := 100.0
var _rides: ShaderMaterial = null  # eau dont les rides s'etendent encore


func _ready() -> void:
	if scene == null:
		scene = get_parent().get_parent()
	if pas:
		pas.pose.connect(_pas)


func _physics_process(delta: float) -> void:
	if corps == null:
		return
	var z: ZoneEau = null
	for e in get_tree().get_nodes_in_group("eau"):
		if e is ZoneEau and e.monitoring and e.overlaps_body(corps):
			z = e
			break
	if z != dans:
		if dans and z == null and _trempe >= duree_trempe:
			_ebrouer = true
		dans = z
		_trempe = 0.0
	if dans:
		_trempe += delta
		mouille = 1.0
	else:
		mouille = maxf(0.0, mouille - delta / maxf(sechage, 0.01))
	if "frein" in scene:
		scene.frein = ralenti if dans else 1.0
	if pas:
		pas.son_force = son_eau if dans else null
	# en ressortant, il s'ebroue des qu'il s'arrete
	if _ebrouer and not dans and scene.allure < 0.05 and scene.mode == 2 and scene.disponible():
		_ebrouer = false
		if scene.faire_geste(animation_ebrouer):
			mouille *= 0.5
	if _rides and _age_rides < 100.0:
		_age_rides += delta
		_rides.set_shader_parameter("ondes_age", _age_rides)


func _pas(_son: AudioStream, pied: Vector3) -> void:
	if dans == null:
		return
	var surface := Vector3(pied.x, dans.niveau(Vector3(pied.x, corps.global_position.y, pied.z)), pied.z)
	if eclaboussure:
		var e: Node3D = eclaboussure.instantiate()
		scene.add_child(e)
		e.global_position = surface
	if dans.rides:
		dans.rides.set_shader_parameter("ondes_centre", Vector2(surface.x, surface.z))
		_rides = dans.rides
		_age_rides = 0.0
		_rides.set_shader_parameter("ondes_age", 0.0)
