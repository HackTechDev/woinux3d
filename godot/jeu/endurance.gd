extends Node
## Endurance de Woinux : courir le fatigue. A bout de souffle, il ne peut plus courir jusqu'a ce
## qu'il ait repris des forces. Il recupere en mangeant (action « manger », V : un gland, une
## chataigne ou une truffe du panier, ou un plat du feu de camp), en dormant, et un peu au repos.
## La jauge « affichage » montre ce qui reste ; l'endurance est gardee dans Partie.endurance.

@export var scene: NodePath = ^"../.."
@export var affichage: NodePath = ^"../../Interface/Endurance"
## Perte par seconde de course (0,04 : 25 s de course d'une traite).
@export var perte_course := 0.04
## Recuperation par seconde : immobile, en marchant, en dormant.
@export var repos := 0.012
@export var marche := 0.004
@export var sommeil := 0.06
## A bout de souffle en dessous de « epuise » ; il recourt au-dessus de « reprise ».
@export_range(0.0, 1.0) var epuise := 0.02
@export_range(0.0, 1.0) var reprise := 0.3
## Fatigue visible (paupieres lourdes, noeud Expressions) en dessous.
@export_range(0.0, 1.0) var seuil_fatigue := 0.25
## Ce que rend chaque sorte du panier, mangee avec « manger », dans l'ordre ou il les choisit.
@export var aliments: Dictionary[String, float] = {"gland": 0.15, "chataigne": 0.25, "truffe": 0.5}
## Geste joue en mangeant (dans personnage/animations/).
@export var animation_manger := "Renifler"
## Secondes pendant lesquelles Woinux mache (noeud Bouche).
@export var duree_macher := 2.0

## Emis quand Woinux mange quelque chose du panier.
signal mange(sorte: String)

var essouffle := false
@onready var _scene: Node = get_node(scene)


func _ready() -> void:
	add_to_group("endurance")
	_afficher()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func valeur() -> float:
	return _partie().endurance


func fatigue() -> bool:
	return valeur() < seuil_fatigue


## Rend des forces (fraction de la jauge).
func recuperer(quantite: float) -> void:
	var p := _partie()
	p.endurance = clampf(p.endurance + quantite, 0.0, 1.0)
	if essouffle and p.endurance >= reprise:
		essouffle = false
	_afficher()


func _physics_process(delta: float) -> void:
	var s := _scene
	if s.en_pause or get_tree().paused:
		return
	var p := _partie()
	var court: bool = s.mode == 2 and s.allure > s.vitesse + 0.1 and s.sens > 0.0
	var bonus := get_tree().get_first_node_in_group("bonus")
	if court and not (bonus and bonus.actif("endurance")):
		p.endurance = maxf(0.0, p.endurance - perte_course * delta)
	elif s.endormi():
		p.endurance = minf(1.0, p.endurance + sommeil * delta)
	elif s.allure > 0.05:
		p.endurance = minf(1.0, p.endurance + marche * delta)
	else:
		p.endurance = minf(1.0, p.endurance + repos * delta)
	if not essouffle and p.endurance <= epuise:
		essouffle = true
		p.annoncer(tr("Woinux est à bout de souffle : il marche le temps de reprendre des forces."))
	elif essouffle and p.endurance >= reprise:
		essouffle = false
	s.course_permise = not essouffle
	_afficher()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("manger") and not event.is_echo():
		manger()
		get_viewport().set_input_as_handled()


## Mange la premiere sorte du panier qui en a ; renvoie son nom (vide : panier vide ou occupe).
func manger() -> String:
	var p := _partie()
	if not _scene.disponible():
		return ""
	for sorte in aliments:
		if p.panier.get(sorte, 0) > 0:
			p.panier[sorte] -= 1
			p.change.emit()
			recuperer(aliments[sorte])
			_scene.faire_geste(animation_manger)
			var b := get_tree().get_first_node_in_group("bouche")
			if b:
				b.macher(duree_macher)
			p.annoncer(tr("Woinux mange : %s (forces %d %%)") % [p.nom(sorte, 1), roundi(p.endurance * 100.0)])
			mange.emit(sorte)
			return sorte
	p.annoncer(tr("Le panier est vide : rien à manger."))
	return ""


func _afficher() -> void:
	var b := get_node_or_null(affichage) as Range
	if b:
		b.value = valeur() * 100.0
		b.modulate = Color(1, 0.55, 0.45) if essouffle else Color.WHITE
