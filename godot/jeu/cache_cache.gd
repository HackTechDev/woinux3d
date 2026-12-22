extends Node3D
## Cache-cache avec les ecureuils : au pied de l'arbre de l'ecureuil, E (Interaction enfant) lance
## la partie. « nombre » ecureuils se cachent derriere des arbres a moins de « rayon », du cote
## oppose a Woinux, et passent la tete de temps en temps ; il faut s'approcher de chacun avant
## la fin du temps. Le meilleur temps est garde (Partie.records.cache_cache).

@export var ecureuil: PackedScene = preload("res://jeu/animaux/ecureuil.tscn")
@export var arbres: NodePath = ^"../Clairiere/Arbres"
@export var joueur: NodePath = ^"../Joueur"
## Etiquette ou s'affichent le temps et le compte.
@export var affichage: NodePath = ^"../Interface/CacheCache"
@export var nombre := 3
@export var duree := 90.0
@export var rayon := 22.0
## Distance a laquelle Woinux trouve un ecureuil cache.
@export var distance_trouve := 1.8

var en_cours := false
var temps := 0.0
var _caches: Array[Node3D] = []
var _trouves := 0
var _t := 0.0


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): commencer())
	_afficher("")


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func _afficher(t: String) -> void:
	var l := get_node_or_null(affichage) as Label
	if l:
		l.text = t


func commencer() -> void:
	if en_cours:
		return
	var a := get_node_or_null(arbres)
	var j := get_node_or_null(joueur) as Node3D
	if a == null or j == null:
		return
	var candidats: Array[Node3D] = []
	for t in a.get_children():
		var d := Vector2(t.global_position.x - global_position.x, t.global_position.z - global_position.z).length()
		if d > 5.0 and d < rayon:
			candidats.append(t)
	candidats.shuffle()
	for c in _caches:
		c.queue_free()
	_caches.clear()
	for t in candidats.slice(0, nombre):
		var e: Node3D = ecureuil.instantiate()
		e.set_script(null)  # c'est ce noeud qui le dirige
		e.name = "Cache%d" % (_caches.size() + 1)
		add_child(e)
		# derriere le tronc, du cote oppose a Woinux
		var loin := Vector3(t.global_position.x - j.global_position.x, 0, t.global_position.z - j.global_position.z).normalized()
		var p: Vector3 = t.global_position + loin * 0.55 * t.global_basis.get_scale().x
		e.global_position = Vector3(p.x, t.global_position.y, p.z)
		e.look_at(Vector3(t.global_position.x, e.global_position.y, t.global_position.z), Vector3.UP, true)
		e.set_meta("tronc", t.global_position)
		_caches.append(e)
	_trouves = 0
	temps = 0.0
	en_cours = true
	_partie().annoncer(tr("Cache-cache : trouvez les %d écureuils cachés derrière les arbres !") % _caches.size())


func _process(delta: float) -> void:
	_t += delta
	if not en_cours:
		return
	temps += delta
	var j := get_node_or_null(joueur) as Node3D
	for e in _caches:
		if e.get_meta("trouve", false):
			continue
		# il passe la tete de temps en temps
		var c := e.get_node_or_null("Corps3D") as Node3D
		if c:
			c.rotation.z = 0.5 * maxf(0.0, sin(_t * 1.3 + e.get_index())) ** 4
		if j and Vector2(e.global_position.x - j.global_position.x, e.global_position.z - j.global_position.z).length() < distance_trouve:
			_trouver(e)
	_afficher(tr("Cache-cache : %d/%d   %d s") % [_trouves, _caches.size(), maxi(0, ceili(duree - temps))])
	if _trouves >= _caches.size():
		en_cours = false
		var record: bool = _partie().battre_record("cache_cache", temps)
		_partie().annoncer(tr("Bravo ! Tous trouvés en %d s%s") % [roundi(temps), tr(" : nouveau record !") if record else ""])
		_afficher("")
	elif temps >= duree:
		en_cours = false
		_partie().annoncer((tr("Temps écoulé : %d écureuils sur %d") if _trouves > 1 else tr("Temps écoulé : %d écureuil sur %d")) % [_trouves, _caches.size()])
		_afficher("")
		for e in _caches:
			if not e.get_meta("trouve", false):
				_fuir(e)


func _trouver(e: Node3D) -> void:
	e.set_meta("trouve", true)
	_trouves += 1
	if _trouves < _caches.size():
		_partie().annoncer(tr("Trouvé ! %d/%d") % [_trouves, _caches.size()])
	_fuir(e)


## Petit bond, puis il file en haut de l'arbre et disparait.
func _fuir(e: Node3D) -> void:
	var tw := e.create_tween()
	tw.tween_property(e, "position:y", e.position.y + 0.5, 0.15).set_ease(Tween.EASE_OUT)
	tw.tween_property(e, "position:y", e.position.y, 0.15).set_ease(Tween.EASE_IN)
	tw.tween_property(e, "position:y", e.position.y + 3.5, 0.9)
	tw.tween_callback(func(): e.visible = false)
