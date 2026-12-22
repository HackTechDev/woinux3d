extends Control
## Petit Spectacle interactif (action « danser », R) : Woinux danse le Spectacle et des notes
## descendent vers une ligne ; appuyer sur la fleche indiquee au moment ou la note la touche.
## Les notes suivent les pas, les sauts et les gestes de la choregraphie (temps et touches ci-dessous).
## En mode deux joueurs (noeud DeuxJoueurs), c'est un concours de danse : Tux a ses couloirs dans
## sa moitie d'ecran (« couloirs_j2 », I J K L ou la manette), et le meilleur score gagne.

## Instants des notes, en secondes depuis le debut de la musique, et action a presser pour chacune.
@export var temps: PackedFloat32Array = [0.0, 0.75, 1.5, 2.25, 3.0, 3.75, 3.917, 4.083, 4.25, 4.583, 4.833, 5.042, 5.333, 5.625, 6.375, 7.542, 10.375, 10.875, 11.375, 11.875, 12.375, 12.875, 13.375, 13.875, 14.375, 14.875, 15.375, 15.875, 16.475, 16.975, 17.475, 17.975, 18.708, 19.5]
@export var touches: PackedStringArray = ["rythme_gauche", "rythme_droite", "rythme_gauche", "rythme_droite", "rythme_gauche", "rythme_droite", "rythme_gauche", "rythme_droite", "rythme_gauche", "rythme_bas", "rythme_bas", "rythme_bas", "rythme_bas", "rythme_bas", "rythme_haut", "rythme_haut", "rythme_droite", "rythme_gauche", "rythme_droite", "rythme_gauche", "rythme_droite", "rythme_gauche", "rythme_droite", "rythme_gauche", "rythme_bas", "rythme_bas", "rythme_bas", "rythme_bas", "rythme_haut", "rythme_haut", "rythme_haut", "rythme_haut", "rythme_haut", "rythme_bas"]
## Couloirs, de gauche a droite : action et symbole affiche.
@export var couloirs := [["rythme_gauche", "←"], ["rythme_bas", "↓"], ["rythme_haut", "↑"], ["rythme_droite", "→"]]
## Secondes pendant lesquelles une note descend, et attente avant la musique.
@export var avance := 1.6
@export var preparation := 2.0
## Ecart toleré : parfait, bien (en secondes) ; points de chacun.
@export var fenetre_parfait := 0.09
@export var fenetre_bien := 0.18
@export var points_parfait := 100
@export var points_bien := 50
@export var couleur_note := Color(1.0, 0.8, 0.3)
## Couleur de chaque couloir (dans l'ordre de « couloirs ») ; et celles pour les daltoniens
## (palette d'Okabe et Ito : orange, bleu ciel, vert bleute, jaune), choisies par le reglage.
@export var couleurs_couloirs: Array[Color] = [Color(0.95, 0.35, 0.3), Color(0.4, 0.8, 0.35), Color(0.35, 0.6, 1.0), Color(1.0, 0.8, 0.3)]
@export var couleurs_daltoniens: Array[Color] = [Color(0.9, 0.62, 0.0), Color(0.34, 0.71, 0.91), Color(0.0, 0.62, 0.45), Color(0.94, 0.89, 0.26)]
## Couleurs pour les daltoniens (regle par le noeud Reglages).
@export var daltoniens := false
@export var couleur_ligne := Color(1, 1, 1, 0.5)
## Place des couloirs, en fraction de la largeur de l'ecran : a droite, pour laisser voir Woinux.
@export_range(0.0, 1.0) var position_couloirs := 0.8
@export var scene: NodePath = ^"../.."
@export_group("Concours a deux")
@export var deux_joueurs: NodePath = ^"../../DeuxJoueurs"
## Couloirs de Tux, dans l'ordre de « couloirs » (memes notes).
@export var couloirs_j2 := [["j2_gauche", "←"], ["j2_reculer", "↓"], ["j2_avancer", "↑"], ["j2_droite", "→"]]
## Place de Tux pendant le concours, a cote de Woinux (dans le repere de Woinux).
@export var place_tux := Vector3(-1.8, 0, 0)

