extends Label
## Message au milieu de l'ecran (Partie.annoncer) : apparait, reste un moment, puis s'efface.

## Secondes d'affichage.
@export var duree := 3.5

var _tw: Tween


func _ready() -> void:
	modulate.a = 0.0
	Partie.annonce.connect(dire)


func dire(texte: String) -> void:
	text = texte
	if _tw:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(self, "modulate:a", 1.0, 0.25)
	_tw.tween_interval(duree)
	_tw.tween_property(self, "modulate:a", 0.0, 0.8)
