extends Control
## Terminal du vieil ordinateur de la cabane : on y tape de vraies commandes (ls, cd, pwd, cat,
## echo, man, whoami, clear, aide, exit) sur un systeme de fichiers imaginaire (SystemeFichiers).
## La premiere commande reussie d'un type donne sa carte a collectionner, si elle existe ; lire
## certains fichiers rapporte un tresor (une seule fois).

@export var systeme: SystemeFichiers
@export var collection: NodePath = ^"../../Cartes"
@export var main: NodePath = ^"../.."
@export var vert := Color(0.45, 1.0, 0.55)
@export var bleu := Color(0.45, 0.7, 1.0)
@export var rouge := Color(1.0, 0.5, 0.45)
@export var police: Font
@export_multiline var accueil := "Woinux GNU/Linux — terminal de la cabane.\nTape « aide » pour voir les commandes, « exit » pour quitter."
@export_multiline var texte_aide := "Commandes : ls (voir les fichiers ; ls -a montre les fichiers cachés), cd (changer de dossier ; cd .. pour remonter), pwd (où suis-je ?), cat (lire un fichier), echo (répéter un texte), man (le manuel d'une commande), whoami (qui suis-je ?), clear (effacer l'écran), exit (quitter)."

var dossier := ""
var _historique: PackedStringArray = []
var _position := 0
var _bloquees_avant := false


func _ready() -> void:
	visible = false
	var e := find_child("Saisie") as LineEdit
	if e:
		e.text_submitted.connect(_valider)
		e.gui_input.connect(_touche_saisie)
	var f := find_child("Fermer") as Button
	if f:
		f.pressed.connect(fermer)
	var s := find_child("Sortie") as RichTextLabel
	if police == null:
		var p := SystemFont.new()
		p.font_names = PackedStringArray([&"DejaVu Sans Mono", &"Liberation Mono", &"monospace"])
		police = p
	if s:
		s.add_theme_font_override(&"normal_font", police)
	if e:
		e.add_theme_font_override(&"font", police)
	var inv := find_child("Invite") as Label
	if inv:
		inv.add_theme_font_override(&"font", police)


func ouvrir() -> void:
	var m := get_node_or_null(main)
	visible = true
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	if dossier == "" and systeme:
		dossier = systeme.dossier_depart
	var s := find_child("Sortie") as RichTextLabel
	if s and s.get_parsed_text().strip_edges() == "":
		_ecrire(tr(accueil))
	_maj_invite()
	var e := find_child("Saisie") as LineEdit
	if e:
		e.grab_focus.call_deferred()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func invite() -> String:
	if systeme == null:
		return "$ "
	var d := dossier
	if d == systeme.dossier_depart:
		d = "~"
	elif d.begins_with(systeme.dossier_depart + "/"):
		d = "~" + d.substr(systeme.dossier_depart.length())
	return "%s@%s:%s$ " % [systeme.utilisateur, systeme.machine, d]


func _maj_invite() -> void:
	var inv := find_child("Invite") as Label
	if inv:
		inv.text = invite()


func _valider(ligne: String) -> void:
	var e := find_child("Saisie") as LineEdit
	if e:
		e.clear()
	executer(ligne)


func _touche_saisie(ev: InputEvent) -> void:
	if not (ev is InputEventKey and ev.pressed):
		return
	var e := find_child("Saisie") as LineEdit
	if ev.keycode == KEY_UP and not _historique.is_empty():
		_position = maxi(0, _position - 1)
		e.text = _historique[_position]
		e.caret_column = e.text.length()
		e.accept_event()
	elif ev.keycode == KEY_DOWN and not _historique.is_empty():
		_position = mini(_historique.size(), _position + 1)
		e.text = _historique[_position] if _position < _historique.size() else ""
		e.caret_column = e.text.length()
		e.accept_event()
	elif ev.keycode == KEY_ESCAPE:
		fermer()
		e.accept_event()


func _ecrire(texte: String, couleur := Color.TRANSPARENT) -> void:
	var s := find_child("Sortie") as RichTextLabel
	if s == null:
		return
	if couleur.a > 0.0:
		s.push_color(couleur)
	s.add_text(texte + "\n")
	if couleur.a > 0.0:
		s.pop()


