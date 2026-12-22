extends Animal
## Tux de passage : un manchot sort de la foret de temps en temps, traverse la clairiere en se
## dandinant, salue Woinux de l'aileron s'il le croise, puis repart de l'autre cote.
## Si Woinux lui rend son salut (action du mouvement « Saluer ») pendant qu'il est pres, Tux
## devient son compagnon : il le suit, flaire de temps en temps une truffe pres d'un chene et
## montre l'endroit (le noeud Fouille la rend sure), puis rentre au village a la tombee du jour.

## Chemin suivi (points au sol, x et z) ; il le parcourt d'un bout a l'autre.
@export var chemin: PackedVector2Array = [Vector2(-24, 6), Vector2(-9, 4), Vector2(-2, 7), Vector2(7, 6), Vector2(24, 10)]
@export var vitesse := 0.6
## Secondes entre deux passages.
@export var pause := 60.0
## Il salue quand Woinux est a moins de cette distance.
@export var distance_salut := 4.0

@export_group("Compagnon")
## Noeud Scene (son signal « salut ») et noeuds Fouille et Journee.
@export var scene: NodePath = ^"../.."
@export var fouille: NodePath = ^"../../Fouille"
@export var journee: NodePath = ^"../../Journee"
## Distance a laquelle il suit Woinux, et vitesse maximale pour le rattraper.
@export var distance_suivi := 2.2
@export var vitesse_suivi := 2.6
## Secondes entre deux truffes flairees, et distance de recherche autour de Woinux.
@export var flair := 30.0
@export var portee_flair := 12.0
## Heure a laquelle il rentre, et ou (le village, au bout du sentier du sud).
@export var heure_retour := 19.5
@export var village := Vector2(-1.0, -47.0)

enum Etat { PASSAGE, COMPAGNON, INDICE, RETOUR }
var etat := Etat.PASSAGE
var _i := 0
var _attente := 5.0
var _t := 0.0
var _sens := 1
var _a_salue := false
var _flair := 0.0
var _indice := Vector3.INF


func _ready() -> void:
	super()
	visible = false
	var s := get_node_or_null(scene)
	if s and s.has_signal("salut"):
		s.salut.connect(_salue_par_woinux)
	var f := get_node_or_null(fouille)
	if f and f.has_signal("indice_trouve"):
		f.indice_trouve.connect(_indice_trouve)


func _annoncer(t: String) -> void:
	var p := get_tree().root.get_node_or_null("Partie")
	if p:
		p.annoncer(t)


func _salue_par_woinux() -> void:
	if etat == Etat.PASSAGE and visible and _attente <= 0.0 and distance_joueur() < distance_salut * 1.5:
		etat = Etat.COMPAGNON
		_flair = flair * 0.5
		_annoncer("Tux vous accompagne !")


func _indice_trouve() -> void:
	_indice = Vector3.INF
	if etat == Etat.INDICE:
		etat = Etat.COMPAGNON


func _physics_process(delta: float) -> void:
	_t += delta
	match etat:
		Etat.PASSAGE:
			_passage(delta)
		Etat.COMPAGNON, Etat.INDICE:
			_compagnon(delta)
		Etat.RETOUR:
			if _aller(Vector3(village.x, 0, village.y), vitesse_suivi * 0.6, delta) < 0.5:
				visible = false
				etat = Etat.PASSAGE
				_attente = pause
	position.y = sol(position.x, position.z, position.y)


func _heure() -> float:
	var p := get_tree().root.get_node_or_null("Partie")
	return p.heure if p and "heure" in p else 12.0


## Avance vers un point a une vitesse donnee en se dandinant ; renvoie la distance restante.
func _aller(but: Vector3, v: float, delta: float) -> float:
	var d := Vector3(but.x - position.x, 0, but.z - position.z)
	if d.length() > 0.05:
		position += d.normalized() * minf(v * delta, d.length())
		tourner_vers(d, 5.0 * delta)
		_dandiner(true, delta, v)
	else:
		_dandiner(false, delta, v)
	return d.length()


func _dandiner(marche: bool, delta: float, v := 0.6) -> void:
	var c := get_node_or_null("Corps3D") as Node3D
	var ad := get_node_or_null("Corps3D/AileronD") as Node3D
	if c:
		c.rotation.z = sin(_t * 7.0 * maxf(1.0, v / 0.6)) * 0.12 if marche else lerpf(c.rotation.z, 0.0, 5.0 * delta)
	if ad and etat != Etat.INDICE:
		ad.rotation.z = lerpf(ad.rotation.z, 0.0, 6.0 * delta)


