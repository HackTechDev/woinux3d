class_name Habitant
extends Animal
## Habitant du village : il suit ses horaires (ressources Horaire) d'un repere a l'autre, parle a
## Woinux (E : une replique, ou une petite demande) et rentre chez lui la nuit. Ses demandes
## (ressources Demande) se suivent : l'une faite, il passe a la suivante. L'avancement est garde
## dans Partie.habitants (nom -> etape : 2 x demande, +1 si elle a ete faite a Woinux).

@export var nom := "Gaston"
## Ce qu'il est (« le boulanger »), dit en se presentant.
@export var metier := ""
@export var couleur := Color(0.45, 0.3, 0.2)
@export var couleur_habit := Color(0.9, 0.88, 0.8)
@export var chapeau := false
@export var horaires: Array[Horaire] = []
## Repliques au hasard quand il n'a rien a demander.
@export_multiline var repliques: PackedStringArray = []
@export var demandes: Array[Demande] = []
## Partages (jeu/partage.gd) qu'il propose une fois ses demandes faites.
@export var partages: Array[Partage] = []
## Paliers d'amitie (jeu/amitie.gd) : dialogues, cadeaux et chapitres de son histoire.
@export var amities: Array[Amitie] = []
## Points d'amitie pour atteindre chaque niveau (1, 2, 3, 4).
@export var seuils: PackedInt32Array = [3, 8, 15, 25]
## Points gagnes : premiere conversation du jour, demande faite, commande livree.
@export var points_bonjour := 1
@export var points_demande := 3
@export var points_commande := 2
## Quiz (jeu/quiz.gd) qu'il propose quand il n'a rien a demander (vide : aucun).
@export var quiz: NodePath
@export var vitesse := 0.9
## Jeu qui le deplace (jeu/cache_cache_inverse.gd) ; nul : il suit ses horaires.
var conduit: Node = null
## Reperes des horaires, et noeuds Journee et Dialogue.
@export var lieux: NodePath = ^"../Lieux"
@export var dialogue: NodePath = ^"../../Interface/Dialogue"

var horaire: Horaire
var _t := 0.0
var _parle := 0.0  # il regarde Woinux pendant qu'il parle


func _ready() -> void:
	add_to_group("habitants")
	super()
	var m := get_node_or_null("Modele/Corps") as MeshInstance3D
	if m:
		var mat := (m.mesh.surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
		mat.albedo_color = couleur
		for n in ["Modele/Corps", "Modele/Tete", "Modele/OreilleG", "Modele/OreilleD"]:
			var p := get_node_or_null(n) as MeshInstance3D
			if p:
				p.material_override = mat
	var h := get_node_or_null("Modele/Habit") as MeshInstance3D
	if h:
		var mat2 := (h.mesh.surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
		mat2.albedo_color = couleur_habit
		h.material_override = mat2
	var c := get_node_or_null("Modele/Chapeau") as Node3D
	if c:
		c.visible = chapeau
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): parler())
	_placer(true)


func _horaire_courant() -> Horaire:
	for h in horaires:
		if h.maintenant(Partie.heure):
			return h
	return null


func _repere() -> Node3D:
	var l := get_node_or_null(lieux)
	return l.get_node_or_null(horaire.lieu) as Node3D if l and horaire else null


## Le met a sa place (au lancement, ou quand il sort de chez lui).
func _placer(tout_de_suite := false) -> void:
	horaire = _horaire_courant()
	var r := _repere()
	if r and (tout_de_suite or horaire.chez_lui):
		global_position = r.global_position
		global_position.y = sol(global_position.x, global_position.z, global_position.y)
	_visible(horaire == null or not horaire.chez_lui)


func _visible(oui: bool) -> void:
	visible = oui
	var i := get_node_or_null("Interaction") as Area3D
	if i:
		i.monitoring = oui


