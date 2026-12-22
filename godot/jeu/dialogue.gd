extends PanelContainer
## Bulle de dialogue des habitants du village : nom en haut, texte dessous. Elle se ferme apres
## « duree » secondes, ou quand Woinux s'eloigne de son interlocuteur.

@export var duree := 6.0
@export var distance := 5.0
@export var joueur: NodePath = ^"../../Joueur"

var _reste := 0.0
var _qui: Node3D


func _ready() -> void:
	visible = false


func dire(nom: String, texte: String, qui: Node3D = null) -> void:
	(get_node("Marge/Lignes/Nom") as Label).text = nom
	(get_node("Marge/Lignes/Texte") as Label).text = texte
	_qui = qui
	_reste = duree
	visible = true


func _process(delta: float) -> void:
	if not visible:
		return
	_reste -= delta
	var j := get_node_or_null(joueur) as Node3D
	if _reste <= 0.0 or (j and _qui and is_instance_valid(_qui) and j.global_position.distance_to(_qui.global_position) > distance):
		visible = false
