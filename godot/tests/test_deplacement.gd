extends "res://tests/base.gd"
## Deplacement libre : avancer, reculer, tourner, sauter, et rester sur le sol.

var depart: Vector3
var angle: float
var haut := 0.0


func etapes(n: int) -> void:
	var j: CharacterBody3D = scene.joueur
	match n:
		0:
			j.global_position = Vector3(-2, 0.5, 6)
		30:
			depart = j.global_position
			action("avancer", true)
		90:
			action("avancer", false)
			var avance := (j.global_position - depart) * Vector3(1, 0, 1)
			verifier(avance.length() > 0.5, "Woinux avance (%.2f m en 1 s)" % avance.length())
			verifier(j.is_on_floor(), "il reste sur le sol")
			depart = j.global_position
			action("reculer", true)
		150:
			action("reculer", false)
			var recul := (j.global_position - depart) * Vector3(1, 0, 1)
			verifier(recul.length() > 0.3, "il recule (%.2f m)" % recul.length())
			angle = j.rotation.y
			action("tourner_gauche", true)
		180:
			action("tourner_gauche", false)
			verifier(absf(angle_difference(angle, j.rotation.y)) > 0.3, "il tourne (%.0f°)" % rad_to_deg(angle_difference(angle, j.rotation.y)))
			depart = j.global_position
			action("sauter", true)
		181:
			action("sauter", false)
		240:
			verifier(haut > 0.25, "il saute (%.2f m)" % haut)
		300:
			verifier(j.is_on_floor() and absf(j.global_position.y - depart.y) < 0.2, "il retombe sur le sol")
			finir()
	if n > 181 and n < 240:
		haut = maxf(haut, j.global_position.y - depart.y)
