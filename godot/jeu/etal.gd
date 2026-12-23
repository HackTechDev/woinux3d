extends Node3D
## Etal du troc, au village : avec E (son Interaction), Woinux ouvre le menu du troc et echange
## glands, chataignes et truffes contre les « offres » de l'etal.

@export var offres: Array[Offre] = []
## Menu du troc (interface/troc.tscn).
@export var menu: NodePath
## Titre du menu a son ouverture (vide : celui du menu).
@export var titre := ""
## Commandes du village : chaque jour, « commandes_par_jour » commandes tirees du dossier
## (ressources Commande, jeu/commande.gd), toujours les memes pour un jour donne. Les livrer
## rapporte des pieces, qui achetent les offres rares (champ « pieces » d'une offre).
@export_dir var dossier_commandes := "res://jeu/commandes"
@export var commandes_par_jour := 2
@export var texte_livree := "Commande livrée à %s : +%d %s !"


func _ready() -> void:
	var i := get_node_or_null("Interaction")
	if i:
		i.declenchee.connect(func(_j): _ouvrir())


func _ouvrir() -> void:
	var m := get_node_or_null(menu)
	if m and m.has_method("ouvrir"):
		m.ouvrir(offres, titre, self)


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func toutes() -> Array[Commande]:
	var l: Array[Commande] = []
	if dossier_commandes == "":
		return l
	var noms := Array(ResourceLoader.list_directory(dossier_commandes))
	noms.sort()
	for f in noms:
		var c := load(dossier_commandes.path_join(f)) as Commande
		if c:
			l.append(c)
	return l


func _id(c: Commande) -> String:
	return c.resource_path.get_file().get_basename()


## Les commandes du jour (tirees une fois par jour, toujours les memes pour un jour donne).
func du_jour() -> Array[Commande]:
	var p := _partie()
	var j := maxi(int(p.jour), 0)
	var l := toutes()
	if int(p.commandes.get("jour", -99)) != j:
		var rng := RandomNumberGenerator.new()
		rng.seed = j * 104729 + 7
		var m := l.duplicate()
		for i in range(m.size() - 1, 0, -1):
			var k := rng.randi_range(0, i)
			var x = m[i]
			m[i] = m[k]
			m[k] = x
		var ids: Array = []
		for c in m.slice(0, mini(commandes_par_jour, m.size())):
			ids.append(_id(c))
		p.commandes = {"jour": j, "ids": ids, "livrees": []}
	var r: Array[Commande] = []
	for c in l:
		if p.commandes["ids"].has(_id(c)):
			r.append(c)
	return r


func livree(c: Commande) -> bool:
	return _partie().commandes.get("livrees", []).has(_id(c))


func livrer(c: Commande) -> bool:
	var p := _partie()
	if livree(c) or not du_jour().has(c) or not p.payer(c.demande()):
		return false
	p.commandes["livrees"].append(_id(c))
	p.panier["piece"] = p.panier.get("piece", 0) + c.pieces
	p.compter("commande")
	p.compter("commande:" + c.habitant)
	for h in get_tree().get_nodes_in_group("habitants"):  # l'habitant servi est content
		if h.nom == c.habitant and h.has_method("gagner_amitie"):
			h.gagner_amitie(h.points_commande)
	p.change.emit()
	p.annoncer(tr(texte_livree) % [c.habitant, c.pieces, p.nom("piece", c.pieces)])
	return true
