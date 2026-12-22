extends Control
## Carnet de nature (action « carnet ») : les especes du noeud Carnet, avec leur fiche une fois
## photographiees, et des « ??? » pour les autres. Le jeu ne repond plus aux commandes tant que
## le carnet est ouvert.

@export var carnet: NodePath = ^"../../Carnet"
@export var main: NodePath = ^"../.."
@export var inconnue := "???"
@export var indice_inconnue := "Pas encore photographiée."

@onready var _liste: VBoxContainer = $Panneau/Contenu/Defilement/Liste
@onready var _titre: Label = $Panneau/Contenu/Titre


func _ready() -> void:
	visible = false
	$Panneau/Contenu/Fermer.pressed.connect(fermer)


func ouvrir() -> void:
	var m := get_node_or_null(main)
	if m and m.has_method("disponible") and not m.disponible():
		return
	visible = true
	if m:
		m.commandes_bloquees = true
	_remplir()
	$Panneau/Contenu/Fermer.grab_focus()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("carnet"):
		if visible:
			fermer()
		else:
			ouvrir()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed("ui_cancel"):
		fermer()
		get_viewport().set_input_as_handled()


func _remplir() -> void:
	var c := get_node_or_null(carnet) as Carnet
	if c == null:
		return
	for n in _liste.get_children():
		_liste.remove_child(n)
		n.queue_free()
	var vus: PackedStringArray = get_tree().root.get_node("Partie").carnet
	_titre.text = tr("Carnet de nature (%d/%d)") % [c.trouvees(), c.especes.size()]
	for e in c.especes:
		var connue := vus.has(e.resource_path.get_file().get_basename())
		var nom := Label.new()
		nom.text = e.nom if connue else inconnue
		_liste.add_child(nom)
		var fiche := Label.new()
		fiche.text = e.fiche if connue else indice_inconnue
		fiche.theme_type_variation = &"Discret"
		fiche.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fiche.custom_minimum_size.x = 380
		_liste.add_child(fiche)
