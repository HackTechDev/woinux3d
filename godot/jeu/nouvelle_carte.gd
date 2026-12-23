extends Control
## Montre quelques secondes la carte qui vient d'etre gagnee, sans arreter le jeu.

@export var duree := 5.0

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
		d.text = tr(c.detail)
		d.visible = c.detail != ""
	visible = true
	_reste = duree


func _process(delta: float) -> void:
	if visible:
		_reste -= delta
		if _reste <= 0.0:
			visible = false