var actif := false
## Concours a deux en cours.
var duel := false
var t := 0.0
## Par joueur (0 : Woinux, 1 : Tux).
var scores := [0, 0]
var reussies_j := [0, 0]
var series := [0, 0]
var jugees_j: Array = [[], []]  # 0 : a venir, 1 : parfait, 2 : bien, 3 : ratee
var verdicts := ["", ""]
var _verdict_t := [0.0, 0.0]
var _musique := false

## Raccourcis du joueur 1 (Woinux), pour les autres noeuds et les tests.
var score: int:
	get: return scores[0]
var reussies: int:
	get: return reussies_j[0]
var serie: int:
	get: return series[0]
var jugees: Array:
	get: return jugees_j[0]


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _dj() -> Node:
	return get_node_or_null(deux_joueurs)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	var s: Node = get_node(scene)
	if not actif:
		if event.is_action_pressed("danser") and s.disponible():
			commencer()
			get_viewport().set_input_as_handled()
		return
	for j in (2 if duel else 1):
		var c_list: Array = couloirs if j == 0 else couloirs_j2
		for c in c_list.size():
			if event.is_action_pressed(c_list[c][0]):
				_frapper(couloirs[c][0], j)
				get_viewport().set_input_as_handled()
				return
	if event.is_action_pressed("danser"):  # R pendant la danse : on arrete
		finir()
		get_viewport().set_input_as_handled()


func commencer() -> void:
	var s: Node = get_node(scene)
	var dj := _dj()
	duel = dj != null and dj.actif and dj.tux != null
	actif = true
	visible = true
	s.commandes_bloquees = true
	t = -preparation
	scores = [0, 0]
	reussies_j = [0, 0]
	series = [0, 0]
	for j in 2:
		var a: Array[int] = []
		a.resize(temps.size())
		a.fill(0)
		jugees_j[j] = a
	_musique = false
	verdicts = ["Prêt ?", "Prêt ?" if duel else ""]
	_verdict_t = [preparation, preparation]
	s.titre.text = "Concours de danse" if duel else "Spectacle en rythme"
	s.aide.visible = false  # les verdicts s'affichent en bas
	if duel:
		dj.tux.bloque = true
		dj.de_face = true


func _process(delta: float) -> void:
	if not actif:
		return
	var s: Node = get_node(scene)
	if get_tree().paused or s.en_pause:
		return
	if not _musique:
		t += delta
		if t >= 0.0:
			_musique = true
			s.jouer_spectacle()
			s.titre.text = "Concours de danse" if duel else "Spectacle en rythme"
			if duel:  # Tux face a la camera, a cote de Woinux
				var dj := _dj()
				dj.tux.global_position = s.joueur.global_transform * place_tux + Vector3.UP * 0.3
				dj.tux.rotation.y = s.joueur.rotation.y
	else:  # l'horloge suit la musique quand elle joue, pour que les notes tombent juste
		t += delta
		if s.son.playing:
			var p: float = s.son.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
			if p > 0.05 and absf(p - t) < 0.25:  # petit ecart : on se recale doucement
				t = lerpf(t, p, 0.2)
	for j in (2 if duel else 1):
		for i in temps.size():  # notes passees sans frappe
			if jugees_j[j][i] == 0 and t - temps[i] > fenetre_bien:
				jugees_j[j][i] = 3
				series[j] = 0
		_verdict_t[j] -= delta
	if t > temps[-1] + 1.5:
		finir()
	queue_redraw()


func _frapper(action: String, j := 0) -> void:
	var meilleur := -1
	for i in temps.size():
		if jugees_j[j][i] == 0 and touches[i] == action and absf(temps[i] - t) <= fenetre_bien:
			if meilleur < 0 or absf(temps[i] - t) < absf(temps[meilleur] - t):
				meilleur = i
	if meilleur < 0:
		series[j] = 0
		_dire("Raté", j)
		return
	var e := absf(temps[meilleur] - t)
	jugees_j[j][meilleur] = 1 if e <= fenetre_parfait else 2
	series[j] += 1
	reussies_j[j] += 1
	scores[j] += (points_parfait if e <= fenetre_parfait else points_bien) * (1 + series[j] / 10)
	_dire("Parfait !" if e <= fenetre_parfait else "Bien", j)
	if j == 1 and _dj() and _dj().tux:
		_dj().tux.danser(1.0 if e <= fenetre_parfait else 0.6)


