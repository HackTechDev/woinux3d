extends Control
## Petit Spectacle interactif (action « danser », R) : Woinux danse le Spectacle et des notes
## descendent vers une ligne ; appuyer sur la fleche indiquee au moment ou la note la touche.
## Les notes suivent les pas, les sauts et les gestes de la choregraphie (temps et touches ci-dessous).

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

var actif := false
var t := 0.0
var score := 0
var reussies := 0
var serie := 0
var jugees: Array[int] = []  # 0 : a venir, 1 : parfait, 2 : bien, 3 : ratee
var verdict := ""
var _verdict_t := 0.0
var _musique := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	var s: Node = get_node(scene)
	if not actif:
		if event.is_action_pressed("danser") and s.disponible():
			commencer()
			get_viewport().set_input_as_handled()
		return
	for c in couloirs.size():
		if event.is_action_pressed(couloirs[c][0]):
			_frapper(couloirs[c][0])
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("danser"):  # R pendant la danse : on arrete
		finir()
		get_viewport().set_input_as_handled()


func commencer() -> void:
	var s: Node = get_node(scene)
	actif = true
	visible = true
	s.commandes_bloquees = true
	t = -preparation
	score = 0
	reussies = 0
	serie = 0
	_musique = false
	jugees.resize(temps.size())
	jugees.fill(0)
	verdict = "Prêt ?"
	_verdict_t = preparation
	s.titre.text = "Spectacle en rythme"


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
			s.titre.text = "Spectacle en rythme"
	else:  # l'horloge suit la musique quand elle joue, pour que les notes tombent juste
		t += delta
		if s.son.playing:
			var p: float = s.son.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
			if p > 0.05 and absf(p - t) < 0.25:  # petit ecart : on se recale doucement
				t = lerpf(t, p, 0.2)
	for i in temps.size():  # notes passees sans frappe
		if jugees[i] == 0 and t - temps[i] > fenetre_bien:
			jugees[i] = 3
			serie = 0
	_verdict_t -= delta
	if t > temps[-1] + 1.5:
		finir()
	queue_redraw()


func _frapper(action: String) -> void:
	var meilleur := -1
	for i in temps.size():
		if jugees[i] == 0 and touches[i] == action and absf(temps[i] - t) <= fenetre_bien:
			if meilleur < 0 or absf(temps[i] - t) < absf(temps[meilleur] - t):
				meilleur = i
	if meilleur < 0:
		serie = 0
		_dire("Raté")
		return
	var e := absf(temps[meilleur] - t)
	jugees[meilleur] = 1 if e <= fenetre_parfait else 2
	serie += 1
	reussies += 1
	score += (points_parfait if e <= fenetre_parfait else points_bien) * (1 + serie / 10)
	_dire("Parfait !" if e <= fenetre_parfait else "Bien")


func _dire(v: String) -> void:
	verdict = v
	_verdict_t = 0.6


func finir() -> void:
	var s: Node = get_node(scene)
	actif = false
	visible = false
	s.commandes_bloquees = false
	s.arreter_spectacle()
	var r: float = Partie.records["rythme"]
	if Partie.battre_record("rythme", score, false):
		Partie.annoncer(tr("Spectacle : %d points (%d/%d notes), nouveau record !") % [score, reussies, temps.size()])
	else:
		Partie.annoncer(tr("Spectacle : %d points (%d/%d notes), record %d") % [score, reussies, temps.size(), int(r)])


func _draw() -> void:
	var police := ThemeDB.fallback_font
	var esp := 70.0
	var x0 := size.x * position_couloirs - esp * (couloirs.size() - 1) / 2.0
	var ligne := size.y - 170.0
	var haut := 200.0
	draw_line(Vector2(x0 - esp / 2, ligne), Vector2(x0 + esp * (couloirs.size() - 0.5), ligne), couleur_ligne, 3.0)
	for c in couloirs.size():
		var x := x0 + c * esp
		draw_circle(Vector2(x, ligne), 30.0, Color(1, 1, 1, 0.12))
		_symbole(police, Vector2(x, ligne), couloirs[c][1], Color(1, 1, 1, 0.6))
	for i in temps.size():
		var d := temps[i] - t
		if jugees[i] != 0 or d > avance or d < -fenetre_bien:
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
		_symbole(police, p, couloirs[c][1], Color(0.2, 0.1, 0.0))
	var xc := size.x * position_couloirs
	draw_string_outline(police, Vector2(xc - 150, haut - 40), tr("%d points   série %d") % [score, serie], HORIZONTAL_ALIGNMENT_CENTER, 300, 24, 6, Color(0, 0, 0, 0.6))
	draw_string(police, Vector2(xc - 150, haut - 40), tr("%d points   série %d") % [score, serie], HORIZONTAL_ALIGNMENT_CENTER, 300, 24)
	if _verdict_t > 0.0:
		draw_string_outline(police, Vector2(xc - 150, ligne + 60), verdict, HORIZONTAL_ALIGNMENT_CENTER, 300, 32, 6, Color(0, 0, 0, 0.6))
		draw_string(police, Vector2(xc - 150, ligne + 60), verdict, HORIZONTAL_ALIGNMENT_CENTER, 300, 32)


func _symbole(police: Font, centre: Vector2, texte: String, couleur: Color) -> void:
	var taille := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
	draw_string(police, centre + Vector2(-taille.x / 2.0, police.get_ascent(30) / 2.0 - 3.0), texte, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, couleur)
