extends SceneTree
## Cree jeu/quetes.tscn : les pieces des trois tenues, au bout des directions du panneau indicateur
## (Arch Linux, FreeBSD, NetHack). Ensuite, chaque piece se deplace dans l'editeur.
##
##   godot --headless --path godot -s outils/placer_quetes.gd
##
## Attention : le relancer ecrase jeu/quetes.tscn et donc les retouches faites dans l'editeur.

## Tenue : direction du panneau (degres, comme ses planches), distance du panneau, couleur, pieces [sorte, libelle].
const TENUES := {
	"Arch Linux": [-24.0, 1.0, 31.0, Color(0.09, 0.58, 0.82), [["Vetement", "le t-shirt Arch Linux"], ["Coiffe", "la casquette Arch Linux"]]],
	"FreeBSD": [18.0, -1.0, 29.0, Color(0.67, 0.17, 0.16), [["Vetement", "le t-shirt FreeBSD"], ["Coiffe", "les cornes FreeBSD"]]],
	"NetHack": [-10.0, 1.0, 21.0, Color(0.89, 0.83, 0.65), [["Vetement", "la tunique NetHack"], ["Coiffe", "le casque nain NetHack"]]],
}


func _initialize() -> void:
	var clairiere: Node3D = load("res://decor/clairiere.tscn").instantiate()
	var relief := Relief.new(clairiere)
	var panneau: Vector3 = clairiere.get_node("Panneau").position
	var arbres: Array = clairiere.get_node("Arbres").get_children().map(func(a): return Vector2(a.position.x, a.position.z))
	var racine := Node3D.new()
	racine.name = "Quetes"
	racine.set_script(load("res://jeu/quetes.gd"))
	var modele: PackedScene = load("res://jeu/objets/piece_tenue.tscn")
	for t in TENUES:
		var d: Array = TENUES[t]
		var l: float = deg_to_rad(d[0])
		var dir: Vector3 = Vector3(cos(l), 0, -sin(l)) * float(d[1])
		var coin := Node3D.new()
		coin.name = t
		coin.position = panneau + dir * d[2]
		racine.add_child(coin)
		coin.owner = racine
		var cote := Vector3(-dir.z, 0, dir.x)
		for i in d[4].size():
			var piece: Array = d[4][i]
			var p: Vector3 = coin.position + cote * (2.5 if i == 0 else -2.5) + dir * (1.5 * i)
			for essai in 20:  # pas dans un tronc
				var libre := true
				for a in arbres:
					if a.distance_to(Vector2(p.x, p.z)) < 1.3:
						libre = false
				if libre:
					break
				p += cote * 0.6
			p.y = relief.hauteur(p.x, p.z)
			var o: Node3D = modele.instantiate()
			o.name = piece[0]
			o.set("tenue", t)
			o.set("sorte", piece[0])
			o.set("libelle", piece[1])
			o.set("couleur", d[3])
			coin.add_child(o)
			o.position = p - coin.position
			o.owner = racine
		print("%s : coin en (%.1f, %.1f), a %.1f du centre" % [t, coin.position.x, coin.position.z, Vector2(coin.position.x, coin.position.z).length()])
	var ps := PackedScene.new()
	ps.pack(racine)
	print("quetes -> ", ResourceSaver.save(ps, "res://jeu/quetes.tscn"))
	clairiere.free()
	racine.free()
	quit()
