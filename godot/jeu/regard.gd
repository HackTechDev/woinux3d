class_name Regard
extends SkeletonModifier3D
## Regard vivant : Woinux tourne la tete vers ce qui l'entoure (objets, animaux, endroits ou agir),
## ou vers la camera quand il ne fait rien, par-dessus l'animation en cours ; et il cligne des yeux
## de lui-meme. A placer sous le Skeleton3D de Woinux.

## Les noeuds de ce groupe attirent son regard (ramassables, animaux, lucioles, interactions).
@export var groupe := "regardable"
## Distance a laquelle un objet attire son regard.
@export var portee := 4.5
## Il regarde la camera quand rien n'est proche et qu'il est immobile.
@export var regarder_camera := true
## Os de la tete, et hauteur des yeux au-dessus du pivot du cou (en metres, a l'echelle du jeu).
@export var os_tete := "tete"
@export var hauteur_yeux := 0.55
## Rotation maximale de la tete, a gauche-droite et en haut-bas, en degres.
@export var lacet_max := 55.0
@export var tangage_max := 22.0
## Vitesse a laquelle la tete suit (plus grand : plus vif).
@export var souplesse := 4.0

@export_group("Clignements")
@export var clignements := true
## Secondes entre deux clignements (au hasard entre les deux), et duree d'un clignement.
@export var intervalle_min := 3.0
@export var intervalle_max := 8.0
@export var duree_clignement := 0.16
## Chance d'un double clignement.
@export_range(0.0, 1.0) var double := 0.2
@export var paupieres: Array[NodePath] = [^"../tete/Orbite_D/Paupiere_D", ^"../tete/Orbite_G/Paupiere_G"]

@export_group("Liens")
@export var main: NodePath = ^"../../../../.."
@export var joueur: NodePath = ^"../../../.."

var cible: Node3D  # ce qu'il regarde (null : droit devant ou la camera)
var _lacet := 0.0
var _tangage := 0.0
var _poids := 0.0
var _chercher := 0.0
var _clin := 0.0  # temps avant le prochain clignement
var _clin_t := -1.0  # avancement du clignement en cours
var _encore := 0


func _ready() -> void:
	_clin = randf_range(intervalle_min, intervalle_max)


func _main() -> Node:
	var m := get_node_or_null(main)
	return m if m else get_tree().current_scene


## Quelle part du regard garder : rien pendant le Spectacle, en dormant ou en plein geste.
func _envie(m: Node) -> float:
	if m == null or not "geste" in m:
		return 1.0
	if m.commandes_bloquees or m.geste != "" or m.zone != null or m.en_pause:
		return 0.0
	if m.anim and String(m.anim.current_animation) == String(m.animation_musicale):
		return 0.0
	return 1.0


func _trouver(w: Node3D) -> Node3D:
	var mieux: Node3D = null
	var d_min := portee
	var devant := w.global_transform.basis.z.normalized()
	for n in get_tree().get_nodes_in_group(groupe):
		var o := n as Node3D
		if o == null or not o.is_visible_in_tree():
			continue
		var v := o.global_position - w.global_position
		var d := Vector2(v.x, v.z).length()
		# devant lui seulement (pas dans son dos), le plus proche
		if d < d_min and d > 0.3 and Vector2(v.x, v.z).normalized().dot(Vector2(devant.x, devant.z).normalized()) > -0.2:
			d_min = d
			mieux = o
	return mieux


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	var w := get_node_or_null(joueur) as Node3D
	if sk == null or w == null:
		return
	var m := _main()
	_cligner(delta)
	_chercher -= delta
	if _chercher <= 0.0:  # pas besoin de chercher a chaque image
		_chercher = 0.25
		cible = _trouver(w)
	var i := sk.find_bone(os_tete)
	if i < 0:
		return
	var pose := sk.global_transform * sk.get_bone_global_pose(i)
	var yeux := pose.origin + Vector3.UP * hauteur_yeux * w.global_transform.basis.get_scale().y
	var point := Vector3.INF
	if cible and is_instance_valid(cible):
		point = cible.global_position
	elif regarder_camera and m and "allure" in m and m.allure == 0.0:
		var cam := get_viewport().get_camera_3d()
		if cam:
			point = cam.global_position
	var lacet := 0.0
	var tangage := 0.0
	var envie := _envie(m)
	if point != Vector3.INF:
		var v := w.global_transform.basis.inverse() * (point - yeux)  # dans le repere de Woinux (+Z devant)
		lacet = atan2(v.x, v.z)
		if absf(lacet) > deg_to_rad(lacet_max) + 0.6:  # trop derriere lui : il ne se tord pas le cou
			lacet = 0.0
			envie = 0.0
		tangage = atan2(v.y, Vector2(v.x, v.z).length())
	var k := 1.0 - exp(-souplesse * delta)
	_lacet = lerpf(_lacet, clampf(lacet, -deg_to_rad(lacet_max), deg_to_rad(lacet_max)), k)
	_tangage = lerpf(_tangage, clampf(tangage, -deg_to_rad(tangage_max), deg_to_rad(tangage_max)), k)
	_poids = lerpf(_poids, envie if point != Vector3.INF else 0.0, k)
	if _poids < 0.001:
		return
	# rotation ajoutee autour du cou, dans le monde : lacet autour de la verticale, tangage autour de l'axe des epaules
	var haut := Vector3.UP
	var cote := w.global_transform.basis.x.normalized()
	var r := Basis(haut, _lacet * _poids) * Basis(cote, -_tangage * _poids)
	var nouvelle := Transform3D(r * pose.basis, pose.origin)
	sk.set_bone_global_pose(i, sk.global_transform.affine_inverse() * nouvelle)


func _cligner(delta: float) -> void:
	if not clignements:
		return
	if _clin_t < 0.0:
		_clin -= delta
		if _clin <= 0.0:
			_clin_t = 0.0
			_encore = 1 if randf() < double else 0
	else:
		_clin_t += delta / duree_clignement
		if _clin_t >= 1.0:
			if _encore > 0:
				_encore -= 1
				_clin_t = 0.0
			else:
				_clin_t = -1.0
				_clin = randf_range(intervalle_min, intervalle_max)
	var f := sin(PI * clampf(_clin_t, 0.0, 1.0)) if _clin_t >= 0.0 else 0.0
	if f <= 0.0:
		return
	for c in paupieres:
		var p := get_node_or_null(c) as Node3D
		if p == null:
			continue
		# l'animation peut deja fermer les paupieres : on garde la plus fermee des deux
		var q := p.quaternion
		var deja := 2.0 * atan2(q.x, q.w)
		p.quaternion = Quaternion(Vector3.RIGHT, maxf(deja, PI * f))