func _compagnon(delta: float) -> void:
	if not _joueur:
		return
	if _heure() >= heure_retour or _heure() < 6.0:
		etat = Etat.RETOUR
		_indice = Vector3.INF
		var f := get_node_or_null(fouille)
		if f and "indice" in f:
			f.indice = Vector3.INF
		_annoncer("Tux rentre au village. Bonne nuit !")
		return
	var ad := get_node_or_null("Corps3D/AileronD") as Node3D
	if etat == Etat.INDICE:
		# il attend a cote de l'endroit flaire en agitant l'aileron
		var reste := _aller(_indice + (position - _indice).normalized() * 0.8, vitesse_suivi, delta)
		if reste < 0.1:
			tourner_vers(_indice - position, 5.0 * delta)
			if ad:
				ad.rotation.z = -1.9 + 0.4 * sin(_t * 10.0)
		return
	var j := _joueur.global_position
	var vers := Vector3(position.x - j.x, 0, position.z - j.z)
	var place := j + (vers.normalized() if vers.length() > 0.01 else Vector3.BACK) * distance_suivi
	var ecart := Vector3(place.x - position.x, 0, place.z - position.z).length()
	if ecart > 0.3:
		_aller(place, clampf(ecart * 1.5, vitesse, vitesse_suivi), delta)
	else:
		tourner_vers(Vector3(j.x - position.x, 0, j.z - position.z), 4.0 * delta)
		_dandiner(false, delta)
	if ecart > 25.0:  # trop loin (Woinux a glisse, nage...) : il le rejoint d'un coup
		position = Vector3(place.x, position.y, place.z)
	_flair -= delta
	if _flair <= 0.0:
		_flair = flair
		_flairer()


## Cherche un endroit pres d'un chene, pas encore fouille, et le montre a Woinux.
func _flairer() -> void:
	var f := get_node_or_null(fouille)
	if f == null or not f.has_method("chance"):
		return
	var a := f.get_node_or_null(f.arbres)
	if a == null:
		return
	var j := _joueur.global_position
	var meilleurs := []
	for c in a.get_children():
		if String(c.name).begins_with(f.prefixe_chene) and Vector2(c.global_position.x - j.x, c.global_position.z - j.z).length() < portee_flair:
			for k in 6:
				var p: Vector3 = c.global_position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 6.0) * 2.0
				if f.chance(p) > 0.0:
					meilleurs.append(p)
	if meilleurs.is_empty():
		return
	_indice = meilleurs[randi() % meilleurs.size()]
	_indice.y = sol(_indice.x, _indice.z)
	f.indice = _indice
	etat = Etat.INDICE
	_annoncer("Tux a flairé une truffe : fouillez là où il vous fait signe !")


func _passage(delta: float) -> void:
	if chemin.size() < 2:
		return
	if _attente > 0.0:
		_attente -= delta
		if _attente <= 0.0:  # depart : un coup dans un sens, le suivant dans l'autre
			_i = 0 if _sens > 0 else chemin.size() - 1
			var p := chemin[_i]
			position = Vector3(p.x, sol(p.x, p.y), p.y)
			visible = true
			_a_salue = false
		return
	var j := _i + _sens
	if j < 0 or j >= chemin.size():
		visible = false
		_attente = pause
		_sens = -_sens
		return
	var but := Vector3(chemin[j].x, 0, chemin[j].y)
	var d := Vector3(but.x - position.x, 0, but.z - position.z)
	var salue := distance_joueur() < distance_salut
	if d.length() < 0.1:
		_i = j
	elif not salue:
		position += d.normalized() * minf(vitesse * delta, d.length())
	var c := get_node_or_null("Corps3D") as Node3D
	var ad := get_node_or_null("Corps3D/AileronD") as Node3D
	if salue and not _a_salue:  # Woinux lui rend son salut
		_a_salue = true
		var m := get_tree().current_scene
		if m and "anim" in m and m.anim is Melange:
			m.anim.saluer_en_marchant()
	if salue and _joueur:
		tourner_vers(_joueur.global_position - global_position, 5.0 * delta)
		if c:
			c.rotation.z = lerpf(c.rotation.z, 0.0, 5.0 * delta)
		if ad:
			ad.rotation.z = -1.9 + 0.4 * sin(_t * 10.0)
	else:
		tourner_vers(d, 5.0 * delta)
		if c:  # dandinement
			c.rotation.z = sin(_t * 7.0) * 0.12
		if ad:
			ad.rotation.z = lerpf(ad.rotation.z, 0.0, 6.0 * delta)
