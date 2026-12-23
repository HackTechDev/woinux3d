extends Node3D
## Meteo : beau temps, pluie (flaques, ronds sur la mare, sol mouille), brume, neige (Woinux met
## son bonnet de Noel). L'action « meteo » (M) passe d'un temps a l'autre (beau temps, pluie,
## orage, brume, neige) ; la brume revient aussi d'elle-meme le matin. L'orage est une pluie avec
## « orage » vrai : eclairs et tonnerre (noeud Orage). Les particules Pluie et Neige suivent la camera.

enum Temps { BEAU, PLUIE, BRUME, NEIGE }
const NOMS := ["Beau temps", "Pluie", "Brume", "Neige"]
const NOM_ORAGE := "Orage"

## Temps au lancement.
@export var temps := Temps.BEAU
## Secondes pour passer d'un temps a l'autre ; pour mouiller ou enneiger le sol ; pour secher.
@export var transition := 5.0
@export var duree_mouillage := 40.0
@export var duree_sechage := 90.0
## Brume du matin, par beau temps, entre ces heures.
@export var brume_matin := true
@export var brume_debut := 5.0
@export var brume_fin := 9.5
## Densite du brouillard : beau temps, pluie, brume, neige.
@export var brouillard := PackedFloat32Array([0.003, 0.018, 0.06, 0.025])
## Soleil restant (1 : plein) et ciel grise (0 : rien) : beau temps, pluie, brume, neige.
@export var soleil_restant := PackedFloat32Array([1.0, 0.35, 0.6, 0.5])
@export var grisaille := PackedFloat32Array([0.0, 0.6, 0.45, 0.5])
## Chapeau mis quand il neige (cle de GardeRobe.chapeaux ; vide : aucun).
@export var chapeau_neige := "Bonnet de Noël"
@export var camera: NodePath = ^"../Camera3D"
@export var ciel: NodePath = ^"../Ciel"
@export var monde: NodePath = ^"../WorldEnvironment"
## Flaques, montrees quand le sol est mouille.
@export var flaques: NodePath = ^"../Flaques"

## Pluie d'orage (temps PLUIE, avec eclairs et tonnerre).
var orage := false
var humidite := 0.0
var neige := 0.0
var _brouillard := 0.003
var _soleil := 1.0
var _gris := 0.0
var _chapeau_avant := ""


func _ready() -> void:
	_changer(temps, false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("meteo") and not event.is_echo():
		if temps == Temps.PLUIE and not orage:
			orage = true
			Partie.annoncer(NOM_ORAGE)
		else:
			_changer((temps + 1) % NOMS.size(), true)
		get_viewport().set_input_as_handled()


func _changer(t: int, annoncer: bool) -> void:
	if t == Temps.NEIGE and temps != Temps.NEIGE and chapeau_neige != "":
		_chapeau_avant = Partie.chapeau
		Partie.coiffer(chapeau_neige)
	elif t != Temps.NEIGE and temps == Temps.NEIGE and annoncer:
		Partie.coiffer(_chapeau_avant)
	temps = t
	orage = false
	var p := get_node_or_null("Pluie") as GPUParticles3D
	if p:
		p.emitting = t == Temps.PLUIE
	var n := get_node_or_null("Neige") as GPUParticles3D
	if n:
		n.emitting = t == Temps.NEIGE
	if annoncer:
		Partie.annoncer(NOMS[t])


func _process(delta: float) -> void:
	var c := get_node_or_null(camera) as Node3D
	if c:
		global_position = c.global_position
	var t := temps
	if t == Temps.BEAU and brume_matin and Partie.heure >= brume_debut and Partie.heure < brume_fin:
		t = Temps.BRUME
	var k := minf(1.0, delta / maxf(transition, 0.01))
	_brouillard = lerpf(_brouillard, brouillard[t], k * 3.0)
	_soleil = lerpf(_soleil, soleil_restant[t], k * 3.0)
	_gris = lerpf(_gris, grisaille[t], k * 3.0)
	if temps == Temps.PLUIE:
		humidite = minf(1.0, humidite + delta / duree_mouillage)
	else:
		humidite = maxf(0.0, humidite - delta / duree_sechage)
	if temps == Temps.NEIGE:
		neige = minf(1.0, neige + delta / duree_mouillage)
	else:
		neige = maxf(0.0, neige - delta / duree_sechage)
	RenderingServer.global_shader_parameter_set("humidite", humidite * (1.0 - neige))
	RenderingServer.global_shader_parameter_set("neige", neige)
	RenderingServer.global_shader_parameter_set("pluie", 1.0 if temps == Temps.PLUIE else 0.0)
	var w := get_node_or_null(monde) as WorldEnvironment
	if w and w.environment:
		w.environment.fog_density = _brouillard
	var ci := get_node_or_null(ciel)
	if ci:
		ci.attenuation = _soleil
		ci.voile = _gris
	var f := get_node_or_null(flaques) as Node3D
	if f:
		var h := smoothstep(0.15, 0.8, humidite) * (1.0 - neige)
		f.visible = h > 0.01
		for q in f.get_children():
			if q is Node3D:
				q.scale = Vector3.ONE * maxf(h, 0.01)
