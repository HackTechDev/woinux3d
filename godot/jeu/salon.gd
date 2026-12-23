extends Node
## Mode salon, pour les stands et les evenements de l'association : la partie repart du debut
## apres « delai » secondes sans joueur, le menu ne propose plus de quitter ni de changer de
## partie, et en attendant le menu vivant (jeu/menu_vivant.gd) promene Woinux en demonstration.
## La partie du salon a son propre fichier (« fichier ») : les parties enregistrees ne sont pas
## touchees. On l'active ici (« actif »), en lancant le jeu avec « -- --salon », ou dans la
## version web avec « ?salon » au bout de l'adresse.

@export var actif := false
@export var delai := 180.0
@export var fichier := "user://salon.cfg"
## Boutons du menu de depart caches en mode salon.
@export var menu: NodePath = ^"../Interface/Menu"
@export var boutons_caches: Array[StringName] = [
	&"Quitter",
	&"Parties",
	&"Nouvelle",
]
@export var sauvegarde: NodePath = ^"../Sauvegarde"
@export var plein_ecran := true
## Annonce quelques secondes avant de recommencer.
@export var avertissement := 15.0
@export var texte_avertissement := "Plus personne ? La partie recommence dans %d s."

var inactif := 0.0
var _touche := false  # quelqu'un a joue depuis le dernier depart
var _averti := false


## Le mode salon est-il demande (ici, en ligne de commande ou dans l'adresse web) ?
func est_actif() -> bool:
	if actif or OS.get_cmdline_user_args().has("--salon") or OS.get_cmdline_args().has("--salon"):
		return true
	if OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge"):
		var q = JavaScriptBridge.eval("window.location.search", true)
		return q is String and q.contains("salon")
	return false


func _ready() -> void:
	if not est_actif():
		set_process(false)
		set_process_input(false)
		return
	add_to_group("salon")
	if plein_ecran and not OS.has_feature("web"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_cacher.call_deferred()


func _cacher() -> void:
	var m := get_node_or_null(menu)
	if m == null:
		return
	for b in boutons_caches:
		var n := m.get_node_or_null(NodePath("Choix/" + String(b))) as CanvasItem
		if n:
			n.visible = false
			n.set_meta("salon", true)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.relative.length() < 3.0:
		return  # la souris qui tremble ne compte pas
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventMouseMotion or event is InputEventScreenTouch:
		inactif = 0.0
		_touche = true
		_averti = false


func _process(delta: float) -> void:
	_cacher()  # le menu remontre ses boutons a chaque ouverture
	if not _touche:
		return
	inactif += delta
	if not _averti and inactif >= delai - avertissement:
		_averti = true
		get_tree().root.get_node("Partie").annoncer(tr(texte_avertissement) % ceili(avertissement))
	if inactif >= delai:
		recommencer()


func recommencer() -> void:
	_touche = false
	inactif = 0.0
	var s := get_node_or_null(sauvegarde)
	if s and s.has_method("nouvelle_partie"):
		s.nouvelle_partie()
