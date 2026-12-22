extends Node
## Bonus du repas (recettes du feu de camp, jeu/recette.gd) : chacun dure un temps, et l'etiquette
## « affichage » montre ceux qui restent. « course » fait courir plus vite, « saut » sauter plus
## haut, « nuit » eclaire autour de Woinux (lumiere « vue_nuit ») pour voir dans le noir,
## « endurance » le laisse courir sans se fatiguer (jeu/endurance.gd).

@export var main: NodePath = ^".."
@export var affichage: NodePath = ^"../Interface/Bonus"
@export var vue_nuit: NodePath = ^"../Joueur/VueNuit"
## Course et saut, en multiple de la normale.
@export var facteur_course := 1.3
@export var facteur_saut := 1.45
## Lumiere de la vue de nuit, a pleine force.
@export var energie_nuit := 1.4
## Nom affiche de chaque bonus.
@export var noms: Dictionary[String, String] = {"course": "course rapide", "saut": "grands sauts", "nuit": "vue de nuit", "endurance": "sans fatigue"}

## Bonus actifs : nom -> secondes restantes.
var actifs := {}
var _course := 0.0
var _saut := 0.0


func _ready() -> void:
	add_to_group("bonus")
	var m := get_node_or_null(main)
	if m:
		_course = m.vitesse_course
		_saut = m.hauteur_saut
	_afficher()


func actif(nom: String) -> bool:
	return actifs.get(nom, 0.0) > 0.0


## Donne les bonus de la recette et l'annonce.
func manger(r: Recette) -> void:
	for b in r.bonus:
		actifs[b] = maxf(actifs.get(b, 0.0), r.duree)
	var p := get_tree().root.get_node("Partie")
	var e := get_tree().get_first_node_in_group("endurance")
	if e:
		e.recuperer(r.energie)
	p.annoncer(tr("Miam : %s !") % tr(r.nom))
	_appliquer(0.0)


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	for b in actifs.keys():
		actifs[b] -= delta
		if actifs[b] <= 0.0:
			actifs.erase(b)
	_appliquer(delta)


func _appliquer(delta: float) -> void:
	var m := get_node_or_null(main)
	if m:
		m.vitesse_course = _course * (facteur_course if actif("course") else 1.0)
		m.hauteur_saut = _saut * (facteur_saut if actif("saut") else 1.0)
	var l := get_node_or_null(vue_nuit) as Light3D
	if l:
		var cible := energie_nuit if actif("nuit") else 0.0
		l.light_energy = move_toward(l.light_energy, cible, energie_nuit * delta) if delta > 0.0 else l.light_energy
		l.visible = l.light_energy > 0.01 or cible > 0.0
	_afficher()


func _afficher() -> void:
	var a := get_node_or_null(affichage) as Label
	if a == null:
		return
	var t: PackedStringArray = []
	for b in actifs:
		var s := ceili(actifs[b])
		t.append("%s %d:%02d" % [tr(noms.get(b, b)), s / 60, s % 60])
	a.text = "\n".join(t)
