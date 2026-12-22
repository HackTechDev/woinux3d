extends Node
## Cycle du jour et de la nuit, d'apres l'heure (Partie.heure, avancee par le noeud Journee) :
## le soleil se leve a l'est et se couche a l'ouest, le ciel rougit au couchant, les etoiles et
## la lune paraissent la nuit, et les lucioles du decor s'allument.
## Les couleurs suivent les degrades ci-dessous (position 0 a 1 : minuit a minuit).

@export var soleil: NodePath = ^"../Cle"
@export var lune: NodePath = ^"../Lune"
## Lumieres d'appoint, adoucies la nuit.
@export var appoints: Array[NodePath] = [^"../Appoint", ^"../Contre"]
@export var monde: NodePath = ^"../WorldEnvironment"
## Lucioles du decor (particules) : elles ne brillent que le soir et la nuit.
@export var lucioles: NodePath = ^"../Clairiere/Lucioles"

@export_group("Soleil")
## Heures du lever et du coucher, et hauteur maximale du soleil a midi, en degres.
@export_range(0.0, 24.0) var lever := 6.0
@export_range(0.0, 24.0) var coucher := 20.5
@export var hauteur_max := 55.0
@export var energie_soleil := 1.1
@export var energie_lune := 0.22
## Couleur de la lumiere du soleil selon l'heure.
@export var couleur_soleil: Gradient
@export_group("Ciel")
@export var ciel_haut: Gradient
@export var ciel_horizon: Gradient
## Lumiere ambiante et exposition, de la nuit au plein jour.
@export var ambiance_nuit := 0.12
@export var ambiance_jour := 0.3
@export var exposition_nuit := 1.25
@export var exposition_jour := 0.9
## Nombre d'etoiles.
@export var etoiles := 900

## Noir d'une grotte (0 : rien, 1 : noir), regle par jeu/grotte.gd.
var obscurite := 0.0
var jour := 1.0  # 1 en plein jour, 0 la nuit
## Ombres du soleil permises (reglage de qualite, noeud Reglages).
var ombres := true
## Regles par le noeud Meteo : part du soleil qui passe les nuages, et ciel grise (0 a 1).
var attenuation := 1.0
var voile := 0.0


func _ready() -> void:
	var env := _env()
	if env and env.sky and env.sky.sky_material is ProceduralSkyMaterial:
		var m: ProceduralSkyMaterial = env.sky.sky_material
		m.sky_cover = _etoiles()
	appliquer(Partie.heure if Partie.heure >= 0.0 else 16.5)


func _process(_delta: float) -> void:
	if Partie.heure >= 0.0:
		appliquer(Partie.heure)


func _env() -> Environment:
	var w := get_node_or_null(monde) as WorldEnvironment
	return w.environment if w else null


## Hauteur du soleil (-1 a 1, sinus de son elevation) et son azimut, a une heure donnee.
func position_soleil(h: float) -> Vector2:
	var t := (h - lever) / (coucher - lever)
	var e := sin(PI * t) * sin(deg_to_rad(hauteur_max))
	if t < 0.0 or t > 1.0:  # sous l'horizon, jusqu'au prochain lever
		var nuit := 24.0 - (coucher - lever)
		var u := fposmod(h - coucher, 24.0) / nuit
		e = -sin(PI * u) * 0.6
		t = 1.0 + u
	return Vector2(e, lerpf(90.0, -90.0, t))


func appliquer(h: float) -> void:
	var p := position_soleil(h)
	jour = smoothstep(-0.08, 0.18, p.x)
	var f := h / 24.0
	var s := get_node_or_null(soleil) as DirectionalLight3D
	if s:
		_orienter(s, p.x, p.y)
		s.light_energy = energie_soleil * smoothstep(-0.02, 0.12, p.x) * attenuation
		s.shadow_enabled = ombres and s.light_energy > 0.05
		if couleur_soleil:
			s.light_color = couleur_soleil.sample(f)
	var l := get_node_or_null(lune) as DirectionalLight3D
	if l:  # la lune suit le chemin oppose
		_orienter(l, maxf(0.15, -p.x), p.y + 180.0)
		l.light_energy = energie_lune * (1.0 - jour)
		l.visible = l.light_energy > 0.01
	for a in appoints:
		var n := get_node_or_null(a) as Light3D
		if n:
			if not n.has_meta("energie"):
				n.set_meta("energie", n.light_energy)
			n.light_energy = n.get_meta("energie") * lerpf(0.25, 1.0, jour)
	var env := _env()
	if env:
		env.ambient_light_energy = lerpf(ambiance_nuit, ambiance_jour, jour) * (1.0 - obscurite)
		env.tonemap_exposure = lerpf(exposition_nuit, exposition_jour, jour)
		if env.sky and env.sky.sky_material is ProceduralSkyMaterial:
			var m: ProceduralSkyMaterial = env.sky.sky_material
			if ciel_haut:
				m.sky_top_color = _gris(ciel_haut.sample(f))
			if ciel_horizon:
				var hz := _gris(ciel_horizon.sample(f))
				m.sky_horizon_color = hz
				m.ground_horizon_color = hz * 1.05
				env.fog_light_color = hz * 0.85
			m.sky_cover_modulate = Color(1, 1, 1, (1.0 - jour) * 0.9)
	var luc := get_node_or_null(lucioles) as GPUParticles3D
	if luc:
		luc.amount_ratio = clampf(1.3 - jour * 1.3, 0.0, 1.0)
		luc.emitting = luc.amount_ratio > 0.01


## Couleur grisee par les nuages (voile), en gardant sa luminosite.
func _gris(c: Color) -> Color:
	var l := c.get_luminance()
	return c.lerp(Color(l, l, l * 1.03) * 0.9, voile)


func _orienter(n: Node3D, e: float, azimut: float) -> void:
	var a := deg_to_rad(azimut)
	var c := sqrt(maxf(0.0, 1.0 - e * e))
	var vers := Vector3(sin(a) * c, e, cos(a) * c)  # direction de l'astre
	if vers.cross(Vector3.UP).length() < 0.01:
		vers.x += 0.01
	n.basis = Basis.looking_at(-vers.normalized(), Vector3.UP)


## Ciel etoile, plaque sur la voute (texture equirectangulaire), visible la nuit.
func _etoiles() -> ImageTexture:
	var img := Image.create(2048, 1024, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in etoiles:
		var x := rng.randi_range(0, 2047)
		var y := int(acos(rng.randf()) / PI * 1024.0)  # reparties sur la moitie haute, plus serrees vers l'horizon
		var b := rng.randf_range(0.35, 1.0)
		img.set_pixel(x, mini(y, 1023), Color(b, b, b * 1.05, 1))
		if b > 0.9 and x < 2047:
			img.set_pixel(x + 1, mini(y, 1023), Color(b, b, b, 0.6))
	return ImageTexture.create_from_image(img)
