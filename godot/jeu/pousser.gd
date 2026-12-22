extends Node
## Woinux pousse ce qu'il touche en marchant : les corps rigides (RigidBody3D) qu'il heurte
## repartent devant lui, a peu pres a sa vitesse s'ils sont legers, plus lentement s'ils sont lourds.

@export var corps: CharacterBody3D
## Noeud Scene (main.gd) : son « allure » est la vitesse a laquelle Woinux veut avancer, meme bloque.
@export var scene: Node
## Au-dela de cette masse (kg), Woinux ne fait presque plus bouger l'objet.
@export var masse_max := 8.0
## Vitesse donnee a un objet leger, en fraction de celle de Woinux.
@export var elan := 1.2
## Vitesse minimale de Woinux pour pousser (il ne pousse pas en se tournant sur place).
@export var vitesse_min := 0.1


func _physics_process(_delta: float) -> void:
	if corps == null:
		return
	# la vitesse apres collision est nulle quand il bute : on prend celle qu'il veut avoir
	var vitesse: float = absf(scene.allure) if scene and "allure" in scene else Vector2(corps.velocity.x, corps.velocity.z).length()
	if vitesse < vitesse_min:
		return
	for i in corps.get_slide_collision_count():
		var c := corps.get_slide_collision(i)
		var b := c.get_collider() as RigidBody3D
		if b == null or b.freeze:
			continue
		var dir := -c.get_normal()
		dir.y = 0.0
		if dir.length() < 0.1:
			continue
		dir = dir.normalized()
		var voulue := vitesse * clampf(elan + 0.1 - b.mass / maxf(masse_max, 0.01), 0.0, elan)
		var deja := b.linear_velocity.dot(dir)
		if voulue > deja:
			b.sleeping = false
			# poussee au point de contact : l'objet roule au lieu de glisser
			b.apply_impulse(dir * (voulue - deja) * b.mass, c.get_position() - b.global_position)
