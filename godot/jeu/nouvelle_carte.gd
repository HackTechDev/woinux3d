extends Control
## Montre quelques secondes la carte qui vient d'etre gagnee, sans arreter le jeu.

@export var duree := 5.0
@export var texte_famille := "Dérive de : %s"
@export var texte_public := "Pour : %s"

var _reste := 0.0


func _ready() -> void:
	visible = false


func montrer(c: CarteInfo) -> void:
	var v := find_child("Carte") as CarteVue
	if v:
		v.carte = c
		v.connue = true
	var t := find_child("Texte") as Label
	if t:
		t.text = tr(c.texte)
	var d := find_child("Detail") as Label
	if d:
		var lignes := PackedStringArray()
		if c.detail != "":
			lignes.append(tr(c.detail))
		if c.famille:
			lignes.append(tr(texte_famille) % tr(c.famille.titre))
		if c.public != "":
			lignes.append(tr(texte_public) % tr(c.public))
		d.text = "\n".join(lignes)
		d.visible = not lignes.is_empty()
	visible = true
	_reste = duree


func _process(delta: float) -> void:
	if visible:
		_reste -= delta
		if _reste <= 0.0:
			visible = false
