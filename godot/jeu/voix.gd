extends AudioStreamPlayer3D
## Voix de Woinux : petits grognements selon l'humeur. Content quand il trouve une truffe (un petit
## grognement pour un gland ou une chataigne), decu quand il fouille pour rien, surpris quand un
## oiseau s'envole pres de lui, et il ronfle en dormant. Les sons sont crees par scripts/voix.py.

## Son de chaque humeur : content, petit, surpris, decu, ronflement.
@export var sons: Dictionary[String, AudioStream] = {
	"content": preload("res://sons/voix_content.tres"),
	"petit": preload("res://sons/voix_petit.tres"),
	"surpris": preload("res://sons/voix_surpris.tres"),
	"decu": preload("res://sons/voix_decu.tres"),
	"ronflement": preload("res://sons/voix_ronflement.tres"),
	"salut": preload("res://sons/voix_salut.tres"),
	"fouille": preload("res://sons/voix_fouille.tres"),
}
@export var scene: NodePath = ^"../.."
## Secondes entre la touche de salut et le petit cri (quand l'aileron se leve).
@export var delai_salut := 0.25
@export var fouille: NodePath = ^"../../Fouille"
## Distance a laquelle un oiseau qui s'envole le fait sursauter.
@export var distance_surprise := 6.0
## Secondes entre deux ronflements, et silence minimal entre deux grognements.
@export var periode_ronflement := 3.4
@export var repos := 0.8

## Emis a chaque grognement, avec l'humeur (pour les expressions du visage, par exemple).
signal parle(humeur: String)

var _panier := {}
var _attente := 0.0
var _ronfle := 0.0


func _ready() -> void:
	var p := _partie()
	_panier = p.panier.duplicate()
	p.change.connect(_panier_change)
	var f := get_node_or_null(fouille)
	if f and f.has_signal("fouille_finie"):
		f.fouille_finie.connect(func(trouve): if not trouve: dire("decu"))
	if f and f.has_signal("fouille_commencee"):
		f.fouille_commencee.connect(func(): dire("fouille", true))
	var sc := get_node_or_null(scene)
	if sc and sc.has_signal("salut"):
		sc.salut.connect(func(): get_tree().create_timer(delai_salut).timeout.connect(dire.bind("salut", true)))
	_brancher_oiseaux.call_deferred()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _brancher_oiseaux() -> void:
	for o in get_tree().get_nodes_in_group("oiseau"):
		if o.has_signal("envole") and not o.envole.is_connected(_oiseau):
			o.envole.connect(_oiseau.bind(o))


func _oiseau(o: Node3D) -> void:
	var sc := get_node_or_null(scene)
	if sc and sc.has_method("endormi") and sc.endormi():
		return  # il dort : il n'entend rien
	if o.global_position.distance_to(global_position) < distance_surprise:
		dire("surpris")


func _panier_change() -> void:
	var p: Dictionary = _partie().panier
	if p.get("truffe", 0) > _panier.get("truffe", 0):
		dire("content")
	elif p.get("gland", 0) > _panier.get("gland", 0) or p.get("chataigne", 0) > _panier.get("chataigne", 0):
		dire("petit")
	_panier = p.duplicate()


## Grogne avec l'humeur donnee (cle de « sons »), sauf s'il vient de grogner.
func dire(humeur: String, force := false) -> void:
	if not sons.has(humeur) or (_attente > 0.0 and not force):
		return
	stream = sons[humeur]
	play()
	_attente = repos
	parle.emit(humeur)


func _process(delta: float) -> void:
	_attente = maxf(0.0, _attente - delta)
	var sc := get_node_or_null(scene)
	if sc and sc.has_method("endormi") and sc.endormi():
		_ronfle -= delta
		if _ronfle <= 0.0:
			_ronfle = periode_ronflement
			dire("ronflement", true)
	else:
		_ronfle = 1.5  # le premier ronflement vient un peu apres s'etre endormi
