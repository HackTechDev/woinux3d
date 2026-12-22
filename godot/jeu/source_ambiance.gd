class_name SourceAmbiance
extends AudioStreamPlayer3D
## Source d'un son d'ambiance, plus forte quand Woinux s'en approche (reglages de l'AudioStreamPlayer3D :
## unit_size, max_distance...). Le son joue en boucle (intervalle_max a 0) ou revient de temps en
## temps, seulement aux heures, saisons et temps choisis ; il se fond quand il commence ou s'arrete.

## Heures ou le son joue (debut > fin : passe minuit, ex. 20 -> 6). debut == fin : toute la journee.
@export_range(0.0, 24.0, 0.5) var debut := 0.0
@export_range(0.0, 24.0, 0.5) var fin := 0.0
## Saisons ou le son joue : printemps, ete, automne, hiver.
@export var saisons: Array[bool] = [true, true, true, true]
## Temps ou le son joue : beau, pluie, brume, neige.
@export var temps: Array[bool] = [true, true, true, true]
## Secondes entre deux sons (tire au hasard) ; 0 et 0 : en boucle continue.
@export var intervalle_min := 0.0
@export var intervalle_max := 0.0
## Volume quand il joue (dB), et secondes du fondu.
@export var volume := 0.0
@export var fondu := 3.0
## Pour une source qui suit un noeud (le vent suit la camera) : chemin du noeud, sinon vide.
@export var suivre: NodePath
@export var saisons_noeud: NodePath = ^"../../Saisons"
@export var meteo: NodePath = ^"../../Meteo"
## Volume en plus selon le temps (beau, pluie, brume, neige), en dB : le vent souffle fort sous la pluie.
@export var selon_temps: Array[float] = [0.0, 0.0, 0.0, 0.0]

var _force := 0.0  # 0 : muet, 1 : plein volume
var _attente := 0.0


func _ready() -> void:
	_attente = randf_range(0.5, maxf(intervalle_min, 1.0))
	_force = 1.0 if actif() else 0.0
	_maj_volume()
	if continu() and _force > 0.0:
		play(randf() * _longueur())


func continu() -> bool:
	return intervalle_max <= 0.0


func _longueur() -> float:
	return stream.get_length() if stream else 0.0


## Le son doit-il jouer maintenant ?
func actif() -> bool:
	var p := get_tree().root.get_node_or_null("Partie")
	if p and debut != fin:
		var h: float = p.heure
		var dedans := (h >= debut and h < fin) if debut < fin else (h >= debut or h < fin)
		if not dedans:
			return false
	var s := get_node_or_null(saisons_noeud)
	if s and s.has_method("saison") and not saisons[clampi(s.saison(), 0, 3)]:
		return false
	var m := get_node_or_null(meteo)
	if m and "temps" in m and not temps[clampi(m.temps, 0, 3)]:
		return false
	return true


func _maj_volume() -> void:
	var m := get_node_or_null(meteo)
	var plus: float = selon_temps[clampi(m.temps, 0, 3)] if m and "temps" in m else 0.0
	volume_db = volume + plus + linear_to_db(maxf(_force, 0.0001))


func _process(delta: float) -> void:
	var cible := get_node_or_null(suivre) as Node3D if suivre != NodePath() else null
	if cible:
		global_position = cible.global_position
	var veut := actif()
	_force = move_toward(_force, 1.0 if veut else 0.0, delta / maxf(fondu, 0.01))
	_maj_volume()
	if continu():
		if _force > 0.0 and not playing:
			play()
		elif _force <= 0.0 and playing:
			stop()
		return
	_attente -= delta
	if _attente <= 0.0:
		_attente = randf_range(intervalle_min, intervalle_max)
		if veut:
			play()
