class_name Interaction
extends Area3D
## Zone ou Woinux peut agir avec l'action « interagir » (E) : il se tourne vers l'objet,
## ou s'y assoit, et joue une animation. La forme enfant donne la portee.

## Emis quand Woinux agit ici ; le connecter pour ajouter un effet.
signal declenchee(joueur: Node3D)

## Animation de Woinux, dans personnage/animations/.
@export var animation := "Renifler"
## Montre a l'ecran quand Woinux est assez pres : « E : renifler l'amanite ».
@export var invite := "renifler"
## Rejouee jusqu'a ce que Woinux bouge ; sinon jouee une fois.
@export var en_boucle := false

@export_group("Assise")
## Woinux s'assoit sur l'objet, dos a l'endroit d'ou il vient.
@export var assise := false
## Hauteur du siege au-dessus de l'origine de l'objet.
@export var hauteur_assise := 0.42

@export_group("Ondes")
## Materiau d'eau a rider (shaders/eau.gdshader), autour d'un point devant Woinux.
@export var eau: ShaderMaterial
## Distance du point d'impact devant Woinux, et duree des rides en secondes.
@export var distance_ondes := 1.0
@export var duree_ondes := 4.0

var _age := INF


func _ready() -> void:
	add_to_group("interactions")
	add_to_group("regardable")  # Woinux tourne la tete vers lui (jeu/regard.gd)
	set_process(false)


## Distance au sol jusqu'au centre, rapportee a la portee : la plus petite l'emporte
## quand des zones se chevauchent (la souche et les amanites a ses pieds).
func eloignement(p: Vector3) -> float:
	var rayon := 1.0
	for c in get_children():
		if c is CollisionShape3D and c.shape is CylinderShape3D:
			rayon = c.shape.radius * c.global_basis.get_scale().x
	return Vector2(p.x - global_position.x, p.z - global_position.z).length() / rayon


func declencher(joueur: Node3D) -> void:
	if eau:
		var devant := joueur.global_basis.z * distance_ondes
		eau.set_shader_parameter("ondes_centre", Vector2(joueur.global_position.x + devant.x, joueur.global_position.z + devant.z))
		_age = 0.0
		set_process(true)
	declenchee.emit(joueur)


func _process(delta: float) -> void:
	_age += delta
	eau.set_shader_parameter("ondes_age", _age)
	if _age > duree_ondes:
		set_process(false)


## Cree une zone et sa portee (cylindre de rayon donne), comme le fait outils/generer_decor.gd.
static func creer(anim: String, texte: String, rayon: float, hauteur := 2.0) -> Interaction:
	var z := Interaction.new()
	z.name = "Interaction"
	z.animation = anim
	z.invite = texte
	z.collision_layer = 0
	z.collision_mask = 1
	z.monitorable = false
	var cs := CollisionShape3D.new()
	cs.name = "Portee"
	var f := CylinderShape3D.new()
	f.radius = rayon
	f.height = hauteur
	cs.shape = f
	cs.position.y = hauteur / 2.0
	z.add_child(cs)
	return z
