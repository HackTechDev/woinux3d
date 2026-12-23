class_name Bataille
extends Control
## Bataille de cartes (comme le Top Trumps), a la table de jeu du village : chacun pose sa carte
## du dessus ; un critere est choisi (une manche sur deux par Woinux, sinon par l'adversaire, qui
## prend son meilleur), et la plus haute valeur gagne la manche. Woinux joue avec ses cartes,
## l'adversaire avec des cartes tirees parmi toutes. Gagner la partie donne une carte manquante.

enum Etat { CHOIX, RESULTAT, FIN }

@export var collection: NodePath = ^"../../Cartes"
@export var main: NodePath = ^"../.."
@export var manches := 5
## Cartes qu'il faut posseder pour jouer.
@export var minimum := 3
## Criteres : nom affiche ; « anciennete » vaut plus pour une carte plus ancienne (0 sans annee).
@export var criteres: Dictionary[String, String] = {"anciennete": "Ancienneté", "force": "Force", "etoiles": "Rareté"}
## Echelle de chaque critere, pour que l'adversaire choisisse son meilleur.
@export var echelles: Dictionary[String, float] = {"anciennete": 60.0, "force": 10.0, "etoiles": 5.0}
@export var annee_reference := 2030
## Gain si on a deja toutes les cartes.
@export var glands_victoire := 3

var adversaire := ""
var etat := Etat.FIN
var manche := 0
var score := 0
var score_adverse := 0
var critere := ""
var mes_cartes: Array[CarteInfo] = []
var ses_cartes: Array[CarteInfo] = []
var _bloquees_avant := false


func _ready() -> void:
	visible = false
	var boutons := find_child("Criteres") as Container
	if boutons:
		for n in boutons.get_children():
			n.queue_free()
		for c in criteres:
			var b := Button.new()
			b.name = c
			b.text = criteres[c]
			b.pressed.connect(jouer.bind(c))
			boutons.add_child(b)
	var s := find_child("Suivant") as Button
	if s:
		s.pressed.connect(suivant)
	var f := find_child("Fermer") as Button
	if f:
		f.pressed.connect(fermer)


func _collection() -> Collection:
	return get_node_or_null(collection) as Collection


func valeur(c: CarteInfo, cle: String) -> float:
	match cle:
		"anciennete":
			return float(annee_reference - c.annee) if c.annee > 0 else 0.0
		"force":
			return float(c.force)
		"etoiles":
			return float(c.etoiles)
	return 0.0


## Ouvre la table de jeu contre un adversaire ; renvoie false s'il manque des cartes.
func ouvrir(contre: String) -> bool:
	var col := _collection()
	var m := get_node_or_null(main)
	visible = true
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	adversaire = contre
	manche = 0
	score = 0
	score_adverse = 0
	mes_cartes.clear()
	ses_cartes.clear()
	var miennes: Array[CarteInfo] = []
	if col:
		for c in col.cartes:
			if col.possede(c):
				miennes.append(c)
	if miennes.size() < minimum:
		etat = Etat.FIN
		_afficher(tr("Il te faut au moins %d cartes pour jouer (tu en as %d). Cherche-les dans la forêt !") % [minimum, miennes.size()])
		return false
	miennes.shuffle()
	var toutes := col.cartes.duplicate()
	toutes.shuffle()
	for i in manches:
		mes_cartes.append(miennes[i % miennes.size()])
		ses_cartes.append(toutes[i % toutes.size()])
	_commencer_manche()
	return true


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func a_moi_de_choisir() -> bool:
	return manche % 2 == 0


func _commencer_manche() -> void:
	critere = ""
	if a_moi_de_choisir():
		etat = Etat.CHOIX
		_afficher(tr("À toi de choisir un critère pour ta carte."))
	else:  # l'adversaire choisit le critere ou sa carte est la plus forte
		var c := ses_cartes[manche]
		var meilleur := ""
		for k in criteres:
			if meilleur == "" or valeur(c, k) / echelles.get(k, 1.0) > valeur(c, meilleur) / echelles.get(meilleur, 1.0):
				meilleur = k
		_resoudre(meilleur, tr("%s choisit : %s.") % [adversaire, tr(criteres[meilleur])])


