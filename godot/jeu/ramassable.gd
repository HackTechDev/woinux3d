class_name Ramassable
extends Area3D
## Objet a ramasser (gland, chataigne, truffe) : Woinux le prend en passant dessus.
## Il tourne doucement et brille par instants, pour se reperer dans l'herbe.

@export var sorte := "gland"
@export var nombre := 1
## Tours par seconde, et ecart entre deux eclats en secondes.
@export var rotation_vitesse := 0.15
@export var eclat_periode := 3.0

var _t := randf() * 10.0
var _pris := false


func _ready() -> void:
	add_to_group("regardable")  # Woinux tourne la tete vers lui (jeu/regard.gd)
	body_entered.connect(_touche)


func _process(delta: float) -> void:
	_t += delta
	rotation.y += TAU * rotation_vitesse * delta
	var e := get_node_or_null("Eclat") as Node3D
	if e:  # petit eclat qui grossit et disparait
		var k := fmod(_t, eclat_periode) / 0.35
		e.visible = k < 1.0
		e.scale = Vector3.ONE * sin(clampf(k, 0.0, 1.0) * PI)


func _touche(corps: Node3D) -> void:
	if _pris or not corps is CharacterBody3D:
		return
	_pris = true
	Partie.ramasser(self, sorte, nombre)
	var t := create_tween()
	t.tween_property(self, "position:y", position.y + 0.6, 0.35).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(self, "scale", Vector3.ONE * 0.01, 0.35)
	t.tween_callback(queue_free)
