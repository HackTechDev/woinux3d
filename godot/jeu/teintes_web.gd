@tool
class_name TeintesWeb
extends Resource
## Nuances du decor pour la version web (rendu Compatibilite, WebGL 2). Les parametres d'instance
## des shaders y sont limites : 4096 places pour tout le jeu, et chaque objet qui en a un en
## reserve 16, soit environ 250 objets ; au-dela, les objets perdent leur nuance. Une nuance posee
## sur un objet garde sa place meme si on l'efface ensuite : la conversion se fait donc a l'export
## web (greffon addons/version_web), sur les scenes exportees. Sur chaque objet du decor (materiau
## shaders/feuillage.gdshader), la nuance d'instance est remplacee par une copie du materiau
## (shaders/feuillage_web.gdshader) qui porte la nuance, partagee par les objets de meme nuance.
## Reglages : jeu/teintes_web.tres.

@export var shader_decor: Shader = preload("res://shaders/feuillage.gdshader")
@export var shader_web: Shader = preload("res://shaders/feuillage_web.gdshader")
## Pas des nuances : deux nuances plus proches que ce pas partagent leur materiau.
@export var pas := 1.0 / 64.0

var _copies := {}  # [materiau, nuance arrondie] -> copie


## Convertit les objets de la scene ; rend le nombre d'objets changes.
func convertir(racine: Node) -> int:
	var n := 0
	if _objet(racine):
		n += 1
	for c in racine.get_children(true):
		n += convertir(c)
	return n


func _objet(n: Node) -> bool:
	if not (n is GeometryInstance3D):
		return false
	var g := n as GeometryInstance3D
	var nu: Variant = g.get_instance_shader_parameter("nuance")
	var nuance: Color = nu if nu is Color else Color(1, 1, 1)
	var fait := false
	if _decor(g.material_override):
		g.material_override = _copie(g.material_override, nuance)
		fait = true
	elif g is MeshInstance3D and (g as MeshInstance3D).mesh:
		var mi := g as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(s)
			if m == null:
				m = mi.mesh.surface_get_material(s)
			if _decor(m):
				mi.set_surface_override_material(s, _copie(m, nuance))
				fait = true
	if fait and nu != null:
		g.set_instance_shader_parameter("nuance", null)  # retire de la scene enregistree
	return fait


func _decor(m: Material) -> bool:
	return m is ShaderMaterial and (m as ShaderMaterial).shader == shader_decor


func _copie(m: Material, nuance: Color) -> ShaderMaterial:
	var q := Color(snappedf(nuance.r, pas), snappedf(nuance.g, pas), snappedf(nuance.b, pas))
	var cle := [m.get_rid(), q]
	if not _copies.has(cle):
		var c := m.duplicate() as ShaderMaterial
		c.shader = shader_web
		c.set_shader_parameter("nuance", q)
		_copies[cle] = c
	return _copies[cle]


func materiaux() -> int:
	return _copies.size()