## Woinux choisit un critere pour la manche en cours.
func jouer(cle: String) -> void:
	if etat != Etat.CHOIX:
		return
	_resoudre(cle, tr("Tu choisis : %s.") % tr(criteres[cle]))


func _resoudre(cle: String, annonce: String) -> void:
	critere = cle
	var a := valeur(mes_cartes[manche], cle)
	var b := valeur(ses_cartes[manche], cle)
	var r := tr("Égalité !")
	if a > b:
		score += 1
		r = tr("Tu gagnes la manche !")
	elif b > a:
		score_adverse += 1
		r = tr("%s gagne la manche.") % adversaire
	etat = Etat.RESULTAT
	_afficher("%s %s" % [annonce, r])


## Manche suivante, ou fin de la partie.
func suivant() -> void:
	if etat != Etat.RESULTAT:
		return
	manche += 1
	if manche < manches:
		_commencer_manche()
		return
	etat = Etat.FIN
	var t := tr("Match nul, %d à %d.") % [score, score_adverse]
	if score > score_adverse:
		t = tr("Tu remportes la partie, %d à %d !") % [score, score_adverse]
		var col := _collection()
		var gain := col.au_hasard() if col else null
		if gain:
			col.donner(gain)
			t += " " + tr("%s te donne une carte : %s.") % [adversaire, tr(gain.titre)]
		else:
			var p := get_tree().root.get_node("Partie")
			p.panier["gland"] = p.panier.get("gland", 0) + glands_victoire
			p.change.emit()
			t += " " + tr("%s te donne %d glands.") % [adversaire, glands_victoire]
	elif score_adverse > score:
		t = tr("%s remporte la partie, %d à %d. Une revanche ?") % [adversaire, score_adverse, score]
	_afficher(t)


func _afficher(message: String) -> void:
	var titre := find_child("Titre") as Label
	if titre:
		titre.text = tr("Bataille contre %s") % adversaire
	var sc := find_child("Score") as Label
	if sc:
		sc.text = tr("Manche %d / %d — Woinux %d, %s %d") % [mini(manche + 1, manches), manches, score, adversaire, score_adverse]
		sc.visible = not mes_cartes.is_empty()
	var mienne := find_child("MaCarte") as CarteVue
	var sienne := find_child("SaCarte") as CarteVue
	var i := mini(manche, manches - 1)
	if mienne:
		mienne.visible = not mes_cartes.is_empty()
		mienne.carte = mes_cartes[i] if not mes_cartes.is_empty() else null
	if sienne:
		sienne.visible = not ses_cartes.is_empty()
		sienne.carte = ses_cartes[i] if not ses_cartes.is_empty() else null
		sienne.connue = etat != Etat.CHOIX
	var vals := find_child("Valeurs") as Label
	if vals:
		vals.text = ""
		if critere != "" and not mes_cartes.is_empty():
			vals.text = "%s : %s / %s" % [tr(criteres[critere]), _texte_valeur(mes_cartes[i], critere), _texte_valeur(ses_cartes[i], critere)]
	var m := find_child("Message") as Label
	if m:
		m.text = message
	var boutons := find_child("Criteres") as Container
	if boutons:
		boutons.visible = etat == Etat.CHOIX
		for b in boutons.get_children():
			(b as Button).disabled = etat != Etat.CHOIX
	var s := find_child("Suivant") as Button
	if s:
		s.visible = etat == Etat.RESULTAT
		if s.visible:
			s.grab_focus.call_deferred()
	if etat == Etat.CHOIX and boutons and boutons.get_child_count() > 0:
		(boutons.get_child(0) as Control).grab_focus.call_deferred()
	elif etat == Etat.FIN:
		var f := find_child("Fermer") as Button
		if f:
			f.grab_focus.call_deferred()


func _texte_valeur(c: CarteInfo, cle: String) -> String:
	match cle:
		"anciennete":
			return str(c.annee) if c.annee > 0 else tr("sans date")
		"etoiles":
			return "★".repeat(c.etoiles)
	return str(int(valeur(c, cle)))


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		fermer()
		get_viewport().set_input_as_handled()
