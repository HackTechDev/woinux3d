@tool
class_name CarteVue
extends Control
## Dessine une carte a collectionner : cadre, bandeau de la serie, illustration (couleur et symbole
## de la carte), titre, annee et etoiles. Une carte pas encore trouvee est une silhouette grise.

@export var carte: CarteInfo:
	set(c):
		carte = c
		queue_redraw()
@export var connue := true:
	set(v):
		connue = v
		queue_redraw()
## Couleur du bandeau de chaque serie, et son nom.
@export var couleurs_series: Dictionary[String, Color] = {
	"logiciels": Color(0.2, 0.55, 0.3), "distributions": Color(0.25, 0.4, 0.7),
	"histoire": Color(0.6, 0.4, 0.2), "commandes": Color(0.15, 0.15, 0.18),
}
@export var noms_series: Dictionary[String, String] = {
	"logiciels": "Logiciel libre", "distributions": "Distribution", "histoire": "Histoire", "commandes": "Commande",
}
@export var papier := Color(0.97, 0.94, 0.86)
@export var encre := Color(0.15, 0.1, 0.06)
## Series dessinees comme un terminal (fond sombre, invite « $ » et texte vert), et leur police.
@export var series_terminal: PackedStringArray = ["commandes"]
@export var vert_terminal := Color(0.4, 1.0, 0.5)
@export var police_terminal: Font


func _init() -> void:
	custom_minimum_size = Vector2(150, 210)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var f := get_theme_default_font()
	var cadre := StyleBoxFlat.new()
	cadre.set_corner_radius_all(10)
	cadre.set_border_width_all(3)
	cadre.shadow_color = Color(0, 0, 0, 0.3)
	cadre.shadow_size = 3
	if carte == null or not connue:
		cadre.bg_color = Color(0.55, 0.55, 0.55)
		cadre.border_color = Color(0.4, 0.4, 0.4)
		draw_style_box(cadre, r)
		_texte(f, "?", Rect2(0, 0, size.x, size.y), 64, Color(0.75, 0.75, 0.75))
		return
	var bande: Color = couleurs_series.get(carte.serie, Color.GRAY)
	cadre.bg_color = papier
	cadre.border_color = bande
	draw_style_box(cadre, r)
	var h := size.y
	# bandeau de la serie
	draw_rect(Rect2(6, 6, size.x - 12, h * 0.1), bande)
	_texte(f, tr(noms_series.get(carte.serie, "")), Rect2(6, 6, size.x - 12, h * 0.1), int(h * 0.055), Color.WHITE)
	# illustration
	var ill := Rect2(12, h * 0.15, size.x - 24, h * 0.45)
	draw_rect(ill, carte.couleur)
	for i in (0 if carte.serie in series_terminal else 6):  # motif : quelques cercles clairs, toujours a la meme place pour une carte donnee
		var graine := hash(carte.titre) + i * 7919
		var p := ill.position + ill.size * Vector2(0.1 + 0.8 * _hasard(graine), 0.1 + 0.8 * _hasard(graine + 1))
		draw_circle(p, ill.size.y * (0.08 + 0.12 * _hasard(graine + 2)), Color(1, 1, 1, 0.12))
	if carte.serie in series_terminal:
		_texte(_police_terminal(f), "$ " + carte.symbole + "_", ill, int(h * 0.12), vert_terminal)
	else:
		_texte(f, carte.symbole, ill, int(h * 0.15), Color.WHITE)
	# titre, annee, etoiles
	_texte(f, carte.titre, Rect2(6, h * 0.62, size.x - 12, h * 0.12), int(h * 0.08), encre)
	if carte.annee > 0:
		_texte(f, str(carte.annee), Rect2(6, h * 0.74, size.x - 12, h * 0.08), int(h * 0.06), encre.lerp(papier, 0.35))
	_texte(f, "★".repeat(carte.etoiles) + "☆".repeat(5 - carte.etoiles), Rect2(6, h * 0.84, size.x - 12, h * 0.1), int(h * 0.065), bande)


## Nombre entre 0 et 1, toujours le meme pour une graine donnee.
func _hasard(graine: int) -> float:
	return float(rand_from_seed(graine)[0] % 10000) / 10000.0


func _police_terminal(defaut: Font) -> Font:
	if police_terminal == null:
		var p := SystemFont.new()
		p.font_names = PackedStringArray([&"DejaVu Sans Mono", &"Liberation Mono", &"monospace"])
		p.fallbacks = [defaut]
		police_terminal = p
	return police_terminal


## Ecrit un texte centre dans un rectangle, reduit s'il deborde.
func _texte(f: Font, t: String, zone: Rect2, taille: int, c: Color) -> void:
	var l := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x
	if l > zone.size.x * 0.92:
		taille = int(taille * zone.size.x * 0.92 / l)
	var hauteur := f.get_ascent(taille) - f.get_descent(taille)
	var y := zone.position.y + (zone.size.y + hauteur) / 2.0
	draw_string(f, Vector2(zone.position.x, y), t, HORIZONTAL_ALIGNMENT_CENTER, zone.size.x, taille, c)