func _dire(v: String, j := 0) -> void:
	verdicts[j] = v
	_verdict_t[j] = 0.6


func finir() -> void:
	var s: Node = get_node(scene)
	actif = false
	visible = false
	s.commandes_bloquees = false
	s.aide.visible = true
	s.arreter_spectacle()
	if duel:
		var dj := _dj()
		if dj:
			dj.de_face = false
			if dj.tux:
				dj.tux.bloque = false
		var a: int = scores[0]
		var b: int = scores[1]
		if a > b:
			Partie.annoncer(tr("Concours de danse : Woinux gagne, %d points contre %d !") % [a, b])
		elif b > a:
			Partie.annoncer(tr("Concours de danse : Tux gagne, %d points contre %d !") % [b, a])
		else:
			Partie.annoncer(tr("Concours de danse : égalité, %d points chacun !") % a)
		duel = false
		return
	var r: float = Partie.records["rythme"]
	if Partie.battre_record("rythme", score, false):
		Partie.annoncer(tr("Spectacle : %d points (%d/%d notes), nouveau record !") % [score, reussies, temps.size()])
	else:
		Partie.annoncer(tr("Spectacle : %d points (%d/%d notes), record %d") % [score, reussies, temps.size(), int(r)])


func _draw() -> void:
	if duel:
		_dessiner_joueur(0, 0.25, "Woinux")
		_dessiner_joueur(1, 0.75, "Tux")
	else:
		_dessiner_joueur(0, position_couloirs, "")


func _dessiner_joueur(j: int, place: float, nom: String) -> void:
	var police := ThemeDB.fallback_font
	var esp := 70.0 if not duel else 56.0
	var c_list: Array = couloirs if j == 0 else couloirs_j2
	var x0 := size.x * place - esp * (c_list.size() - 1) / 2.0
	var ligne := size.y - 170.0
	var haut := 200.0
	draw_line(Vector2(x0 - esp / 2, ligne), Vector2(x0 + esp * (c_list.size() - 0.5), ligne), couleur_ligne, 3.0)
	for c in c_list.size():
		var x := x0 + c * esp
		draw_circle(Vector2(x, ligne), 30.0, Color(1, 1, 1, 0.12))
		_symbole(police, Vector2(x, ligne), c_list[c][1], Color(1, 1, 1, 0.6))
	for i in temps.size():
		var d := temps[i] - t
		if jugees_j[j][i] != 0 or d > avance or d < -fenetre_bien:
			continue
		var c := -1
		for k in couloirs.size():
			if couloirs[k][0] == touches[i]:
				c = k
		if c < 0:
			continue
		var p := Vector2(x0 + c * esp, ligne - (ligne - haut) * d / avance)
		var pal := couleurs_daltoniens if daltoniens else couleurs_couloirs
		draw_circle(p, 26.0, pal[c % pal.size()] if pal.size() else couleur_note)
		_symbole(police, p, c_list[c][1], Color(0.2, 0.1, 0.0))
	var xc := size.x * place
	var texte := tr("%d points   série %d") % [scores[j], series[j]]
	if nom != "":
		texte = nom + " : " + texte
	var taille := 20 if duel else 24
	draw_string_outline(police, Vector2(xc - 220, haut - 40), texte, HORIZONTAL_ALIGNMENT_CENTER, 440, taille, 6, Color(0, 0, 0, 0.6))
	draw_string(police, Vector2(xc - 220, haut - 40), texte, HORIZONTAL_ALIGNMENT_CENTER, 440, taille)
	if _verdict_t[j] > 0.0:
		draw_string_outline(police, Vector2(xc - 150, ligne + 60), tr(verdicts[j]), HORIZONTAL_ALIGNMENT_CENTER, 300, 32, 6, Color(0, 0, 0, 0.6))
		draw_string(police, Vector2(xc - 150, ligne + 60), tr(verdicts[j]), HORIZONTAL_ALIGNMENT_CENTER, 300, 32)


func _symbole(police: Font, centre: Vector2, texte: String, couleur: Color) -> void:
	var taille := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
	draw_string(police, centre + Vector2(-taille.x / 2.0, police.get_ascent(30) / 2.0 - 3.0), texte, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, couleur)
