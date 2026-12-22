class_name CoinPeche
extends Node3D
## Coin de peche, au bord de l'eau : avec E (son Interaction), Woinux s'assoit et lance sa ligne ;
## le petit jeu de la peche (interface/peche.tscn, noeud du groupe « peche ») commence. Les
## poissons qui mordent ici sont les « prises » dont la liste « lieux » contient « lieu ».

@export var lieu := "mare"
@export var prises: Array[Prise] = []
## Le bouchon, pose sur l'eau pendant la peche (enfant Bouchon), et le bout de la canne (enfant
## Canne/Bout) d'ou part la ligne.
@export var bouchon: NodePath = ^"Bouchon"
@export var bout_canne: NodePath = ^"Canne/Bout"
@export var couleur_ligne := Color(0.9, 0.9, 0.85, 0.8)

var _ligne: MeshInstance3D
var _t := 0.0
## 0 : le bouchon flotte, 1 : il plonge (un poisson mord).
var touche := 0.0


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): lancer())
	_montrer(false)


func lancer() -> void:
	var m := get_tree().get_first_node_in_group("peche")
	if m and m.has_method("commencer"):
		m.commencer(self)


func prises_ici() -> Array[Prise]:
	return prises.filter(func(p: Prise): return p.espece != null and p.lieux.has(lieu))


func _montrer(oui: bool) -> void:
	var b := get_node_or_null(bouchon) as Node3D
	if b:
		b.visible = oui
	if _ligne:
		_ligne.visible = oui
	set_process(oui)


## Appele par le petit jeu : la ligne est a l'eau (oui) ou relevee.
func ligne_a_l_eau(oui: bool) -> void:
	touche = 0.0
	_montrer(oui)


func _process(delta: float) -> void:
	_t += delta
	var b := get_node_or_null(bouchon) as Node3D
	var bout := get_node_or_null(bout_canne) as Node3D
	if b == null:
		return
	b.position.y = sin(_t * 2.2) * 0.015 - touche * (0.06 + 0.04 * sin(_t * 30.0))
	if bout == null:
		return
	if _ligne == null:
		_ligne = MeshInstance3D.new()
		_ligne.name = "Ligne"
		_ligne.mesh = ImmediateMesh.new()
		_ligne.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = couleur_ligne
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ligne.material_override = mat
		add_child(_ligne)
		_ligne.top_level = true
		_ligne.global_transform = Transform3D.IDENTITY
	# la ligne pend un peu entre le bout de la canne et le bouchon
	var im := _ligne.mesh as ImmediateMesh
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	var a := bout.global_position
	var c := b.global_position
	for k in 13:
		var f := k / 12.0
		im.surface_add_vertex(a.lerp(c, f) + Vector3.DOWN * sin(f * PI) * 0.25 * (1.0 - touche * 0.7))
	im.surface_end()
