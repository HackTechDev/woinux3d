class_name Apprivoisable
extends Animal
## Animal sauvage qu'on apprivoise (le herisson Piquant) : il trottine pres de son repere (« maison »)
## et se roule en boule si Woinux arrive en courant. E lui offre un « cadeau » (pris dans le panier),
## une fois toutes les « intervalle » heures de jeu ; apres « cadeaux » offrandes, il suit Woinux
## partout. Apprivoise, E le fait attendre sur place ou le remet a suivre. Sa confiance est gardee
## dans Partie.animaux (nom -> cadeaux recus ; -1 : il attend sur place).

@export var nom := "Piquant"
@export_enum("gland", "chataigne", "truffe") var cadeau := "gland"
@export var cadeaux := 5
## Heures de jeu entre deux cadeaux.
@export var intervalle := 1.0
@export var maison: NodePath
## Rayon de sa promenade autour de la maison, et vitesses (promenade, pour suivre).
@export var rayon := 3.0
@export var vitesse := 0.5
@export var vitesse_suivi := 3.2
@export var distance_suivi := 1.6
## Il se met en boule si Woinux passe a moins de cette distance en allant plus vite que « allure_peur ».
@export var distance_peur := 3.5
@export var allure_peur := 2.0
@export var scene: NodePath = ^"../.."

var _but := Vector3.ZERO
var _t := 0.0
var _boule := 0.0  # 0 : deplie, 1 : en boule
var _dernier := -100.0  # heure de jeu (en heures depuis le debut) du dernier cadeau
var _attend := false


func _ready() -> void:
	super()
	_but = global_position
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): interagir())
	_attend = Partie.animaux.get(nom, 0) < 0
	_invite()


func confiance() -> int:
	return absi(Partie.animaux.get(nom, 0))


func apprivoise() -> bool:
	return confiance() >= cadeaux


func _heures() -> float:
	return maxi(Partie.jour, 0) * 24.0 + Partie.heure


func _invite() -> void:
	var i := get_node_or_null("Interaction")
	if not i:
		return
	if not apprivoise():
		i.invite = tr("offrir %d %s à %s") % [1, Partie.nom(cadeau, 1), nom]
	else:
		i.invite = tr("dire à %s de suivre") % nom if _attend else tr("dire à %s d'attendre ici") % nom


func interagir() -> void:
	if apprivoise():
		_attend = not _attend
		Partie.animaux[nom] = -confiance() if _attend else confiance()
		Partie.annoncer(tr("%s attend ici.") % nom if _attend else tr("%s suit Woinux.") % nom)
		_invite()
		return
	if _heures() - _dernier < intervalle:
		Partie.annoncer(tr("%s n'a plus faim pour l'instant.") % nom)
		return
	if not Partie.payer({cadeau: 1}):
		Partie.annoncer(tr("Woinux n'a pas de %s à offrir.") % Partie.nom(cadeau, 1))
		return
	_dernier = _heures()
	_boule = 0.0
	var c := confiance() + 1
	Partie.animaux[nom] = c
	if c >= cadeaux:
		Partie.annoncer(tr("%s fait confiance à Woinux : il le suit maintenant !") % nom)
	else:
		Partie.annoncer(tr("%s croque le cadeau (%d/%d).") % [nom, c, cadeaux])
	_coeur()
	_invite()


func _coeur() -> void:
	var c := get_node_or_null("Coeur") as Node3D
	if not c:
		return
	c.visible = true
	c.position.y = 0.5
	var t := create_tween()
	t.tween_property(c, "position:y", 1.1, 1.0)
	t.tween_callback(func(): c.visible = false)


func _physics_process(delta: float) -> void:
	_t += delta
	var j := _joueur as CharacterBody3D
	var pres := distance_joueur()
	var suit := apprivoise() and not _attend
	# peur : Woinux arrive en courant (pas une fois apprivoise)
	if not apprivoise() and j and pres < distance_peur and Vector2(j.velocity.x, j.velocity.z).length() > allure_peur:
		_boule = 1.0
		_t = 0.0
	elif _boule > 0.0 and _t > 3.0:
		_boule = move_toward(_boule, 0.0, delta * 2.0)
	var v := 0.0
	if _boule < 0.5:
		var but := _but
		if suit and j:
			if pres > 30.0:  # Woinux est loin (sommeil, voyage) : il le rejoint
				global_position = j.global_position - j.global_basis.z * 1.5
			but = j.global_position
			if pres < distance_suivi:
				but = global_position
		elif _t > 4.0 or Vector2(_but.x - global_position.x, _but.z - global_position.z).length() < 0.15:
			_t = 0.0  # nouvelle petite promenade autour de la maison
			var m := get_node_or_null(maison) as Node3D
			var o := m.global_position if m else global_position
			var a := randf() * TAU
			_but = o + Vector3(cos(a), 0, sin(a)) * randf() * rayon
		var d := but - global_position
		d.y = 0.0
		if d.length() > 0.1:
			var vmax := vitesse
			if suit:
				vmax = clampf((pres - distance_suivi) * 1.5, 0.0, vitesse_suivi)
			v = minf(vmax, d.length() / maxf(delta, 0.001))
			global_position += d.normalized() * v * delta
			tourner_vers(d, 8.0 * delta)
		global_position.y = sol(global_position.x, global_position.z, global_position.y)
	var corps := get_node_or_null("Corps") as Node3D
	if corps:  # en boule : il se tasse ; en marchant, il trottine
		corps.scale = Vector3.ONE.lerp(Vector3(0.85, 0.75, 0.7), _boule)
		corps.position.y = absf(sin(_t * 14.0)) * 0.02 if v > 0.05 else 0.0
	var tete := get_node_or_null("Corps/Tete") as Node3D
	if tete:
		tete.visible = _boule < 0.5
