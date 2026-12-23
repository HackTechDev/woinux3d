extends Node
## Mods des joueurs : chaque fichier .tres du dossier (user://mods) ajoute au jeu
##   - une Demande (jeu/demande.gd) : une quete d'un habitant (champ « habitant » : Gaston,
##     Mirabelle, Barnabe...), faite apres les siennes ;
##   - une Offre (jeu/offre.gd) : une offre de plus a l'etal du troc ;
##   - une Question (jeu/question.gd) : une question de plus au quiz de Barnabe.
## Les tenues et chapeaux, eux, viennent de user://tenues (jeu/tenues_joueurs.gd). Par securite,
## un fichier qui contient du code (script integre, ou script autre que ces trois-la) est refuse,
## de meme que les ressources binaires (.res).

@export var dossier := "user://mods"
@export var habitants: NodePath = ^"../Habitants"
@export var etal: NodePath = ^"../Etal"
@export var quiz: NodePath = ^"../Quiz"
## Habitant des demandes qui n'en nomment pas.
@export var habitant_par_defaut := "Gaston"
@export var annonce := "Mods : %d quête(s), %d offre(s), %d question(s)."
## Scripts permis dans un mod.
@export var scripts_permis: PackedStringArray = ["res://jeu/demande.gd", "res://jeu/offre.gd", "res://jeu/question.gd"]

## Mots qui trahissent du code dans un .tres.
const INTERDITS: Array[StringName] = [
	&"GDScript",
	&"CSharpScript",
	&"Object(",
]

var quetes := 0
var offres := 0
var questions := 0
var refuses: PackedStringArray = []


func _ready() -> void:
	charger()
	if quetes + offres + questions > 0:
		_annoncer.call_deferred()


func _annoncer() -> void:
	get_tree().root.get_node("Partie").annoncer(tr(annonce) % [quetes, offres, questions])


func charger() -> void:
	var d := DirAccess.open(dossier)
	if d == null:
		return
	var noms := Array(d.get_files())
	noms.sort()
	for f in noms:
		if f.get_extension().to_lower() != "tres":
			continue
		var chemin := dossier.path_join(f)
		if not sur(chemin):
			refuses.append(f)
			push_warning("Mod refusé (il contient du code) : %s" % chemin)
			continue
		var r := ResourceLoader.load(chemin, "", ResourceLoader.CACHE_MODE_IGNORE)
		if r is Demande:
			_quete(r)
		elif r is Offre:
			_offre(r)
		elif r is Question:
			_question(r)
		else:
			push_warning("Mod ignoré (ni Demande, ni Offre, ni Question) : %s" % chemin)


## Un .tres sans code : pas de ressource integree de type script, et pour seules ressources
## externes les scripts permis (pas d'autre fichier, qui pourrait en contenir).
func sur(chemin: String) -> bool:
	var t := FileAccess.get_file_as_string(chemin)
	if t == "" or not t.begins_with("[gd_resource"):
		return false
	for mot in INTERDITS:
		if t.contains(mot):
			return false
	if RegEx.create_from_string("\\[sub_resource[^\\]]*type=\"Script\"").search(t):
		return false
	var re := RegEx.create_from_string("\\[ext_resource([^\\]]*)\\]")
	var chemin_re := RegEx.create_from_string("path=\"([^\"]+)\"")
	for m in re.search_all(t):
		var p := chemin_re.search(m.get_string(1))
		if p == null or not scripts_permis.has(p.get_string(1)):
			return false
	return true


func _quete(q: Demande) -> void:
	var qui := q.habitant if q.habitant != "" else habitant_par_defaut
	var h := get_node_or_null(habitants)
	if h == null:
		return
	for c in h.get_children():
		if "demandes" in c and (String(c.name).to_lower() == qui.to_lower() or str(c.get("nom")).to_lower() == qui.to_lower()):
			c.demandes.append(q)
			quetes += 1
			return
	push_warning("Mod : habitant inconnu « %s »" % qui)


func _offre(o: Offre) -> void:
	var e := get_node_or_null(etal)
	if e and "offres" in e:
		e.offres.append(o)
		offres += 1


func _question(q: Question) -> void:
	var z := get_node_or_null(quiz)
	if z and "questions" in z:
		z.questions.append(q)
		questions += 1
