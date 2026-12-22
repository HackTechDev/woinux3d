extends Node3D
## Grotte (lieux/grotte.tscn) : quand Woinux entre dans la zone « Interieur », il fait de plus en
## plus noir (Ciel.obscurite) ; seules les lucioles attrapees l'eclairent (Joueur/Lucioles).

@export var ciel: NodePath = ^"../../../Ciel"
## Obscurite atteinte dedans (0 : comme dehors, 1 : noir) et secondes pour y passer.
@export_range(0.0, 1.0) var obscurite := 0.93
@export var duree := 1.2

var dedans := false
var _k := 0.0


func _ready() -> void:
	add_to_group("grotte")
	var z := get_node_or_null("Interieur") as Area3D
	if z:
		z.body_entered.connect(func(b): if b.name == "Joueur": _entrer(true))
		z.body_exited.connect(func(b): if b.name == "Joueur": _entrer(false))


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _entrer(oui: bool) -> void:
	dedans = oui
	if oui:
		var n: int = _partie().lucioles
		if n == 0:
			_partie().annoncer(tr("Il fait tout noir… Des lucioles attrapées éclaireraient la grotte."))
		else:
			_partie().annoncer((tr("%d lucioles éclairent la grotte.") if n > 1 else tr("%d luciole éclaire la grotte.")) % n)


func _process(delta: float) -> void:
	_k = move_toward(_k, 1.0 if dedans else 0.0, delta / maxf(duree, 0.01))
	var c := get_node_or_null(ciel)
	if c and "obscurite" in c:
		c.obscurite = _k * obscurite


func _exit_tree() -> void:
	var c := get_node_or_null(ciel)
	if c and "obscurite" in c:
		c.obscurite = 0.0
