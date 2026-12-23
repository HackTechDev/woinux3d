extends Evenement
## Install party (l'ete, au village) : les habitants apportent leurs vieux ordinateurs (enfants
## jeu/vieil_ordinateur.gd). Avec E, Woinux branche les cables et remet les etapes d'installation
## de Linux dans l'ordre (interface/install_party.tscn) ; la machine reprend vie. Remis a zero
## chaque annee.

@export var menu: NodePath = ^"../../Interface/InstallParty"
@export var glands := 3
@export var merci := "Un ordinateur revit grâce à Linux ! +%d glands"
@export var titre_fin := "Install party"
@export_multiline var texte_fin := "Les trois vieux ordinateurs du village fonctionnent de nouveau, avec Linux. Un système libre et léger redonne vie à des machines qu'on aurait jetées : moins de déchets, et des ordinateurs pour tout le monde."


func machines() -> Array[Node]:
	var l: Array[Node] = []
	for c in get_children():
		if c.has_method("reparee"):
			l.append(c)
	return l


func reparee(m: Node) -> bool:
	return etat().get(String(m.name), false)


func installer(m: Node) -> void:
	if reparee(m):
		Partie.annoncer(tr("L'ordinateur de %s tourne sous Linux.") % m.proprietaire)
		return
	var u := get_node_or_null(menu)
	if u and u.has_method("ouvrir"):
		u.ouvrir(m, _fini)


func _fini(m: Node) -> void:
	var e := etat()
	e[String(m.name)] = true
	Partie.panier["gland"] = Partie.panier.get("gland", 0) + glands
	Partie.change.emit()
	Partie.annoncer(tr(merci) % glands)
	m.allumer(true)
	if machines().all(func(x): return reparee(x)):
		Partie.decouvrir("install_party", tr(titre_fin), tr(texte_fin))


func _change(a: bool) -> void:
	if not a:
		return
	for m in machines():
		m.allumer(reparee(m))
