extends Node
## Quiz du village : un habitant (champ « quiz » de jeu/habitant.gd) pose quelques questions sur
## Linux et le libre, avec la reponse expliquee. Les questions sont les ressources Question du
## dossier (toutes celles qu'on y ajoute) et de la liste « questions ». Une bonne reponse rapporte
## des glands la premiere fois seulement ; les questions pas encore reussies passent d'abord.

@export_dir var dossier := "res://jeu/quiz"
@export var questions: Array[Question] = []
@export var par_partie := 3
@export var glands_par_bonne := 2
@export var fenetre: NodePath = ^"../Interface/Question"
@export var titre := "Quiz de %s — question %d/%d"
@export var bilan := "Quiz : %d bonne(s) réponse(s) sur %d. %s"
@export var gain := "+%d glands !"
@export var sans_gain := "Toutes ces questions étaient déjà réussies."

var _serie: Array[Question] = []
var _i := 0
var _bonnes := 0
var _gagnes := 0
var _qui := ""


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func toutes() -> Array[Question]:
	var l: Array[Question] = questions.duplicate()
	if dossier != "":
		for f in ResourceLoader.list_directory(dossier):
			var q := load(dossier.path_join(f)) as Question
			if q and not l.has(q):
				l.append(q)
	return l


func cle(q: Question) -> String:
	if q.id != "":
		return "quiz:" + q.id
	var b := q.resource_path.get_file().get_basename()
	return "quiz:" + ("mod_" + b if q.resource_path.begins_with("user://") else b)


func reussie(q: Question) -> bool:
	return _partie().ramasses.has(cle(q))


func en_cours() -> bool:
	return not _serie.is_empty()


## Lance une partie de quiz posee par « qui ».
func lancer(qui: String) -> void:
	var l := toutes()
	if l.is_empty() or en_cours():
		return
	l.shuffle()
	l.sort_custom(func(a, b): return not reussie(a) and reussie(b))
	_serie = l.slice(0, mini(par_partie, l.size()))
	_i = 0
	_bonnes = 0
	_gagnes = 0
	_qui = qui
	var f := get_node_or_null(fenetre)
	if f and not f.repondu.is_connected(_repondu):
		f.repondu.connect(_repondu)
	_poser()


func _poser() -> void:
	var f := get_node_or_null(fenetre)
	if f and _i < _serie.size():
		f.poser(_serie[_i], tr(titre) % [_qui, _i + 1, _serie.size()])


func _repondu(juste: bool) -> void:
	if not en_cours():
		return
	var q := _serie[_i]
	var p := _partie()
	if juste:
		_bonnes += 1
		if not reussie(q):
			p.ramasses.append(cle(q))
			p.panier["gland"] = p.panier.get("gland", 0) + glands_par_bonne
			_gagnes += glands_par_bonne
			p.change.emit()
	_i += 1
	if _i < _serie.size():
		_poser()
		return
	var n := _serie.size()
	_serie.clear()
	p.annoncer(tr(bilan) % [_bonnes, n, tr(gain) % _gagnes if _gagnes > 0 else tr(sans_gain)])
