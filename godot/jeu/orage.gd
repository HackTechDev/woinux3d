extends Node
## Orage (meteo en pluie avec « orage » vrai, action M apres la pluie) : des eclairs illuminent la
## foret (lumiere enfant « Eclair »), suivis du tonnerre (lecteur enfant « Tonnerre ») d'autant plus
## tard que l'eclair est loin : trois secondes d'ecart, c'est environ un kilometre. Woinux a peur
## (l'air inquiet) tant qu'il n'est pas a l'abri : dans la cabane ou au village (« abris »), ou,
## faute de mieux, sous un arbre, ce qui donne une page du journal sur les vrais dangers de l'orage.

@export var meteo: NodePath = ^"../Meteo"
@export var joueur: NodePath = ^"../Joueur"
@export var expressions: NodePath = ^"../Joueur/Woinux/Squelette/Skeleton3D/Expressions"
## Secondes entre deux eclairs (au hasard entre ces bornes).
@export var intervalle_min := 6.0
@export var intervalle_max := 16.0
## Distance de l'eclair (km) au hasard, et vitesse du son (km/s) : le tonnerre arrive apres.
@export var distance_min := 0.4
@export var distance_max := 4.0
@export var vitesse_son := 0.34
## Energie de la lumiere de l'eclair au plus fort.
@export var eclat := 9.0
## Abris surs (noeuds Node3D) et leur rayon.
@export var abris: Array[NodePath] = [^"../Lieux/Cabane", ^"../Lieux/Village"]
@export var rayons_abris: PackedFloat32Array = [7.0, 14.0]
## Arbres sous lesquels se blottir faute de mieux, et a quelle distance du tronc.
@export var arbres: NodePath = ^"../Clairiere/Arbres"
@export var rayon_arbre := 2.4
@export var texte_peur := "Woinux a peur de l'orage ! Mets-le à l'abri, dans la cabane ou au village."
@export var texte_abri := "Woinux est à l'abri. Compte les secondes entre l'éclair et le tonnerre : trois secondes, c'est environ un kilomètre."
@export var texte_arbre := "Blotti sous un arbre, Woinux est moins mouillé… mais en vrai, c'est dangereux !"
@export var titre_page := "Que faire pendant un orage ?"
@export_multiline var texte_page := "La foudre tombe souvent sur ce qui dépasse : un arbre isolé, un poteau, une personne au milieu d'un champ. Ne t'abrite donc jamais sous un arbre : rentre dans une maison ou une voiture, et éloigne-toi de l'eau. Pour savoir si l'orage approche, compte les secondes entre l'éclair et le tonnerre, puis divise par trois : tu as la distance en kilomètres."

var abrite := 0  # 0 : dehors ; 1 : sous un arbre ; 2 : a l'abri
var _attente := 3.0
var _eclair := -1.0  # temps depuis le dernier eclair
var _tonnerres: Array[float] = []
var _avait_orage := false
var _dit := {}


func _actif() -> bool:
	var m := get_node_or_null(meteo)
	return m != null and m.get("orage") == true


func _process(delta: float) -> void:
	var actif := _actif()
	if actif and not _avait_orage:
		_dit = {}
		_attente = 2.0
	_avait_orage = actif
	_lumiere(delta)
	for i in range(_tonnerres.size() - 1, -1, -1):
		_tonnerres[i] -= delta
		if _tonnerres[i] <= 0.0:
			_tonnerres.remove_at(i)
			var t := get_node_or_null("Tonnerre") as AudioStreamPlayer
			if t:
				t.play()
	if not actif:
		abrite = 2
		return
	_attente -= delta
	if _attente <= 0.0:
		eclair()
		_attente = randf_range(intervalle_min, intervalle_max)
	_abri()


## Un eclair, et son tonnerre plus tard ; rend le delai du tonnerre.
func eclair() -> float:
	_eclair = 0.0
	var d := randf_range(distance_min, distance_max)
	var delai := d / maxf(vitesse_son, 0.01)
	_tonnerres.append(delai)
	return delai


func _lumiere(delta: float) -> void:
	var l := get_node_or_null("Eclair") as Light3D
	if l == null:
		return
	if _eclair < 0.0:
		l.visible = false
		return
	_eclair += delta
	# deux eclats rapides, puis la lumiere s'eteint
	var k := 0.0
	if _eclair < 0.08:
		k = 1.0
	elif _eclair < 0.16:
		k = 0.2
	elif _eclair < 0.3:
		k = 0.8
	elif _eclair < 0.6:
		k = 0.8 * (1.0 - (_eclair - 0.3) / 0.3)
	else:
		_eclair = -1.0
	l.visible = k > 0.0
	l.light_energy = eclat * k


func _abri() -> void:
	var j := get_node_or_null(joueur) as Node3D
	if j == null:
		return
	var avant := abrite
	abrite = 0
	for i in abris.size():
		var a := get_node_or_null(abris[i]) as Node3D
		var r := rayons_abris[i] if i < rayons_abris.size() else 8.0
		if a and _plat(a.global_position, j.global_position) < r:
			abrite = 2
	if abrite == 0:
		var ar := get_node_or_null(arbres)
		if ar:
			for t in ar.get_children():
				if t is Node3D and _plat(t.global_position, j.global_position) < rayon_arbre:
					abrite = 1
					break
	var p := get_tree().root.get_node("Partie")
	if abrite == 0:
		var e := get_node_or_null(expressions)
		if e:
			e.exprimer("inquiet", 0.5)
		_une_fois("peur", texte_peur)
	elif abrite == 1 and avant != 1:
		_une_fois("arbre", texte_arbre)
		p.decouvrir("orage", titre_page, texte_page)
	elif abrite == 2 and avant != 2:
		_une_fois("abri", texte_abri)


func _une_fois(cle: String, texte: String) -> void:
	if _dit.has(cle):
		return
	_dit[cle] = true
	get_tree().root.get_node("Partie").annoncer(tr(texte))


func _plat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