func _process(delta: float) -> void:
	_t += delta
	if conduit:
		return  # un jeu le deplace lui-meme (cache-cache inverse)
	var h := _horaire_courant()
	if h != horaire:
		var avant := horaire
		horaire = h
		if avant and avant.chez_lui:  # il sort de chez lui
			_visible(true)
	var r := _repere()
	var modele := get_node_or_null("Modele") as Node3D
	var marche := false
	if r and visible:
		var d := r.global_position - global_position
		d.y = 0.0
		if d.length() > 0.3 and _parle <= 0.0:
			marche = true
			var pas := minf(d.length(), vitesse * delta)
			global_position += d.normalized() * pas
			global_position.y = sol(global_position.x, global_position.z, global_position.y)
			tourner_vers(d, 6.0 * delta)
		elif horaire and horaire.chez_lui:  # arrive a sa porte : il rentre
			_visible(false)
		elif _parle <= 0.0:
			rotation.y = lerp_angle(rotation.y, r.global_rotation.y, 2.0 * delta)
	if _parle > 0.0:
		_parle -= delta
		if _joueur:
			tourner_vers(_joueur.global_position - global_position, 6.0 * delta)
	if modele:  # il se dandine en marchant, hoche la tete en parlant
		modele.rotation.z = sin(_t * 8.0) * 0.08 if marche else lerpf(modele.rotation.z, 0.0, 5.0 * delta)
		modele.position.y = absf(sin(_t * 8.0)) * 0.05 if marche else 0.0
		var tete := get_node_or_null("Modele/Tete") as Node3D
		if tete:
			tete.rotation.x = sin(_t * 10.0) * 0.12 if _parle > 0.0 else 0.0


func etape() -> int:
	return Partie.habitants.get(nom, 0)


func points() -> int:
	return int(Partie.amitie.get(nom, {}).get("points", 0))


func niveau() -> int:
	var n := 0
	for s in seuils:
		if points() >= s:
			n += 1
	return n


## Ajoute des points d'amitie (et annonce un nouveau niveau).
func gagner_amitie(n: int) -> void:
	var avant := niveau()
	var a: Dictionary = Partie.amitie.get(nom, {})
	a["points"] = int(a.get("points", 0)) + n
	Partie.amitie[nom] = a
	if niveau() > avant:
		Partie.annoncer(tr("Amitié avec %s : %s") % [nom, coeurs()])


func coeurs() -> String:
	return "♥".repeat(niveau()) + "♡".repeat(seuils.size() - niveau())


## Le premier palier d'amitie atteint et pas encore vu : son dialogue, son cadeau, son chapitre.
func _amitie() -> String:
	var a: Dictionary = Partie.amitie.get(nom, {})
	var vus: Array = a.get("vus", [])
	for am in amities:
		if am.niveau <= niveau() and not vus.has(am.niveau):
			vus.append(am.niveau)
			a["vus"] = vus
			Partie.amitie[nom] = a
			if am.cadeau_nombre > 0:
				_recevoir(am.cadeau, am.cadeau_nombre)
			if am.titre != "":
				Partie.decouvrir("amitie_%s_%d" % [name, am.niveau], tr(am.titre), tr(am.detail))
			return tr(am.texte)
	return ""


