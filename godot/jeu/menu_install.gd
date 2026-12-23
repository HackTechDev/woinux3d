extends Control
## Petit jeu de l'install party : 1) brancher chaque cable sur sa prise (choisir un cable, puis une
## prise) ; 2) cliquer les etapes d'installation dans le bon ordre. Puis la machine reprend vie.

@export var main: NodePath = ^"../.."
@export var titre := "Install party : l'ordinateur de %s"
@export var consigne_cables := "1. Branche les câbles : choisis un câble, puis la prise qui lui correspond."
@export var consigne_etapes := "2. Remets les étapes de l'installation de Linux dans l'ordre."
@export var mauvaise_prise := "Ce câble ne va pas dans cette prise. Essaie une autre !"
@export var mauvais_ordre := "Pas encore cette étape : on recommence depuis le début."
@export var bravo := "L'ordinateur démarre… et Linux s'affiche ! La machine reprend vie."
@export var couleur_ok := Color(0.5, 0.9, 0.45)

var machine: Node
var phase := 0
var _cable := ""
var _branches := 0
var _suivante := 0
var _rappel: Callable
var _bloquees_avant := false


func _ready() -> void:
	visible = false
	(find_child("Fermer") as Button).pressed.connect(fermer)


func ouvrir(m: Node, rappel: Callable) -> void:
	machine = m
	_rappel = rappel
	var mn := get_node_or_null(main)
	visible = true
	if mn:
		_bloquees_avant = mn.commandes_bloquees
		mn.commandes_bloquees = true
	(find_child("Titre") as Label).text = tr(titre) % m.proprietaire
	_phase_cables()


func fermer() -> void:
	visible = false
	var mn := get_node_or_null(main)
	if mn:
		mn.commandes_bloquees = _bloquees_avant


func _vider(c: Container) -> void:
	for n in c.get_children():
		c.remove_child(n)
		n.queue_free()


func _phase_cables() -> void:
	phase = 0
	_cable = ""
	_branches = 0
	(find_child("Consigne") as Label).text = tr(consigne_cables)
	(find_child("Message") as Label).text = ""
	var g := find_child("Gauche") as VBoxContainer
	var d := find_child("Droite") as VBoxContainer
	_vider(g)
	_vider(d)
	d.visible = true
	for c in machine.cables:
		var b := Button.new()
		b.name = c
		b.text = tr(c)
		b.toggle_mode = true
		b.pressed.connect(choisir_cable.bind(c))
		g.add_child(b)
	var prises: Array = machine.cables.values()
	prises.shuffle()
	for p in prises:
		var b := Button.new()
		b.name = p
		b.text = tr(p)
		b.pressed.connect(choisir_prise.bind(p))
		d.add_child(b)
	(g.get_child(0) as Button).grab_focus.call_deferred()


func choisir_cable(c: String) -> void:
	_cable = c
	for b in (find_child("Gauche") as Container).get_children():
		(b as Button).set_pressed_no_signal(b.name == c)


func choisir_prise(p: String) -> void:
	if phase != 0 or _cable == "":
		return
	var m := find_child("Message") as Label
	if machine.cables[_cable] != p:
		m.text = tr(mauvaise_prise)
		return
	for liste in [find_child("Gauche"), find_child("Droite")]:
		for b in liste.get_children():
			if b.name == _cable or b.name == p:
				(b as Button).disabled = true
				b.modulate = couleur_ok
	_cable = ""
	_branches += 1
	m.text = ""
	if _branches == machine.cables.size():
		_phase_etapes()


func _phase_etapes() -> void:
	phase = 1
	_suivante = 0
	(find_child("Consigne") as Label).text = tr(consigne_etapes)
	var g := find_child("Gauche") as VBoxContainer
	_vider(g)
	(find_child("Droite") as Control).visible = false
	var ordre: Array = Array(machine.etapes)
	ordre.shuffle()
	for e in ordre:
		var b := Button.new()
		b.name = str(machine.etapes.find(e))
		b.text = tr(e)
		b.pressed.connect(choisir_etape.bind(machine.etapes.find(e)))
		g.add_child(b)
	(g.get_child(0) as Button).grab_focus.call_deferred()


func choisir_etape(i: int) -> void:
	if phase != 1:
		return
	var g := find_child("Gauche") as Container
	if i != _suivante:
		(find_child("Message") as Label).text = tr(mauvais_ordre)
		_suivante = 0
		for b in g.get_children():
			(b as Button).disabled = false
			b.modulate = Color.WHITE
			(b as Button).text = tr(machine.etapes[int(String(b.name))])
		return
	var b := g.get_node(str(i)) as Button
	b.disabled = true
	b.modulate = couleur_ok
	b.text = "%d. %s" % [i + 1, tr(machine.etapes[i])]
	_suivante += 1
	(find_child("Message") as Label).text = ""
	if _suivante == machine.etapes.size():
		phase = 2
		(find_child("Message") as Label).text = tr(bravo)
		if _rappel.is_valid():
			_rappel.call(machine)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		fermer()
		get_viewport().set_input_as_handled()
