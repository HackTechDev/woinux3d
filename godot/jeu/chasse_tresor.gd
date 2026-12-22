extends Node3D
## Chasse au tresor : une vieille bouteille (Interaction « Depart ») contient un bout de carte
## dechiree et une enigme. Chaque enigme dit ou fouiller (F) pour deterrer le morceau suivant
## (enfants MorceauCarte, dans l'ordre). La carte complete, une croix marque le tresor (enfant
## Tresor) sur la carte de la foret (Tab) ; y fouiller donne la « recompense ». L'avancee est
## gardee dans Partie.tresor (-1 : pas commencee).

@export var fouille: NodePath = ^"../Fouille"
## Etiquette qui rappelle l'enigme en cours.
@export var affichage: NodePath = ^"../Interface/Enigme"
## Ce que contient le coffre du tresor (sortes du panier).
@export var recompense: Dictionary[String, int] = {"gland": 12, "chataigne": 6, "truffe": 3}
@export var rayon_tresor := 2.5
## Texte de la croix sur la carte.
@export var nom_croix := "Trésor"

var morceaux: Array[MorceauCarte] = []


func _ready() -> void:
	add_to_group("repere_carte")
	for c in get_children():
		if c is MorceauCarte:
			morceaux.append(c)
	var d := get_node_or_null("Depart/Interaction")
	if d:
		d.declenchee.connect(func(_j): lire())
	var f := get_node_or_null(fouille)
	if f:
		f.fouille_finie.connect(func(_t): fouiller(f._devant()))
	_partie().change.connect(_afficher)
	_afficher()


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func etape() -> int:
	return _partie().tresor


## Lit le parchemin de la bouteille : la chasse commence, ou l'enigme en cours est rappelee.
func lire() -> void:
	var p := _partie()
	if p.tresor < 0:
		p.tresor = 0
		p.change.emit()
		p.annoncer(tr("Un bout de carte déchirée ! Au dos, une énigme mène au morceau suivant."))
	elif p.tresor < morceaux.size():
		p.annoncer(tr(morceaux[p.tresor].enigme))
	elif p.tresor == morceaux.size():
		p.annoncer(tr("La carte est complète : une croix marque le trésor (Tab)."))
	else:
		p.annoncer(tr("La bouteille est vide : le trésor est déjà trouvé."))


## Woinux a fouille en p : un morceau ou le tresor est-il la ? Renvoie true si oui.
func fouiller(p: Vector3) -> bool:
	var pa := _partie()
	var e := etape()
	if e < 0:
		return false
	if e < morceaux.size():
		var m := morceaux[e]
		if _distance(p, m.global_position) > m.rayon:
			return false
		pa.tresor = e + 1
		pa.change.emit()
		if pa.tresor < morceaux.size():
			pa.annoncer(tr("Un morceau de carte ! (%d/%d) Une nouvelle énigme est écrite au dos.") % [pa.tresor, morceaux.size()])
		else:
			pa.annoncer(tr("Le dernier morceau ! La carte est complète : une croix marque le trésor (Tab)."))
		return true
	if e == morceaux.size():
		var t := get_node_or_null("Tresor") as Node3D
		if t == null or _distance(p, t.global_position) > rayon_tresor:
			return false
		pa.tresor = e + 1
		for k in recompense:
			pa.panier[k] = pa.panier.get(k, 0) + recompense[k]
		pa.change.emit()
		var t2: PackedStringArray = []
		for k in recompense:
			t2.append("%d %s" % [recompense[k], pa.nom(k, recompense[k])])
		pa.annoncer(tr("Le trésor ! Un vieux coffre plein : %s.") % ", ".join(t2))
		return true
	return false


func _distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Repere a dessiner sur la carte de la foret (jeu/carte.gd) : la croix, une fois la carte complete.
func repere_carte() -> Dictionary:
	var t := get_node_or_null("Tresor") as Node3D
	if t and etape() == morceaux.size():
		return {"position": t.global_position, "texte": tr(nom_croix)}
	return {}


func _afficher() -> void:
	var l := get_node_or_null(affichage) as Label
	if l == null:
		return
	var e := etape()
	if e < 0 or e > morceaux.size():
		l.text = ""
	elif e < morceaux.size():
		l.text = tr("Énigme %d/%d :") % [e + 1, morceaux.size()] + "\n" + tr(morceaux[e].enigme)
	else:
		l.text = tr("Carte au trésor complète : la croix est sur la carte (Tab).")


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_afficher()
