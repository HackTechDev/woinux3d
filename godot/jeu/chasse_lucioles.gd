extends Node3D
## Chasse aux lucioles : en attraper « objectif » avant la nuit (heure_nuit, horloge Journee).
## Les lucioles sont creees au lancement autour de la clairiere ; leur modele est jeu/objets/luciole.tscn.

@export var luciole: PackedScene = preload("res://jeu/objets/luciole.tscn")
## Nombre de lucioles lachees, et nombre a attraper.
@export var nombre := 16
@export var objectif := 10
## Heure ou la nuit tombe et ou la chasse s'arrete.
@export_range(0.0, 24.0) var heure_nuit := 21.0
## Les lucioles se repartissent entre rayon_min et rayon_max du centre de la clairiere.
@export var rayon_min := 4.0
@export var rayon_max := 15.0
## Etiquette du compteur (vide : aucune).
@export var affichage: NodePath = ^"../Interface/Lucioles"
@export var joueur: NodePath = ^"../Joueur"

var finie := false
var _lachees := false


func _ready() -> void:
	Partie.change.connect(_afficher)
	_afficher()


func _physics_process(_delta: float) -> void:
	if not _lachees:  # au premier pas de physique, le sol peut etre sonde
		_lachees = true
		_lacher()
	if not finie and Partie.heure >= heure_nuit and Partie.heure < heure_nuit + 1.0:
		_finir(false)


func _lacher() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	var espace := get_world_3d().direct_space_state
	for i in maxi(0, nombre - Partie.lucioles):
		var a := rng.randf() * TAU
		var r := rng.randf_range(rayon_min, rayon_max)
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		var impact := espace.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 30, p + Vector3.DOWN * 30, 2))
		var l: Luciole = luciole.instantiate()
		l.name = "Luciole%d" % (i + 1)
		l.sol = impact.position.y if impact else 0.0
		p.y = l.sol + 1.0
		l.position = p
		l.joueur = get_node_or_null(joueur)
		add_child(l)


func _afficher() -> void:
	var l := get_node_or_null(affichage) as Label
	if l:
		l.text = tr("Lucioles %d/%d") % [Partie.lucioles, objectif]
	if not finie and Partie.lucioles >= objectif:
		_finir(true)


func _finir(reussie: bool) -> void:
	finie = true
	if reussie:
		Partie.annoncer(tr("Bravo : %d lucioles attrapées avant la nuit !") % Partie.lucioles)
	else:
		Partie.annoncer(tr("La nuit tombe : %d lucioles sur %d") % [Partie.lucioles, objectif])


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():  # langue changee
		_afficher()