## Execute une ligne de commande ; renvoie la sortie (aussi ecrite a l'ecran).
func executer(ligne: String) -> String:
	ligne = ligne.strip_edges()
	_ecrire(invite() + ligne, vert)
	if ligne == "":
		return ""
	_historique.append(ligne)
	_position = _historique.size()
	var mots := ligne.split(" ", false)
	var cmd := mots[0]
	var args := mots.slice(1)
	var options := PackedStringArray()
	var noms := PackedStringArray()
	for a in args:
		if a.begins_with("-") and a.length() > 1:
			options.append(a)
		else:
			noms.append(a)
	var sortie := ""
	var erreur := ""
	var reussie := true
	match cmd:
		"aide", "help":
			sortie = tr(texte_aide)
			reussie = false
		"pwd":
			sortie = dossier
		"whoami":
			sortie = systeme.utilisateur
		"echo":
			sortie = " ".join(args)
		"clear":
			(find_child("Sortie") as RichTextLabel).clear()
		"exit", "quitter", "logout":
			fermer()
			return ""
		"ls":
			var cible := systeme.resoudre(dossier, noms[0]) if not noms.is_empty() else dossier
			if systeme.est_fichier(cible):
				sortie = cible.get_file()
			elif not systeme.est_dossier(cible):
				erreur = tr("ls : impossible d'accéder à « %s » : aucun fichier ou dossier de ce nom") % (noms[0] if not noms.is_empty() else cible)
			else:
				var tous := "-a" in options or "-la" in options or "-al" in options
				var l := PackedStringArray([".", ".."]) if tous else PackedStringArray()
				for n in systeme.contenu(cible):
					if tous or not n.begins_with("."):
						l.append(n)
				sortie = "  ".join(l)
		"cd":
			var cible := systeme.resoudre(dossier, noms[0] if not noms.is_empty() else "~")
			if systeme.est_dossier(cible):
				dossier = cible
			elif systeme.est_fichier(cible):
				erreur = tr("cd : « %s » n'est pas un dossier") % noms[0]
			else:
				erreur = tr("cd : « %s » : aucun fichier ou dossier de ce nom") % noms[0]
		"cat":
			if noms.is_empty():
				erreur = tr("cat : quel fichier ? Exemple : cat lettre.txt")
			for n in noms:
				var c := systeme.resoudre(dossier, n)
				if systeme.est_fichier(c):
					sortie += ("\n" if sortie != "" else "") + tr(systeme.fichiers[c])
					_tresor(c)
				elif systeme.est_dossier(c):
					erreur = tr("cat : « %s » est un dossier") % n
				else:
					erreur = tr("cat : « %s » : aucun fichier ou dossier de ce nom") % n
		"man":
			var carte := _carte(noms[0]) if not noms.is_empty() else null
			if noms.is_empty():
				erreur = tr("man : quelle commande ? Exemple : man ls")
			elif carte:
				sortie = "%s\n%s" % [tr(carte.texte), tr(carte.detail)]
			else:
				erreur = tr("man : pas de manuel pour « %s »") % noms[0]
		"rm", "mv", "cp", "mkdir", "chmod", "touch":
			erreur = tr("%s : ce vieil ordinateur est en lecture seule. Pour essayer cette commande, il faudra un vrai Linux !") % cmd
		"sudo":
			erreur = tr("sudo : Woinux n'est pas administrateur de cette machine. Et c'est très bien comme ça !")
		_:
			erreur = tr("%s : commande introuvable. Tape « aide » pour la liste.") % cmd
	if sortie != "":
		_ecrire(sortie, bleu if cmd == "ls" else Color.TRANSPARENT)
	if erreur != "":
		_ecrire(erreur, rouge)
	elif reussie:
		_decouvrir(cmd)
	_maj_invite()
	return erreur if erreur != "" else sortie


func _carte(cmd: String) -> CarteInfo:
	var col := get_node_or_null(collection)
	if col == null:
		return null
	var c: CarteInfo = col.par_id(cmd)
	return c if c and c.serie == "commandes" else null


## La premiere fois qu'une commande marche, Woinux gagne sa carte.
func _decouvrir(cmd: String) -> void:
	var c := _carte(cmd)
	var col := get_node_or_null(collection)
	if c and col and not col.possede(c):
		col.donner(c)


func _tresor(chemin: String) -> void:
	var r: String = systeme.recompenses.get(chemin, "")
	var p := get_tree().root.get_node("Partie")
	var cle := "terminal:" + chemin
	if r == "" or p.ramasses.has(cle):
		return
	var morceaux := r.split(":")
	var nombre := int(morceaux[1]) if morceaux.size() > 1 else 1
	p.ramasser(null, morceaux[0], nombre)
	p.ramasses.append(cle)
	p.annoncer(tr("Trésor du terminal : %s !") % p.nom(morceaux[0], nombre))
