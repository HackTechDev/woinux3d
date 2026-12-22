extends Evenement
## Chasse aux oeufs du printemps : des oeufs peints (enfants Oeuf) sont caches dans la foret.
## Tous trouves : Woinux gagne « recompense ». Les oeufs reviennent chaque printemps.

## Ce que rapporte la chasse finie (gland, chataigne, truffe -> nombre).
@export var recompense := {"gland": 10, "truffe": 2}


func oeufs() -> Array[Oeuf]:
	var o: Array[Oeuf] = []
	for c in get_children():
		if c is Oeuf:
			o.append(c)
	return o


func trouves() -> Array:
	return etat().get("trouves", [])


func _change(a: bool) -> void:
	if not a:
		return
	for o in oeufs():
		o.visible = not o.name in trouves()


func trouver(o: Oeuf) -> void:
	if not actif or o.name in trouves():
		return
	var t := trouves()
	t.append(String(o.name))
	etat()["trouves"] = t
	var tw := o.create_tween()
	tw.tween_property(o, "position:y", o.position.y + 0.6, 0.35)
	tw.parallel().tween_property(o, "scale", Vector3.ONE * 0.01, 0.35)
	tw.tween_callback(func(): o.visible = false; o.scale = Vector3.ONE; o.position.y -= 0.6)
	var n := oeufs().size()
	if t.size() < n:
		Partie.annoncer(tr("Un œuf peint ! (%d/%d)") % [t.size(), n])
		return
	for k in recompense:
		Partie.panier[k] = Partie.panier.get(k, 0) + int(recompense[k])
	Partie.change.emit()
	Partie.annoncer(tr("Tous les œufs trouvés ! Joyeux printemps, Woinux !"))
