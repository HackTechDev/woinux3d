extends SceneTree
## Base des tests automatiques (lances par scripts/tester.sh, sans fenetre). Un test etend ce script,
## ecrit etapes(n) (appelee a chaque image, n compte les images a 60 par seconde) et appelle
## verifier(condition, message) puis finir(). Il echoue si une verification rate ou s'il depasse
## « limite » images ; le code de sortie dit le resultat (0 : reussi).

var scene: Node
var partie: Node
var limite := 1200
var _n := 0
var _echecs := 0
var _fini := false


func _initialize() -> void:
	scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	partie = root.get_node("Partie")


func _process(_delta: float) -> bool:
	_n += 1
	if _fini:
		return false
	if _n == 2:
		var o := scene.get_node_or_null("Ouverture")
		if o:
			o.active = false  # pas de cinematique d'ouverture dans les tests
		scene.get_node("Interface/Menu").jouer()
		scene.get_node("Journee").arretee = true
		partie.heure = 12.0
	if _n >= 3:
		etapes(_n - 3)
	if _n > limite and not _fini:
		verifier(false, "le test n'a pas fini en %d images" % limite)
		finir()
	return false


## A ecrire dans chaque test.
func etapes(_n: int) -> void:
	finir()


func verifier(condition: bool, message: String) -> void:
	print(("  ok      " if condition else "  ÉCHEC   ") + message)
	if not condition:
		_echecs += 1


## Presse ou relache une action des Controles.
func action(nom: String, presse: bool) -> void:
	var e := InputEventAction.new()
	e.action = nom
	e.pressed = presse
	e.strength = 1.0 if presse else 0.0
	Input.parse_input_event(e)


func finir() -> void:
	if _fini:
		return
	_fini = true
	print("RÉSULTAT %s : %s" % [get_script().resource_path.get_file(), "réussi" if _echecs == 0 else "%d échec(s)" % _echecs])
	quit(0 if _echecs == 0 else 1)
