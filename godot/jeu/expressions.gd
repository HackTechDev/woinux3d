class_name Expressions
extends SkeletonModifier3D
## Expressions du visage, par-dessus les animations : joie, surprise, fatigue, bouderie, par les
## sourcils (Arcade_D, Arcade_G) et les paupieres. A placer sous le Skeleton3D de Woinux, apres
## Regard. Les sourcils, lies a l'os de la tete, sont rattaches au BoneAttachment « tete » au
## lancement, pour pouvoir bouger seuls.
## Declencheurs : la voix (content -> joie, surpris -> surprise, decu -> bouderie), la nuit tardive
## et les longues courses (fatigue) ; exprimer(nom, duree) depuis un autre noeud.

## Reglage de chaque expression : [hausse des sourcils (m), inclinaison (degres, + : bout interieur
## vers le bas, l'air fache ; - : l'air triste), fermeture des paupieres (0 a 1)].
@export var expressions: Dictionary[String, Vector3] = {
	"joie": Vector3(0.025, -8.0, 0.15),
	"surprise": Vector3(0.06, -4.0, 0.0),
	"fatigue": Vector3(-0.015, -14.0, 0.45),
	"bouderie": Vector3(-0.02, 18.0, 0.25),
	"inquiet": Vector3(0.035, -18.0, 0.05),
}
@export var sourcils: Array[NodePath] = [^"../Arcade_D", ^"../Arcade_G"]
@export var paupieres: Array[NodePath] = [^"../tete/Orbite_D/Paupiere_D", ^"../tete/Orbite_G/Paupiere_G"]
@export var tete: NodePath = ^"../tete"
## Vitesse du passage d'une expression a l'autre.
@export var souplesse := 6.0
@export_group("Declencheurs")
@export var voix: NodePath = ^"../../../../Voix"
@export var main: NodePath = ^"../../../../.."
## Fatigue la nuit (entre ces heures) et apres ce nombre de secondes de course.
@export var fatigue_debut := 22.0
@export var fatigue_fin := 5.0
@export var course_fatigue := 25.0

var actuelle := ""
## Expression montree en ce moment (vide : visage neutre), y compris la fatigue ; lue par Bouche.
var affichee := ""
var _reste := 0.0
var _poids := 0.0  # 0 : visage neutre, 1 : expression pleine
var _vise := Vector3.ZERO
var _noeuds: Array[Node3D] = []
var _base: Array[Transform3D] = []
var _centres: Array[Vector3] = []
var _course := 0.0


func _ready() -> void:
	_detacher.call_deferred()
	var v := get_node_or_null(voix)
	if v and v.has_signal("parle"):
		v.parle.connect(_parle)


func _parle(humeur: String) -> void:
	match humeur:
		"content":
			exprimer("joie", 2.5)
		"petit":
			exprimer("joie", 1.2)
		"surpris":
			exprimer("surprise", 1.6)
		"decu":
			exprimer("bouderie", 2.8)


## Montre l'expression « nom » pendant « duree » secondes.
func exprimer(nom: String, duree: float) -> void:
	if not expressions.has(nom):
		return
	actuelle = nom
	_reste = duree


## Rattache chaque sourcil a la tete, sans peau, a la meme place.
func _detacher() -> void:
	var t := get_node_or_null(tete) as Node3D
	var sk := get_skeleton()
	if t == null or sk == null:
		return
	for p in sourcils:
		var m := get_node_or_null(p) as MeshInstance3D
		if m == null or m.skin == null:
			continue
		var bind := Transform3D.IDENTITY
		for i in m.skin.get_bind_count():
			if m.skin.get_bind_name(i) == "tete" or (m.skin.get_bind_bone(i) >= 0 and sk.get_bone_name(m.skin.get_bind_bone(i)) == "tete"):
				bind = m.skin.get_bind_pose(i)
		m.skin = null
		m.skeleton = NodePath()
		m.get_parent().remove_child(m)
		t.add_child(m)
		m.transform = bind
		_noeuds.append(m)
		_base.append(bind)
		_centres.append(bind * m.get_aabb().get_center())


func _process_modification_with_delta(delta: float) -> void:
	_reste = maxf(0.0, _reste - delta)
	var m := get_node_or_null(main)
	if m and "allure" in m and "vitesse" in m and m.allure > m.vitesse * 1.3:
		_course += delta
	else:
		_course = maxf(0.0, _course - delta * 2.0)
	var nom := actuelle if _reste > 0.0 else ""
	if nom == "":
		var h: float = get_tree().root.get_node("Partie").heure
		var nuit := h >= fatigue_debut or (h >= 0.0 and h < fatigue_fin)
		var e := get_tree().get_first_node_in_group("endurance")
		if (nuit or _course > course_fatigue or (e and e.fatigue())) and not (m and m.has_method("endormi") and m.endormi()):
			nom = "fatigue"
	affichee = nom
	var cible: Vector3 = expressions.get(nom, Vector3.ZERO)
	var k := clampf(souplesse * delta, 0.0, 1.0)
	_vise = _vise.lerp(cible, k)
	for i in _noeuds.size():
		var s := _noeuds[i]
		var c := _centres[i]
		var signe := signf(c.x) if c.x != 0.0 else 1.0
		var r := Basis(Vector3.BACK, deg_to_rad(_vise.y) * signe)
		s.transform = Transform3D(r, c + Vector3.UP * _vise.x - r * c) * _base[i]
	if _vise.z > 0.01:
		for p in paupieres:
			var q := get_node_or_null(p) as Node3D
			if q:
				var deja := 2.0 * atan2(q.quaternion.x, q.quaternion.w)
				q.quaternion = Quaternion(Vector3.RIGHT, maxf(deja, PI * _vise.z))
