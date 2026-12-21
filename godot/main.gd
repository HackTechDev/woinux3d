extends Node3D
## Enchaine tous les mouvements de Woinux, en boucle : Repos, Saluer, Marcher, puis
## le Spectacle (marche, salut, sauts, pirouette, danse, clin d'oeil) avec sa bande-son.
## Les touches 1 a 4 jouent un seul mouvement, 0 revient a l'enchainement.

const PROGRAMME := [["Repos", 1], ["Saluer", 1], ["Marcher", 4], ["Spectacle", 1]]
const FONDU := 0.3

@onready var anim: AnimationPlayer = $Woinux.find_child("AnimationPlayer") as AnimationPlayer
@onready var son: AudioStreamPlayer = $BandeSon
@onready var titre: Label = $Interface/Titre

var etape := 0
var reste := 0
var seul := ""  # mouvement joue seul, en boucle ; vide pendant l'enchainement


func _ready() -> void:
	anim.animation_finished.connect(_fini)
	_etape(0)


func _etape(i: int) -> void:
	etape = i % PROGRAMME.size()
	reste = PROGRAMME[etape][1]
	_jouer(PROGRAMME[etape][0])


func _jouer(nom: String) -> void:
	if anim.current_animation == nom or anim.assigned_animation == nom:
		anim.stop()
	anim.play(nom, FONDU)
	if nom == "Spectacle":
		son.play()
	else:
		son.stop()
	var n := PROGRAMME.size()
	titre.text = "Woinux : %s" % nom + ("" if seul else "   (%d/%d)" % [etape + 1, n])


func _fini(_nom: StringName) -> void:
	if seul:
		_jouer(seul)
		return
	reste -= 1
	if reste > 0:
		_jouer(PROGRAMME[etape][0])
	else:
		_etape(etape + 1)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4:
			seul = PROGRAMME[event.keycode - KEY_1][0]
			_jouer(seul)
		KEY_0:
			seul = ""
			_etape(0)
		KEY_SPACE:
			anim.speed_scale = 1.0 - anim.speed_scale
			son.stream_paused = anim.speed_scale == 0.0
