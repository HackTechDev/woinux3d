extends Control
## Panneau du sac (touche « sac ») : chaque objet du sac (jeu/sac.gd) avec ce qu'il fait ; un
## bouton le range ou le ressort. Les objets pas encore obtenus disent ou les trouver.

@export var sac: NodePath = ^"../../Joueur/Sac"
@export var main: NodePath = ^"../.."
@export var texte_ranger := "Ranger"
@export var texte_sortir := "Sortir"
@export var texte_range := "rangé dans le sac"
@export var texte_pret := "prêt"
@export var texte_manque := "pas encore : %s"

var _bloquees_avant := false


func _ready() -> void:
	visible = false
	var f := find_child("Fermer") as Button
	if f:
		f.pressed.connect(fermer)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if not visible:
		if event.is_action_pressed("sac"):
			var m := get_node_or_null(main)
			if m and (m.commandes_bloquees or not m.disponible()):
				return
			ouvrir()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("sac") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		fermer()
		get_viewport().set_input_as_handled()


func ouvrir() -> void:
	var m := get_node_or_null(main)
	visible = true
	if m:
		_bloquees_avant = m.commandes_bloquees
		m.commandes_bloquees = true
	remplir()


func fermer() -> void:
	visible = false
	var m := get_node_or_null(main)
	if m:
		m.commandes_bloquees = _bloquees_avant


func remplir() -> void:
	var s := get_node_or_null(sac)
	var liste := find_child("Objets") as Container
	if s == null or liste == null:
		return
	for c in liste.get_children():
		liste.remove_child(c)
		c.queue_free()
	var premier: Button = null
	for o: ObjetSac in s.objets:
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 16)
		var t := Label.new()
		t.custom_minimum_size = Vector2(560, 0)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var etat: String = tr(texte_manque) % tr(o.detail) if not s.a(o) else tr(texte_range) if s.est_range(o) else tr(texte_pret)
		t.text = tr(o.nom) + " — " + etat + "\n" + tr(o.texte)
		ligne.add_child(t)
		if s.a(o):
			var b := Button.new()
			b.text = tr(texte_sortir) if s.est_range(o) else tr(texte_ranger)
			b.custom_minimum_size = Vector2(130, 0)
			b.pressed.connect(func():
				s.basculer(o)
				remplir())
			ligne.add_child(b)
			if premier == null:
				premier = b
		liste.add_child(ligne)
	var f := find_child("Fermer") as Button
	(premier if premier else f).grab_focus()
