extends Animal
## Animal discret de la foret (renard, cerf, blaireau), au bout d'une piste d'empreintes
## (jeu/piste_animal.gd). Il reste a sa place en dressant la tete de temps en temps ; si Woinux
## approche a moins de « distance_fuite » (le double s'il court), il s'enfuit, disparait, et
## revient au bout de « attente » secondes. Il faut donc le photographier de loin (carnet).

@export var distance_fuite := 6.0
@export var vitesse_fuite := 7.0
@export var attente := 25.0
## Noeud qui se leve et s'abaisse (la tete), et sa periode en secondes.
@export var tete: NodePath = ^"Tete"
@export var periode := 4.0

var place := Vector3.ZERO
var fuit := false
var _t := 0.0
var _dir := Vector3.ZERO
var _pret := false  # pose au sol (au bout de sa piste) : il peut guetter


func _ready() -> void:
	super()
	place = position
	_poser.call_deferred()


func _poser() -> void:
	var g := global_position
	global_position.y = sol(g.x, g.z, g.y)
	place = position
	fuit = false
	visible = true
	_pret = true


func _physics_process(delta: float) -> void:
	if not _pret:
		return
	_t += delta
	if fuit:
		if _t < 1.6:
			global_position += _dir * vitesse_fuite * delta
			global_position.y = sol(global_position.x, global_position.z, global_position.y)
		else:
			visible = false
		if _t > attente:
			fuit = false
			visible = true
			position = place
			_t = 0.0
		return
	var seuil := distance_fuite
	if Input.is_action_pressed("courir"):
		seuil *= 2.0
	if distance_joueur() < seuil:
		fuir()
		return
	var t := get_node_or_null(tete) as Node3D
	if t:  # broute, puis leve la tete pour guetter
		var k := sin(_t * TAU / maxf(periode, 0.1))
		t.rotation.x = 0.35 * clampf(k * 2.0, -1.0, 1.0)


func fuir() -> void:
	if fuit or not _joueur:
		return
	fuit = true
	_t = 0.0
	var d := global_position - _joueur.global_position
	d.y = 0.0
	_dir = d.normalized() if d.length() > 0.01 else Vector3.FORWARD
	rotation.y = atan2(_dir.x, _dir.z)
