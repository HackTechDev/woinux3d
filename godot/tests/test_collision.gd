extends "res://tests/base.gd"
## Collisions : un mur pose devant Woinux l'arrete, et il ne passe pas sous le sol en tombant.

var mur: StaticBody3D


func etapes(n: int) -> void:
	var j: CharacterBody3D = scene.joueur
	match n:
		0:
			j.global_position = Vector3(-2, 0.5, 6)
			j.rotation.y = 0.0
		20:
			mur = StaticBody3D.new()
			var forme := CollisionShape3D.new()
			var boite := BoxShape3D.new()
			boite.size = Vector3(4, 3, 0.3)
			forme.shape = boite
			mur.add_child(forme)
			scene.add_child(mur)
			mur.global_position = j.global_position + j.global_basis.z * 1.5 + Vector3.UP * 1.0
			action("avancer", true)
		200:
			action("avancer", false)
			var devant := (mur.global_position - j.global_position).dot(j.global_basis.z)
			verifier(devant > 0.3, "le mur arrête Woinux (il est encore %.2f m devant)" % devant)
			mur.queue_free()
			j.global_position = Vector3(-2, 6, 6)  # chute de haut
		320:
			verifier(j.is_on_floor(), "après une chute il se pose sur le sol")
			verifier(j.global_position.y > -1.0, "il n'est pas passé sous le sol (y = %.2f)" % j.global_position.y)
			finir()
