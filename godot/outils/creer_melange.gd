extends SceneTree
## Cree jeu/melange.tres, l'arbre d'animation de Woinux (noeud Melange de la scene principale) :
##
##   repos ─────────────────────┐
##   marche ── cadence ─────── allure ── salut ──┐           (repos <-> marche selon la vitesse ;
##                       saluer (aileron gauche) ┘  libre ── output   salut : saluer en marchant)
##   a ── seek_a ── vitesse_a ──┐                   │
##   b ── seek_b ── vitesse_b ── ab ────────────────┘        (les autres animations, en fondu de a a b)
##
##   godot --headless --path godot -s outils/creer_melange.gd
##
## Attention : le relancer ecrase jeu/melange.tres et donc les retouches faites dans l'editeur.

const BIB := "res://personnage/animations/bibliotheque.tres"
## Os animes par le salut en marchant (l'aileron qui salue dans l'animation Saluer).
const OS_SALUT := ["aileron_G", "main_G"]


func _initialize() -> void:
	var bib: AnimationLibrary = load(BIB)
	var t := AnimationNodeBlendTree.new()
	var boucle := func(nom: String) -> AnimationNodeAnimation:
		var a := AnimationNodeAnimation.new()
		a.animation = nom
		a.use_custom_timeline = true  # en boucle ici, sans changer l'animation elle-meme
		a.timeline_length = bib.get_animation(nom).length
		a.stretch_time_scale = false
		a.loop_mode = Animation.LOOP_LINEAR
		return a
	t.add_node("repos", boucle.call("Repos"), Vector2(0, 0))
	t.add_node("marche", boucle.call("Marcher"), Vector2(0, 160))
	t.add_node("cadence", AnimationNodeTimeScale.new(), Vector2(220, 160))
	t.add_node("allure", AnimationNodeBlend2.new(), Vector2(440, 60))
	var s := AnimationNodeAnimation.new()
	s.animation = "Saluer"
	t.add_node("saluer", s, Vector2(440, 260))
	var salut := AnimationNodeOneShot.new()
	salut.fadein_time = 0.25
	salut.fadeout_time = 0.35
	salut.filter_enabled = true
	for o in OS_SALUT:
		salut.set_filter_path(NodePath("Squelette/Skeleton3D:" + o), true)
	t.add_node("salut", salut, Vector2(660, 80))
	for c in ["a", "b"]:
		var y := 420.0 if c == "a" else 580.0
		var a := AnimationNodeAnimation.new()
		a.animation = "Repos"
		t.add_node(c, a, Vector2(0, y))
		t.add_node("seek_" + c, AnimationNodeTimeSeek.new(), Vector2(220, y))
		t.add_node("vitesse_" + c, AnimationNodeTimeScale.new(), Vector2(440, y))
		t.connect_node("seek_" + c, 0, c)
		t.connect_node("vitesse_" + c, 0, "seek_" + c)
	t.add_node("ab", AnimationNodeBlend2.new(), Vector2(660, 500))
	var libre := AnimationNodeBlend2.new()
	libre.sync = true  # la marche et le salut continuent sous les autres animations, sans se figer
	t.add_node("libre", libre, Vector2(880, 240))
	t.connect_node("cadence", 0, "marche")
	t.connect_node("allure", 0, "repos")
	t.connect_node("allure", 1, "cadence")
	t.connect_node("salut", 0, "allure")
	t.connect_node("salut", 1, "saluer")
	t.connect_node("ab", 0, "vitesse_a")
	t.connect_node("ab", 1, "vitesse_b")
	t.connect_node("libre", 0, "salut")
	t.connect_node("libre", 1, "ab")
	t.connect_node("output", 0, "libre")
	t.set_node_position("output", Vector2(1100, 240))
	print("melange -> ", ResourceSaver.save(t, "res://jeu/melange.tres"))
	quit()
