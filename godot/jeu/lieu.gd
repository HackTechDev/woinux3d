class_name Lieu
extends Node3D
## Lieu de la foret (ruisseau, cabane, rochers, village), charge quand Woinux approche et retire
## quand il s'eloigne, pour ne pas tout garder en memoire ni tout dessiner.
## Le lieu est la scene « scene », en coordonnees du monde ; ce noeud marque son centre, d'ou se
## mesurent les distances.

@export_file("*.tscn") var scene := ""
## Distance (au sol) a laquelle le lieu se charge, et a laquelle il est retire.
@export var distance_chargement := 38.0
@export var distance_retrait := 48.0
## Charger tout de suite, sans attendre (pour le voir dans le jeu depuis l'editeur, par exemple).
@export var toujours := false
@export var joueur: NodePath = ^"../../Joueur"

var instance: Node3D
var _demande := false


func charge() -> bool:
	return instance != null


func _process(_delta: float) -> void:
	var j := get_node_or_null(joueur) as Node3D
	var d := INF
	if j:
		d = Vector2(j.global_position.x - global_position.x, j.global_position.z - global_position.z).length()
	if not instance and (toujours or d < distance_chargement):
		if not _demande:
			_demande = ResourceLoader.load_threaded_request(scene) == OK
		elif ResourceLoader.load_threaded_get_status(scene) == ResourceLoader.THREAD_LOAD_LOADED:
			instance = (ResourceLoader.load_threaded_get(scene) as PackedScene).instantiate()
			instance.top_level = true
			add_child(instance)
			instance.global_transform = Transform3D.IDENTITY
			_demande = false
	elif instance and not toujours and d > distance_retrait:
		instance.queue_free()
		instance = null
