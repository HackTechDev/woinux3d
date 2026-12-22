extends Node3D
## Cinematique d'ouverture, au debut d'une nouvelle partie : Woinux se reveille devant sa cabane
## (repere « reveil »), puis la camera (enfant Camera) survole la foret et revient se placer derriere
## lui. Tout se regle dans l'animation « animation » de l'enfant Animation : trajet de la camera,
## gestes de Woinux (pistes de methode « geste ») et titres (enfant Texte). Echap, Entree ou E passe.

signal finie

## Decocher pour ne jamais jouer la cinematique (les tests la coupent).
@export var active := true
@export var main: NodePath = ^".."
@export var reveil: NodePath = ^"../Sommeil/Reveil"
@export var animation := "survol"
## Heure du reveil (-1 : garder l'heure de la partie).
@export_range(-1.0, 24.0, 0.25) var heure := 10.0
## Secondes pour rejoindre la camera du jeu a la fin.
@export var duree_raccord := 1.5
## Noeud des lieux, tous charges pendant le survol.
@export var lieux: NodePath = ^"../Lieux"

var en_cours := false
var _raccord := -1.0
var _depart := Transform3D.IDENTITY


func _ready() -> void:
	_texte(false)
	var a := get_node_or_null("Animation") as AnimationPlayer
	if a:
		a.animation_finished.connect(func(_n): _rejoindre())


## Titres de l'enfant Texte (un CanvasLayer), montres pendant la cinematique seulement.
func _texte(oui: bool) -> void:
	var t := get_node_or_null("Texte") as CanvasLayer
	if t:
		t.visible = oui


func _main() -> Node:
	return get_node_or_null(main)


func jouer() -> void:
	var m := _main()
	if m == null:
		return
	en_cours = true
	if heure >= 0.0:
		Partie.heure = heure
	m.jouer_librement()
	m.commandes_bloquees = true
	var r := get_node_or_null(reveil) as Node3D
	if r:
		m.joueur.global_position = r.global_position
		m.joueur.rotation.y = r.global_rotation.y
		m.joueur.velocity = Vector3.ZERO
	m.camera_angle = m.joueur.rotation.y + PI  # a la fin, la camera du jeu sera derriere lui
	_lieux(true)
	_texte(true)
	(get_node("Camera") as Camera3D).make_current()
	var a := get_node_or_null("Animation") as AnimationPlayer
	if a and a.has_animation(animation):
		a.play(animation)
	else:
		_rejoindre()


## Appele par les pistes de methode de l'animation : Woinux joue ce geste.
func geste(nom: String) -> void:
	var m := _main()
	if m and m.anim.has_animation(nom):
		m._jouer(nom)


func _lieux(tous: bool) -> void:
	var l := get_node_or_null(lieux)
	if l:
		for c in l.get_children():
			if c is Lieu:
				c.toujours = tous


func passer() -> void:
	var a := get_node_or_null("Animation") as AnimationPlayer
	if a:
		a.stop()
	geste(_main().animation_arret)
	_rejoindre()


func _rejoindre() -> void:
	if _raccord >= 0.0 or not en_cours:
		return
	_raccord = 0.0
	_depart = (get_node("Camera") as Camera3D).global_transform


func _process(delta: float) -> void:
	if _raccord < 0.0:
		return
	_raccord += delta / maxf(duree_raccord, 0.01)
	var m := _main()
	var c := get_node("Camera") as Camera3D
	var k := smoothstep(0.0, 1.0, minf(_raccord, 1.0))
	c.global_transform = _depart.interpolate_with(m.camera.global_transform, k)
	if _raccord >= 1.0:
		_raccord = -1.0
		en_cours = false
		m.camera.make_current()
		m.commandes_bloquees = false
		_lieux(false)
		_texte(false)
		finie.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not en_cours or _raccord >= 0.0 or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept") or event.is_action_pressed("interagir"):
		passer()
		get_viewport().set_input_as_handled()
