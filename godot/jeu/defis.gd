extends Node
## Defis du jour : chaque jour de jeu, « par_jour » petits defis tires des ressources Defi du
## « dossier » (jeu/defi.gd), toujours les memes pour un jour donne. Chacun rapporte sa recompense
## une fois reussi, et les reussir tous ajoute un bonus. L'avancee se lit dans Partie (compteurs,
## poissons, carnet...) depuis le debut du jour ; elle est gardee dans la sauvegarde (Partie.defis).

@export_dir var dossier := "res://jeu/defis"
@export var par_jour := 3
@export var bonus := "truffe"
@export var bonus_nombre := 1
@export var affichage: NodePath = ^"../Interface/Defis"
@export var fouille: NodePath = ^"../Fouille"
@export var titre := "Défis du jour"
@export var texte_nouveaux := "Nouveaux défis du jour ! (en haut à gauche)"
@export var texte_reussi := "Défi réussi : %s ! +%d %s"
@export var texte_tous := "Tous les défis du jour sont réussis ! Bonus : +%d %s"

var _t := 0.0


func _ready() -> void:
	var f := get_node_or_null(fouille)
	if f and f.has_signal("fouille_finie"):
		f.fouille_finie.connect(func(trouve): if trouve: _partie().compter("deterrer"))


func _partie() -> Node:
	return get_tree().root.get_node("Partie")


func tous() -> Array[Defi]:
	var l: Array[Defi] = []
	if dossier == "":
		return l
	var noms := Array(ResourceLoader.list_directory(dossier))
	noms.sort()
	for f in noms:
		var d := load(dossier.path_join(f)) as Defi
		if d:
			l.append(d)
	return l


func du_jour() -> Array[Defi]:
	var p := _partie()
	var l: Array[Defi] = []
	var par_id := {}
	for d in tous():
		par_id[_id(d)] = d
	for id in p.defis.get("ids", []):
		if par_id.has(id):
			l.append(par_id[id])
	return l


func _id(d: Defi) -> String:
	return d.resource_path.get_file().get_basename()


## Valeur actuelle de ce que mesure le defi.
func valeur(d: Defi) -> int:
	var p := _partie()
	match d.quoi:
		"ramasser":
			return int(p.compteurs.get(d.cible, 0))
		"pecher":
			if d.cible == "":
				var n := 0
				for k in p.poissons:
					n += int(p.poissons[k])
				return n
			return int(p.poissons.get(d.cible, 0))
		"photographier":
			return p.carnet.size()
		"planter":
			return p.plantations.size()
		"deterrer":
			return int(p.compteurs.get("deterrer", 0))
		"lucioles":
			return int(p.lucioles)
	return 0


func avancee(d: Defi) -> int:
	var depart: Dictionary = _partie().defis.get("depart", {})
	return clampi(valeur(d) - int(depart.get(_id(d), valeur(d))), 0, d.nombre)


## Tire les defis du jour j (toujours les memes pour un jour donne).
func tirer(j: int) -> void:
	var p := _partie()
	var l := tous()
	var ids: Array = []
	var depart := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = j * 7919 + 13
	var melange := l.duplicate()
	for i in range(melange.size() - 1, 0, -1):  # melange de Fisher-Yates, reproductible
		var k := rng.randi_range(0, i)
		var x = melange[i]
		melange[i] = melange[k]
		melange[k] = x
	for d in melange.slice(0, mini(par_jour, melange.size())):
		ids.append(_id(d))
		depart[_id(d)] = valeur(d)
	p.defis = {"jour": j, "ids": ids, "depart": depart, "faits": [], "bonus": false}
	p.change.emit()
	p.annoncer(tr(texte_nouveaux))


func _process(delta: float) -> void:
	_t += delta
	if _t < 0.5:
		return
	_t = 0.0
	var p := _partie()
	var j := maxi(int(p.jour), 0)
	if int(p.defis.get("jour", -99)) != j:
		tirer(j)
	var faits: Array = p.defis.get("faits", [])
	var liste := du_jour()
	for d in liste:
		if not faits.has(_id(d)) and avancee(d) >= d.nombre:
			faits.append(_id(d))
			p.panier[d.recompense] = p.panier.get(d.recompense, 0) + d.recompense_nombre
			p.change.emit()
			p.annoncer(tr(texte_reussi) % [tr(d.texte), d.recompense_nombre, p.nom(d.recompense, d.recompense_nombre)])
	p.defis["faits"] = faits
	if liste.size() > 0 and faits.size() >= liste.size() and not p.defis.get("bonus", false):
		p.defis["bonus"] = true
		p.panier[bonus] = p.panier.get(bonus, 0) + bonus_nombre
		p.change.emit()
		p.annoncer(tr(texte_tous) % [bonus_nombre, p.nom(bonus, bonus_nombre)])
	_afficher(liste, faits)


func _afficher(liste: Array[Defi], faits: Array) -> void:
	var l := get_node_or_null(affichage) as Label
	if l == null:
		return
	var lignes: PackedStringArray = [tr(titre)]
	for d in liste:
		var ok := faits.has(_id(d))
		lignes.append("%s %s (%d/%d)" % ["✓" if ok else "○", tr(d.texte), avancee(d) if not ok else d.nombre, d.nombre])
	l.text = "\n".join(lignes)
