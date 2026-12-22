extends Animal
## Chouette hulotte perchee (sur un chicot) : elle ne sort que la nuit (de « debut » a « fin »),
## tourne la tete vers Woinux, cligne des yeux et hulule de temps en temps (enfant Cri). Si Woinux
## s'approche trop, elle s'envole, tourne au-dessus des arbres puis revient a son perchoir.

@export_range(0.0, 24.0, 0.5) var debut := 20.0
@export_range(0.0, 24.0, 0.5) var fin := 6.0
## Secondes entre deux hululements (au hasard entre les deux).
@export var intervalle_min := 12.0
@export var intervalle_max := 30.0
@export var distance_regard := 12.0
@export var distance_fuite := 2.5
@export var duree_vol := 8.0
@export var rayon_vol := 6.0

var _t := 0.0
var _cri := 5.0
var _vol := -1.0
var _cligne := 2.0
var _place := Vector3.ZERO


func _ready() -> void:
	super()
	_place = position


func dehors() -> bool:
	var h: float = Partie.heure
	return (h >= debut and h < fin) if debut <= fin else (h >= debut or h < fin)


func _process(delta: float) -> void:
	_t += delta
	var nuit := dehors()
	visible = nuit
	if not nuit:
		_vol = -1.0
		position = _place
		return
	var tete := get_node_or_null("Corps/Tete") as Node3D
	var ailes := [get_node_or_null("Corps/AileG"), get_node_or_null("Corps/AileD")]
	if _vol >= 0.0:  # en vol : un grand cercle au-dessus des arbres, puis retour
		_vol += delta
		var k := _vol / duree_vol
		var a := k * TAU
		var haut := sin(k * PI) * 4.0
		position = _place + Vector3(sin(a) * rayon_vol, haut, (1.0 - cos(a)) * rayon_vol * 0.6)
		rotation.y = a + PI / 2.0
		for i in 2:
			if ailes[i]:
				ailes[i].rotation.z = (1 if i == 0 else -1) * (0.3 + sin(_t * 9.0) * 0.8)
		if _vol >= duree_vol:
			_vol = -1.0
			position = _place
		return
	for i in 2:
		if ailes[i]:
			ailes[i].rotation.z = 0.0
	if distance_joueur() < distance_fuite:
		_vol = 0.0
		return
	if tete and _joueur:  # la tete suit Woinux (les chouettes la tournent tres loin)
		var cible := 0.0
		if distance_joueur() < distance_regard:
			var d := global_transform.affine_inverse() * _joueur.global_position
			cible = clampf(atan2(d.x, d.z), -2.6, 2.6)
		tete.rotation.y = lerp_angle(tete.rotation.y, cible, 3.0 * delta)
	_cligne -= delta
	var paupieres := get_node_or_null("Corps/Tete/Paupieres") as Node3D
	if paupieres:
		paupieres.visible = _cligne < 0.12
		if _cligne < 0.0:
			_cligne = randf_range(2.0, 5.0)
	_cri -= delta
	if _cri <= 0.0:
		_cri = randf_range(intervalle_min, intervalle_max)
		var c := get_node_or_null("Cri") as AudioStreamPlayer3D
		if c:
			c.play()
