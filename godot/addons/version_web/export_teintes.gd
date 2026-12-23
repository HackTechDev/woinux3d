@tool
extends EditorExportPlugin
## A l'export web, convertit les nuances du decor de chaque scene (jeu/teintes_web.gd).

const REGLAGES := "res://jeu/teintes_web.tres"

var _teintes: TeintesWeb


func _get_name() -> String:
	return "TeintesWeb"


func _begin_customize_scenes(_plateforme: EditorExportPlatform, fonctions: PackedStringArray) -> bool:
	if not fonctions.has("web"):
		return false
	_teintes = (load(REGLAGES) as TeintesWeb).duplicate()
	return true


func _customize_scene(scene: Node, _chemin: String) -> Node:
	return scene if _teintes.convertir(scene) > 0 else null


func _end_customize_scenes() -> void:
	_teintes = null


func _get_customization_configuration_hash() -> int:
	return hash(REGLAGES + "1")
