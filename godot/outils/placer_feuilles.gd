extends SceneTree
## Feuilles qui tombent des feuillus :
##   jeu/objets/feuilles.tscn  le modele, des particules (nombre, chute, couleurs) a regler dans l'editeur ;
##   jeu/feuilles.tscn         une copie de ce modele sous la couronne de chaque feuillu de la clairiere.
##
##   godot --headless --path godot -s outils/placer_feuilles.gd
##
## Attention : le relancer ecrase ces deux scenes et donc les retouches faites dans l'editeur.

const MODELE := "res://jeu/objets/feuilles.tscn"


func _initialize() -> void:
	_modele()
	var clairiere: Node3D = load("res://decor/clairiere.tscn").instantiate()
	var racine := Node3D.new()
	racine.name = "Feuilles"
	var modele: PackedScene = load(MODELE)
	for arbre in clairiere.get_node("Arbres").get_children():
		if not String(arbre.name).begins_with("Feuillu"):
			continue
		var boite := _boite(arbre)
		var f: GPUParticles3D = modele.instantiate()
		f.name = arbre.name
		# sous le feuillage : a mi-hauteur de l'arbre, sur la largeur de la couronne
		f.position = Vector3(boite.get_center().x, boite.position.y + boite.size.y * 0.5, boite.get_center().z)
		f.scale = Vector3.ONE * clampf(maxf(boite.size.x, boite.size.z) / 3.0, 0.6, 1.6)
		racine.add_child(f)
		f.owner = racine
	var ps := PackedScene.new()
	ps.pack(racine)
	print("feuilles -> ", ResourceSaver.save(ps, "res://jeu/feuilles.tscn"), " : ", racine.get_child_count(), " feuillus")
	racine.free()
	clairiere.free()
	quit()


func _boite(n: Node) -> AABB:
	var b := AABB()
	var premier := true
	for c in [n] + n.find_children("*", "MeshInstance3D", true, false):
		if not c is MeshInstance3D:
			continue
		var mi := c as MeshInstance3D
		var xf := (n as Node3D).transform  # Arbres et la clairiere sont a l'origine
		if mi != n:
			xf = xf * _relatif(mi, n)
		var a := xf * mi.get_aabb()
		b = a if premier else b.merge(a)
		premier = false
	return b


func _modele() -> void:
	var p := GPUParticles3D.new()
	p.name = "Feuilles"
	p.amount = 8
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.randomness = 0.5
	p.visibility_aabb = AABB(Vector3(-3, -5, -3), Vector3(6, 6, 6))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(1.3, 0.15, 1.3)
	pm.gravity = Vector3(0, -0.6, 0)
	pm.direction = Vector3(1, 0, 0)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.25
	pm.damping_min = 0.05
	pm.damping_max = 0.15
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -120.0
	pm.angular_velocity_max = 120.0
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.6
	pm.turbulence_noise_scale = 2.0
	var teintes := Gradient.new()  # couleur tiree au hasard pour chaque feuille
	teintes.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	teintes.colors = PackedColorArray([Color(0.45, 0.6, 0.18), Color(0.85, 0.7, 0.2), Color(0.85, 0.45, 0.15), Color(0.6, 0.3, 0.12)])
	var gt := GradientTexture1D.new()
	gt.gradient = teintes
	pm.color_initial_ramp = gt
	var fondu := Gradient.new()  # apparait, puis s'efface en touchant le sol
	fondu.offsets = PackedFloat32Array([0.0, 0.08, 0.85, 1.0])
	fondu.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	var ft := GradientTexture1D.new()
	ft.gradient = fondu
	pm.color_ramp = ft
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.16, 0.12)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.8
	q.material = m
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ps := PackedScene.new()
	ps.pack(p)
	print("modele -> ", ResourceSaver.save(ps, MODELE))
	p.free()


func _relatif(c: Node3D, haut: Node) -> Transform3D:
	var t := Transform3D()
	var n: Node = c
	while n != haut:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t
