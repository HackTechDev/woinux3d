extends AudioStreamPlayer
## Musique dynamique (pistes sons/musique_*.ogg, creees par scripts/musique.py), en boucle sur le
## bus Musique. La piste suit le lieu, puis l'heure, puis la saison : la grotte et le village
## (quand Woinux est assez pres de leur repere sous Lieux), la nuit, l'hiver, et sinon la
## promenade. Un changement de piste se fait par un fondu enchaine avec le lecteur enfant
## « Relais ». La musique se fond et se met en pause quand celle du Spectacle commence (noeud
## BandeSon), puis reprend la ou elle s'etait arretee.

@export var volume := -9.0
## Volume en moins la nuit (dB), entre « soir » et « matin ».
@export var nuit := -2.0
@export_range(0.0, 24.0, 0.5) var soir := 21.0
@export_range(0.0, 24.0, 0.5) var matin := 6.0
## Secondes du fondu de sortie (quand le Spectacle commence) et de retour.
@export var fondu_sortie := 1.0
@export var fondu_retour := 4.0
## Lecteurs qui font taire la musique tant qu'ils jouent.
@export var prioritaires: Array[NodePath] = [^"../BandeSon"]

@export_group("Pistes")
## Piste de promenade (par defaut) ; les autres la remplacent quand leur condition est remplie.
@export var promenade: AudioStream
@export var piste_nuit: AudioStream
@export var piste_hiver: AudioStream
@export var piste_village: AudioStream
@export var lieu_village: NodePath = ^"../Lieux/Village"
@export var rayon_village := 24.0
@export var piste_grotte: AudioStream
@export var lieu_grotte: NodePath = ^"../Lieux/Grotte"
@export var rayon_grotte := 14.0
## Secondes du fondu enchaine entre deux pistes.
@export var fondu := 4.0
@export var joueur: NodePath = ^"../Joueur"
@export var saisons: NodePath = ^"../Saisons"

var _force := 0.0
var _nuit := 0.0
var _actif := 0  # 0 : ce lecteur ; 1 : Relais
var _poids := [1.0, 0.0]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # elle continue dans les menus et en pause
	if promenade == null:
		promenade = stream
	stream = _choisir()
	volume_db = -80.0
	play()


func _occupe() -> bool:
	for p in prioritaires:
		var n := get_node_or_null(p)
		if n and n.get("playing"):
			return true
	return false


func _lecteurs() -> Array[AudioStreamPlayer]:
	var l: Array[AudioStreamPlayer] = [self]
	var r := get_node_or_null("Relais") as AudioStreamPlayer
	if r:
		l.append(r)
	return l


func _pres(lieu: NodePath, rayon: float) -> bool:
	var j := get_node_or_null(joueur) as Node3D
	var l := get_node_or_null(lieu) as Node3D
	if j == null or l == null:
		return false
	var d := j.global_position - l.global_position
	return Vector2(d.x, d.z).length() < rayon


func est_nuit() -> bool:
	var p := get_tree().root.get_node_or_null("Partie")
	if p == null:
		return false
	var h: float = p.heure
	return h >= soir or h < matin


## La piste qui devrait jouer maintenant.
func _choisir() -> AudioStream:
	if piste_grotte and _pres(lieu_grotte, rayon_grotte):
		return piste_grotte
	if piste_village and _pres(lieu_village, rayon_village):
		return piste_village
	if piste_nuit and est_nuit():
		return piste_nuit
	var s := get_node_or_null(saisons)
	if piste_hiver and s and s.has_method("saison") and s.saison() == 3:  # Saison.HIVER
		return piste_hiver
	return promenade


func piste() -> AudioStream:
	return _lecteurs()[_actif].stream


func _changer(cible: AudioStream) -> void:
	var l := _lecteurs()
	if l.size() < 2:
		stream = cible
		play()
		return
	var autre := 1 - _actif
	if l[autre].stream != cible or not l[autre].playing:
		l[autre].stream = cible
		l[autre].play()
	_actif = autre


func _process(delta: float) -> void:
	if _occupe():
		_force = move_toward(_force, 0.0, delta / maxf(fondu_sortie, 0.01))
	else:
		_force = move_toward(_force, 1.0, delta / maxf(fondu_retour, 0.01))
	_nuit = move_toward(_nuit, 1.0 if est_nuit() else 0.0, delta / 5.0)
	var cible := _choisir()
	if cible and cible != piste():
		_changer(cible)
	var l := _lecteurs()
	for i in l.size():
		_poids[i] = move_toward(_poids[i], 1.0 if i == _actif else 0.0, delta / maxf(fondu, 0.01))
		var a := l[i]
		a.volume_db = volume + nuit * _nuit + linear_to_db(maxf(_force * _poids[i], 0.0001))
		a.stream_paused = _force <= 0.0
		if i != _actif and _poids[i] <= 0.0 and a.playing:
			a.stop()
