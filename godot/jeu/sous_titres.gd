extends Label
## Sous-titres des bruits importants (reglage Sous-titres du menu) : la voix de Woinux, l'envol
## d'un oiseau tout pres, le plongeon dans l'eau, la pluie qui commence. Chaque ligne reste
## « duree » secondes ; d'autres noeuds peuvent appeler afficher(texte).

@export var voix: NodePath = ^"../../Joueur/Voix"
@export var patauger: NodePath = ^"../../Joueur/Patauger"
@export var meteo: NodePath = ^"../../Meteo"
@export var joueur: NodePath = ^"../../Joueur"
## Etiquette d'aide du bas de l'ecran : les sous-titres se placent juste au-dessus.
@export var aide: NodePath = ^"../Aide"
## Texte de chaque humeur de la voix.
@export var textes_voix: Dictionary[String, String] = {
	"content": "[Woinux grogne de plaisir]",
	"petit": "[petit grognement]",
	"surpris": "[Woinux pousse un cri de surprise]",
	"decu": "[grognement déçu]",
	"salut": "[Woinux pousse un petit cri joyeux]",
	"fouille": "[Woinux renifle et grogne dans la terre]",
	"ronflement": "[Woinux ronfle]",
}
@export var texte_oiseau := "[un oiseau s'envole]"
@export var texte_eau := "[plouf]"
@export var textes_temps := PackedStringArray(["[le vent se calme]", "[la pluie se met à tomber]", "[la brume se lève]", "[il neige sans bruit]"])
@export var distance_oiseau := 8.0
@export var duree := 2.5
## Montrer les sous-titres (regle par le noeud Reglages).
@export var actifs := false

var _lignes: Array = []  # [texte, temps restant]
var _dans := false
var _temps := -1


func _ready() -> void:
	text = ""
	var v := get_node_or_null(voix)
	if v and v.has_signal("parle"):
		v.parle.connect(func(h): if textes_voix.has(h): afficher(textes_voix[h]))
	_brancher.call_deferred()


func _brancher() -> void:
	for o in get_tree().get_nodes_in_group("oiseau"):
		if o.has_signal("envole"):
			o.envole.connect(_oiseau.bind(o))


func _oiseau(o: Node3D) -> void:
	var j := get_node_or_null(joueur) as Node3D
	if j and o.global_position.distance_to(j.global_position) < distance_oiseau:
		afficher(texte_oiseau)


func afficher(t: String) -> void:
	if not actifs:
		return
	for l in _lignes:
		if l[0] == t:
			l[1] = duree
			return
	_lignes.append([t, duree])
	if _lignes.size() > 2:
		_lignes.pop_front()


func _process(delta: float) -> void:
	var p := get_node_or_null(patauger)
	if p and "dans" in p:
		var d: bool = p.dans != null
		if d and not _dans:
			afficher(texte_eau)
		_dans = d
	var m := get_node_or_null(meteo)
	if m:
		if _temps >= 0 and m.temps != _temps and m.temps < textes_temps.size():
			afficher(textes_temps[m.temps])
		_temps = m.temps
	for l in _lignes:
		l[1] -= delta
	_lignes = _lignes.filter(func(l): return l[1] > 0.0)
	text = "\n".join(_lignes.map(func(l): return tr(l[0])))
	visible = actifs and text != ""
	var a := get_node_or_null(aide) as Control
	if visible and a and a.visible and a.text != "":
		var bas := a.position.y + a.size.y - a.get_minimum_size().y  # haut du texte de l'aide
		position.y = bas - size.y - 8.0
