class_name BruitPas
extends AudioStreamPlayer3D
## Bruit de pas : un son chaque fois qu'un pied de Woinux se pose (os « pieds » du squelette),
## quel que soit le mouvement (marche, course, pietinement, reception d'un saut). Le son depend
## de ce qui est sous les pieds, et il est plus fort quand Woinux va vite.
## Le son de base est « stream » (l'herbe) ; « sons_sol » donne d'autres sons selon le sol.

## Emis a chaque pas, avec le son joue et la position du pied.
signal pose(son: AudioStream, pied: Vector3)

@export var squelette: Skeleton3D
@export var corps: CharacterBody3D
@export var pieds: PackedStringArray = ["pied_G", "pied_D"]
## Un pied touche le sol quand il descend sous cette hauteur (au-dessus des pieds du personnage)...
@export var hauteur_contact := 0.09
## ... apres s'etre leve au-dessus de celle-ci.
@export var hauteur_levee := 0.15
## Sons selon le sol : nom d'un noeud parmi les parents de ce que Woinux a sous les pieds -> son.
@export var sons_sol: Dictionary[String, AudioStream] = {}
## Volume en dB a l'arret ou au pas lent, et a pleine course (vitesse_pleine).
@export var volume_lent := -10.0
@export var volume_course := -1.0
@export var vitesse_pleine := 2.2
## Silence tant que ce lecteur joue (la bande-son du spectacle a ses propres bruits de sabots).
@export var muet_pendant: AudioStreamPlayer

var _os: PackedInt32Array = []
var _leve: Array[bool] = []
var _son_herbe: AudioStream
## Son impose par un autre noeud (l'eau, voir Patauger), a la place de celui du sol.
var son_force: AudioStream = null


func _ready() -> void:
	_son_herbe = stream
	for p in pieds:
		_os.append(squelette.find_bone(p) if squelette else -1)
		_leve.append(false)


func _process(_delta: float) -> void:
	if squelette == null or corps == null:
		return
	for i in _os.size():
		if _os[i] < 0:
			continue
		var h := (squelette.global_transform * squelette.get_bone_global_pose(_os[i])).origin.y - corps.global_position.y
		if h > hauteur_levee:
			_leve[i] = true
		elif h < hauteur_contact and _leve[i]:
			_leve[i] = false
			if corps.is_on_floor() and not (muet_pendant and muet_pendant.playing):
				poser((squelette.global_transform * squelette.get_bone_global_pose(_os[i])).origin)


## Joue un pas, avec le son du sol actuel.
func poser(pied := Vector3.INF) -> void:
	if pied == Vector3.INF:
		pied = corps.global_position
	stream = son_force if son_force else _son_du_sol()
	var v := Vector2(corps.velocity.x, corps.velocity.z).length()
	volume_db = lerpf(volume_lent, volume_course, clampf(v / maxf(vitesse_pleine, 0.01), 0.0, 1.0))
	play()
	pose.emit(stream, pied)


func _son_du_sol() -> AudioStream:
	for i in corps.get_slide_collision_count():
		var c := corps.get_slide_collision(i)
		if c.get_normal().y < 0.5:
			continue
		var n := c.get_collider() as Node
		while n:
			if sons_sol.has(String(n.name)):
				return sons_sol[String(n.name)]
			n = n.get_parent()
	return _son_herbe
