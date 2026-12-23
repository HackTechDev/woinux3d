class_name Frise
extends Control
## Frise chronologique du journal : les cartes d'une serie (l'histoire, par defaut) placees selon
## leur annee ; celles qui ne sont pas encore trouvees sont des « ? » gris.

@export var serie := "histoire"
@export var collection: NodePath
@export var encre := Color(0.25, 0.17, 0.1)
@export var inconnue := Color(0.55, 0.5, 0.45)
## Ecart vertical entre les etiquettes, qui alternent au-dessus et au-dessous de la ligne.
@export var ecart := 34.0
@export var marge := 60.0


func _collection() -> Collection:
	var c := get_node_or_null(collection) as Collection
	return c if c else get_tree().get_first_node_in_group("cartes") as Collection


func _cartes() -> Array[CarteInfo]:
	var c := _collection()
	var l: Array[CarteInfo] = c.de_serie(serie) if c else ([] as Array[CarteInfo])
	l.sort_custom(func(a, b): return a.annee < b.annee)
	return l


func _draw() -> void:
	var l := _cartes()
	if l.is_empty():
		return
	var f := get_theme_default_font()
	var y := size.y / 2.0
	var a0 := l[0].annee
	var a1 := maxi(l[-1].annee, a0 + 1)
	draw_line(Vector2(marge * 0.5, y), Vector2(size.x - marge * 0.5, y), encre, 3.0)
	var c := _collection()
	var niveaux := [-1.0, 1.0, -2.0, 2.0]
	for i in l.size():
		var carte := l[i]
		var x: float = lerp(marge, size.x - marge, float(carte.annee - a0) / float(a1 - a0))
		var connue := c.possede(carte)
		var col := carte.couleur if connue else inconnue
		var dy: float = niveaux[i % 4] * ecart
		draw_line(Vector2(x, y), Vector2(x, y + dy), col.darkened(0.2), 1.5)
		draw_circle(Vector2(x, y), 7.0, col)
		draw_arc(Vector2(x, y), 7.0, 0, TAU, 16, encre, 1.5)
		var t := tr(carte.titre) if connue else "?"
		var lignes := PackedStringArray([str(carte.annee), t]) if dy < 0 else PackedStringArray([t, str(carte.annee)])
		var base := y + dy + (-24.0 if dy < 0 else 16.0)
		for k in 2:
			var taille := 15 if lignes[k] == t else 13
			var w := f.get_string_size(lignes[k], HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x
			var px := clampf(x - w / 2.0, 4.0, size.x - w - 4.0)
			draw_string(f, Vector2(px, base + k * 17.0), lignes[k], HORIZONTAL_ALIGNMENT_LEFT, -1, taille, encre if connue else inconnue)
