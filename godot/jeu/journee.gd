extends Node
## Horloge de la partie : l'heure avance pendant qu'on joue (Partie.heure).
## Le ciel, le soleil et les lucioles la suivent.

## Emis quand l'heure change (en heures, de 0 a 24).
signal heure_changee(heure: float)

## Heure au lancement d'une nouvelle partie.
@export_range(0.0, 24.0) var heure_depart := 16.5
## Minutes de jeu par seconde reelle : a 1, la soiree jusqu'a la nuit dure quelques minutes.
@export var minutes_par_seconde := 1.0
## Arreter le temps (pour regler la lumiere dans l'editeur, par exemple).
@export var arretee := false
## Etiquette ou afficher l'heure (vide : aucune).
@export var affichage: NodePath = ^"../Interface/Heure"
## Noeud des saisons, dont le nom s'affiche avec l'heure (vide : aucun).
@export var saisons: NodePath = ^"../Saisons"


func _ready() -> void:
	if Partie.heure < 0.0:
		Partie.heure = heure_depart
	_afficher()


func _process(delta: float) -> void:
	if arretee or get_tree().paused:
		return
	var h: float = Partie.heure + delta * minutes_par_seconde / 60.0
	if h >= 24.0:  # minuit : un jour de plus (saisons)
		Partie.jour = maxi(Partie.jour, 0) + 1
	Partie.heure = fmod(h, 24.0)
	_afficher()


func _afficher() -> void:
	heure_changee.emit(Partie.heure)
	var l := get_node_or_null(affichage) as Label
	if l:
		var s := get_node_or_null(saisons)
		l.text = (tr(s.nom()).capitalize() + " · " if s else "") + texte(Partie.heure)


static func texte(h: float) -> String:
	return TranslationServer.translate("%d h %02d") % [int(h), int(fmod(h, 1.0) * 60.0)]  # traduire
