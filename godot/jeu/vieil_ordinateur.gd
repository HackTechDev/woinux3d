extends Node3D
## Vieil ordinateur d'un habitant, a l'install party (jeu/install_party.gd, son parent) : eteint
## tant que Linux n'y est pas installe. Les cables a brancher et les etapes d'installation (dans
## le bon ordre) sont reglables ici.

@export var proprietaire := "Gaston"
## Cable -> prise ou le brancher.
@export var cables: Dictionary[String, String] = {"Écran": "Prise vidéo", "Clavier": "Prise USB", "Courant": "Prise secteur"}
## Etapes d'installation, dans le bon ordre (elles sont melangees dans le jeu).
@export var etapes: PackedStringArray = ["Sauvegarder ses fichiers", "Démarrer sur la clé USB de Linux", "Installer Linux", "Redémarrer sur Linux"]
@export var couleur_allume := Color(0.25, 0.6, 1.0)


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): get_parent().installer(self))
	var e := get_node_or_null("Etiquette") as Label3D
	if e:
		e.text = tr("Ordinateur de %s") % proprietaire


func reparee() -> bool:
	return get_parent().reparee(self)


func allumer(oui: bool) -> void:
	var ecran := get_node_or_null("Moniteur/Ecran") as MeshInstance3D
	if ecran == null:
		return
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.03, 0.03, 0.04) if not oui else couleur_allume.darkened(0.5)
	m.emission_enabled = oui
	m.emission = couleur_allume
	m.emission_energy_multiplier = 1.2
	ecran.material_override = m
