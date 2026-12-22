extends Node3D
## Course contre la montre : franchir les fanions enfants dans l'ordre (de haut en bas dans la scene).
## Le chrono part au premier et s'arrete au dernier ; le meilleur temps est garde (Partie.records.course).
## Ajouter, deplacer ou reordonner des fanions dans l'editeur change le parcours.
## Le noeud enfant Fantome (jeu/fantome.gd) rejoue le meilleur trajet avec un Woinux transparent.

## Etiquette du chrono (vide : aucune).
@export var affichage: NodePath = ^"../Interface/Chrono"

var fanions: Array[Fanion] = []
var prochain := 0
var chrono := 0.0
var en_course := false
var fantome: Fantome


func _ready() -> void:
	for c in get_children():
		if c is Fanion:
			fanions.append(c)
			c.franchi.connect(_franchi)
			c.get_node("Numero").text = str(fanions.size()) if fanions.size() > 1 else "Départ"
		elif c is Fantome:
			fantome = c
	if fanions.size() > 1:
		fanions[-1].get_node("Numero").text = "Arrivée"
	_reinitialiser()


func _reinitialiser() -> void:
	prochain = 0
	en_course = false
	if fantome:
		fantome.arreter()
	for i in fanions.size():
		fanions[i].marquer(1 if i == 0 else 0)
	_afficher()


func _process(delta: float) -> void:
	if en_course and not get_tree().paused:
		chrono += delta
		_afficher()


func _franchi(f: Fanion) -> void:
	var i := fanions.find(f)
	if i == 0 and not en_course:  # depart (ou nouveau depart)
		en_course = true
		chrono = 0.0
		Partie.annoncer("Partez ! Fanion suivant : 2")
		if fantome:
			if fantome.a_un_fantome():
				Partie.annoncer("Le fantôme du record court avec toi !")
			fantome.depart()
	elif not en_course or i != prochain:
		return
	f.marquer(2)
	prochain = i + 1
	if prochain >= fanions.size():
		_arrivee()
		return
	fanions[prochain].marquer(1)


func _arrivee() -> void:
	en_course = false
	var record: float = Partie.records["course"]
	var bat := Partie.battre_record("course", chrono)
	if fantome:
		fantome.arrivee(bat)
	if bat:
		Partie.annoncer(tr("Nouveau record : %s !") % temps(chrono))
	else:
		Partie.annoncer(tr("Arrivée en %s (record %s)") % [temps(chrono), temps(record)])
	_afficher()
	get_tree().create_timer(4.0).timeout.connect(_reinitialiser)


func _afficher() -> void:
	var l := get_node_or_null(affichage) as Label
	if not l:
		return
	var t := tr("Course %s") % temps(chrono) if en_course else tr("Course : au fanion Départ")
	if Partie.records["course"] > 0.0:
		t += tr("   record %s") % temps(Partie.records["course"])
	l.text = t


static func temps(s: float) -> String:
	return "%d:%04.1f" % [int(s / 60.0), fmod(s, 60.0)]


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():  # langue changee
		_afficher()