## Le partage en cours (le premier pas fini) : propose, recoit, rend plus tard, puis chaque jour.
## Renvoie [texte, en_attente].
func _partager() -> Array:
	for pa in partages:
		var cle := "partage:" + pa.id()
		var etat: Dictionary = Partie.habitants.get(cle, {})
		var e: int = etat.get("etat", -1)
		if e == -1:
			Partie.habitants[cle] = {"etat": 0}
			return [tr(pa.texte), false]
		if e == 0:
			var ok := false
			if pa.prete():
				ok = Partie.objets.has(pa.objet)
				if ok:
					Partie.objets.erase(pa.objet)
			else:
				ok = Partie.payer({pa.objet: pa.nombre})
			if not ok:
				return [tr(pa.texte), true]
			Partie.habitants[cle] = {"etat": 1, "jour": Partie.jour}
			Partie.change.emit()
			return [tr(pa.merci), false]
		if e == 1:
			if Partie.jour < int(etat.get("jour", 0)) + pa.delai:
				continue
			if pa.prete() and not Partie.objets.has(pa.objet):
				Partie.objets.append(pa.objet)
			_recevoir(pa.retour, pa.retour_nombre)
			Partie.habitants[cle] = {"etat": 2, "jour": Partie.jour}
			Partie.decouvrir("partage_" + pa.id(), tr("Le partage fait grandir"), tr(pa.texte_retour))
			return [tr(pa.texte_retour), false]
		if e == 2 and pa.chaque_jour > 0 and Partie.jour > int(etat.get("jour", 0)):
			_recevoir(pa.retour, pa.chaque_jour)
			Partie.habitants[cle] = {"etat": 2, "jour": Partie.jour}
			return [tr(pa.texte_chaque_jour), false]
	return ["", false]


func _recevoir(sorte: String, n: int) -> void:
	Partie.panier[sorte] = Partie.panier.get(sorte, 0) + n
	Partie.change.emit()
	Partie.annoncer(tr("%s donne %d %s à Woinux.") % [nom, n, Partie.nom(sorte, n)])


## Woinux lui parle : il demande, recoit ce qu'il a demande, ou dit une replique.
func parler() -> void:
	_parle = 4.0
	var a: Dictionary = Partie.amitie.get(nom, {})
	if int(a.get("jour", -99)) != int(Partie.jour):  # premiere conversation du jour
		gagner_amitie(points_bonjour)
		a = Partie.amitie[nom]
		a["jour"] = int(Partie.jour)
		Partie.amitie[nom] = a
	var e := etape()
	var k := e / 2
	var texte := ""
	var en_attente := false  # il attend encore ce qu'il a demande
	if k < demandes.size():
		var d := demandes[k]
		if e % 2 == 0:
			Partie.habitants[nom] = e + 1
			texte = tr(d.texte)
		elif Partie.payer({d.objet: d.nombre}):
			Partie.panier[d.recompense] = Partie.panier.get(d.recompense, 0) + d.recompense_nombre
			Partie.habitants[nom] = e + 1
			Partie.change.emit()
			gagner_amitie(points_demande)
			texte = tr(d.merci)
			Partie.annoncer(tr("%s donne %d %s à Woinux.") % [nom, d.recompense_nombre, Partie.nom(d.recompense, d.recompense_nombre)])
		else:
			en_attente = true
			texte = tr("Tu m'apportes %d %s ? Tu en as %d.") % [d.nombre, Partie.nom(d.objet, d.nombre), Partie.panier.get(d.objet, 0)]
	var moment := _amitie() if not en_attente else ""
	if moment != "":
		texte = moment  # un moment d'amitie passe avant le reste
	if texte == "":
		var r := _partager()
		texte = r[0]
		en_attente = en_attente or r[1]
	var qz := get_node_or_null(quiz) if not quiz.is_empty() else null
	if qz and texte == "":  # plus rien a demander : le quiz remplace ses repliques
		qz.lancer(nom)
		return
	if texte == "":
		texte = tr(repliques[randi() % repliques.size()]) if repliques.size() else tr("Bonjour, Woinux !")
		if horaire and horaire.activite != "" and randf() < 0.5:
			texte = tr("Je %s.") % tr(horaire.activite)
	var dl := get_node_or_null(dialogue)
	if dl:
		var titre := nom if metier == "" else "%s, %s" % [nom, tr(metier)]
		if seuils.size():
			titre += "  " + coeurs()
		dl.dire(titre, texte, self)
	if qz and en_attente:  # en attendant ce qu'il a demande, une petite question
		qz.lancer(nom)
