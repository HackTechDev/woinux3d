extends Node
## Contenus ajoutes par les membres de l'association et par les joueurs, sans toucher au code.
## Chaque fichier des « dossiers » (res://contenus, livre avec le jeu, puis user://mods, sur
## l'ordinateur du joueur) ajoute au jeu :
##   - .tres Demande (jeu/demande.gd) : une quete d'un habitant (champ « habitant » : Gaston,
##     Mirabelle, Barnabe...), faite apres les siennes ;
##   - .tres Offre (jeu/offre.gd) : une offre de plus a l'etal du troc ;
##   - .tres Question (jeu/question.gd) : une question de plus au quiz de Barnabe ;
##   - .tres CarteInfo (jeu/carte_info.gd) : une carte a collectionner de plus (son nom de fichier
##     ne doit pas etre celui d'une carte du jeu) ;
##   - .tres TextePanneau (jeu/texte_panneau.gd) : un panneau d'information plante dans la foret ;
##   - .txt : des questions du quiz au format texte (voir lire_questions).
## Modeles et mode d'emploi : dossier contenus/ a la racine du depot. Les tenues et chapeaux
## viennent de user://tenues (jeu/tenues_joueurs.gd). Par securite, un fichier de user:// qui
## contient du code (script integre, script non permis, renvoi vers un autre fichier) est refuse,
## de meme que les ressources binaires ; ceux de res://contenus font partie du jeu.

@export var dossiers: PackedStringArray = ["res://contenus", "user://mods"]
@export var habitants: NodePath = ^"../Habitants"
@export var etal: NodePath = ^"../Etal"
@export var quiz: NodePath = ^"../Quiz"
@export var collection: NodePath = ^"../Cartes"
@export var panneaux: NodePath = ^"../PanneauxInfo"
@export var scene_panneau: PackedScene = preload("res://jeu/objets/panneau_info.tscn")
## Habitant des demandes qui n'en nomment pas.
@export var habitant_par_defaut := "Gaston"
@export var annonce := "Contenus ajoutés : %d quête(s), %d offre(s), %d question(s), %d carte(s), %d panneau(x)."
## Scripts permis dans un fichier de user://.
@export var scripts_permis: PackedStringArray = ["res://jeu/demande.gd", "res://jeu/offre.gd", "res://jeu/question.gd", "res://jeu/carte_info.gd", "res://jeu/texte_panneau.gd"]
## Autres fichiers vers lesquels un fichier de user:// peut renvoyer (la famille d'une carte).
@export var dossiers_permis: PackedStringArray = ["res://jeu/cartes/"]

## Mots qui trahissent du code dans un .tres.
const INTERDITS: Array[StringName] = [
	&"GDScript",
	&"CSharpScript",
	&"Object(",
]

var quetes := 0
var offres := 0
var questions := 0
var cartes := 0
var panneaux_ajoutes := 0
var refuses: PackedStringArray = []


func _ready() -> void:
	for d in dossiers:
		charger(d)
	if quetes + offres + questions + cartes + panneaux_ajoutes > 0:
		_annoncer.call_deferred()


func _annoncer() -> void:
	get_tree().root.get_node("Partie").annoncer(tr(annonce) % [quetes, offres, questions, cartes, panneaux_ajoutes])


func _fichiers(dossier: String) -> Array:
	var d := DirAccess.open(dossier)
	if d == null:
		return []
	var l: Array = []
	for f in d.get_files():
		f = f.trim_suffix(".remap")  # version exportee : les .tres sont convertis
		if not l.has(f):
			l.append(f)
	l.sort()
	return l


func charger(dossier: String) -> void:
	var du_jeu := dossier.begins_with("res://")
	for f in _fichiers(dossier):
		var chemin := dossier.path_join(f)
		var ext := String(f).get_extension().to_lower()
		if ext == "txt":
			for q in lire_questions(chemin):
				_question(q)
			continue
		if ext != "tres":
			continue
		if not du_jeu and not sur(chemin):
			refuses.append(f)
			push_warning("Contenu refusé (il contient du code) : %s" % chemin)
			continue
		var r := ResourceLoader.load(chemin, "", ResourceLoader.CACHE_MODE_IGNORE)
		if r is Demande:
			_quete(r)
		elif r is Offre:
			_offre(r)
		elif r is Question:
			_question(r)
		elif r is CarteInfo:
			_carte(r, chemin)
		elif r is TextePanneau:
			_panneau(r, String(f).get_basename())
		else:
			push_warning("Contenu ignoré (type inconnu) : %s" % chemin)


## Un .tres sans code : pas de ressource integree de type script, et pour seules ressources
## externes les scripts permis et les fichiers des dossiers permis.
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
		if p == null:
			return false
		var c := p.get_string(1)
		if scripts_permis.has(c):
			continue
		var ok := false
		for d in dossiers_permis:
			ok = ok or (c.begins_with(d) and c.get_extension() == "tres" and not c.contains(".."))
		if not ok:
			return false
	return true


## Questions au format texte, separees par une ligne vide :
##   Q: Peut-on vendre un logiciel libre ?
##   R: * Oui        (l'etoile marque la bonne reponse)
##   R: Non
##   E: Oui : « libre » parle de libertes, pas de prix.
## Les lignes qui commencent par # sont des commentaires.
func lire_questions(chemin: String) -> Array[Question]:
	var l: Array[Question] = []
	var texte := FileAccess.get_file_as_string(chemin)
	var base := chemin.get_file().get_basename()
	var q: Question = null
	var lignes := texte.split("\n") + PackedStringArray([""])
	for brute in lignes:
		var ligne := brute.strip_edges()
		if ligne.begins_with("#"):
			continue
		if ligne == "":
			if q and q.texte != "" and q.reponses.size() >= 2:
				q.id = "texte_%s_%d" % [base, l.size() + 1]
				l.append(q)
			q = null
			continue
		var cle := ligne.substr(0, 2).to_upper()
		var valeur := ligne.substr(2).strip_edges()
		if q == null:
			q = Question.new()
			q.reponses = PackedStringArray()
		match cle:
			"Q:":
				q.texte = valeur
			"R:":
				if valeur.begins_with("*"):
					q.bonne = q.reponses.size()
					valeur = valeur.substr(1).strip_edges()
				q.reponses.append(valeur)
			"E:":
				q.explication = valeur
	return l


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
	push_warning("Contenu : habitant inconnu « %s »" % qui)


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


func _carte(c: CarteInfo, chemin: String) -> void:
	var col := get_node_or_null(collection)
	if col == null:
		return
	if c.resource_path == "":
		c.resource_path = chemin  # son nom de fichier est son identifiant
	if col.par_id(c.id()):
		push_warning("Contenu : la carte « %s » existe déjà dans le jeu" % c.id())
		return
	col.cartes.append(c)
	cartes += 1


func _panneau(t: TextePanneau, nom: String) -> void:
	var parent := get_node_or_null(panneaux)
	if parent == null or scene_panneau == null:
		return
	var p := scene_panneau.instantiate()
	p.name = "Contenu_" + nom.validate_node_name()
	p.titre = t.titre
	p.texte = t.texte
	p.position = t.position - (parent as Node3D).global_position if parent is Node3D else t.position
	p.rotation_degrees.y = t.lacet
	parent.add_child(p)
	panneaux_ajoutes += 1
