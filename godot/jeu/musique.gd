extends AudioStreamPlayer
## Musique de promenade (sons/musique_promenade.ogg, creee par scripts/musique.py), en boucle sur
## le bus Musique. Elle se fond et se met en pause quand la musique du Spectacle commence (noeud
## BandeSon), puis reprend la ou elle s'etait arretee ; elle se fait plus discrete la nuit.

@export var volume := -9.0
## Volume en moins la nuit (dB), entre « soir » et « matin ».
@export var nuit := -5.0
@export_range(0.0, 24.0, 0.5) var soir := 21.0
@export_range(0.0, 24.0, 0.5) var matin := 6.0
## Secondes du fondu de sortie (quand le Spectacle commence) et de retour.
@export var fondu_sortie := 1.0
@export var fondu_retour := 4.0
## Lecteurs qui font taire la musique tant qu'ils jouent.
@export var prioritaires: Array[NodePath] = [^"../BandeSon"]

var _force := 0.0
var _nuit := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # elle continue dans les menus et en pause
	volume_db = -80.0
	play()


func _occupe() -> bool:
	for p in prioritaires:
		var n := get_node_or_null(p)
		if n and n.get("playing"):
			return true
	return false


func _process(delta: float) -> void:
	var cache := _occupe()
	if cache:
		_force = move_toward(_force, 0.0, delta / maxf(fondu_sortie, 0.01))
	else:
		_force = move_toward(_force, 1.0, delta / maxf(fondu_retour, 0.01))
	var p := get_tree().root.get_node_or_null("Partie")
	var est_nuit := false
	if p:
		var h: float = p.heure
		est_nuit = h >= soir or h < matin
	_nuit = move_toward(_nuit, 1.0 if est_nuit else 0.0, delta / 5.0)
	stream_paused = _force <= 0.0
	volume_db = volume + nuit * _nuit + linear_to_db(maxf(_force, 0.0001))
