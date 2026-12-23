extends Node
## Reglages du joueur, appliques au lancement et enregistres dans « fichier » :
## volume general, qualite graphique, sensibilite de la camera et plein ecran.
## Le panneau Reglages du menu les modifie ; les valeurs ci-dessous sont celles d'une premiere partie.

signal change

@export var fichier := "user://reglages.cfg"
@export_range(0.0, 1.0, 0.05) var volume := 0.8
## Volume des bruits de la foret (bus Ambiance), par rapport au volume general.
@export_range(0.0, 1.0, 0.05) var ambiance := 1.0
## Volume de la musique (bus Musique : promenade et Spectacle), par rapport au volume general.
@export_range(0.0, 1.0, 0.05) var musique := 1.0
## Qualite de l'image ; a la premiere partie, Moyenne sur un processeur graphique integre et
## dans la version web (le navigateur ne dit pas quelle carte graphique il utilise).
@export_enum("Basse", "Moyenne", "Haute") var qualite := 2
@export_enum("Basse", "Moyenne", "Haute") var qualite_integre := 1
@export_enum("Basse", "Moyenne", "Haute") var qualite_web := 1
@export_range(0.25, 3.0, 0.05) var sensibilite := 1.0
@export var plein_ecran := false
## Langue : Automatique (celle du systeme), Francais ou English (traductions/*.po).
@export_enum("Automatique", "Français", "English") var langue := 0
## Code de chaque langue choisie (la premiere : automatique).
@export var codes_langues := PackedStringArray(["", "fr", "en"])
@export_group("Accessibilite")
## Taille du texte et des menus : Normale, Grande, Tres grande (facteurs ci-dessous).
@export_enum("Normale", "Grande", "Très grande") var taille_texte := 0
@export var facteurs_texte := PackedFloat32Array([1.0, 1.2, 1.4])
@export var sous_titres := false
@export var daltoniens := false
@export var noeud_sous_titres: NodePath = ^"../Interface/SousTitres"
@export var rythme: NodePath = ^"../Interface/Rythme"

@export_group("Qualite")
## Par niveau de qualite (Basse, Moyenne, Haute) : anticrenelage (0 sans, 1 2x, 2 4x)...
@export var msaa := PackedInt32Array([0, 0, 1])
## ... echelle du rendu 3D...
@export var echelle := PackedFloat32Array([0.7, 0.85, 1.0])
## ... part des touffes d'herbe et des fleurs dessinees...
@export var densite_herbe := PackedFloat32Array([0.35, 0.7, 1.0])
## ... ombres et halo lumineux.
@export var ombres := [false, true, true]
## ... decoupage de l'ombre du soleil (2 ou 4 cascades : 4 plus net de pres, plus couteux)...
@export var cascades := PackedInt32Array([2, 2, 4])
@export var halo := [false, false, true]
## ... ombres des lumieres ponctuelles (feu de camp, lanternes) : couteuses, surtout en rendu
## Compatibilite (version web), ou chacune redessine plusieurs fois tout ce qui l'entoure.
@export var ombres_ponctuelles := [false, false, true]
@export var lumieres_ombre: Array[NodePath] = [^"../Cle", ^"../Lune"]
@export var vegetation: Array[NodePath] = [^"../Clairiere/Herbe", ^"../Clairiere/Fleurs"]
@export var environnement: NodePath = ^"../WorldEnvironment"
## Le ciel allume et eteint l'ombre du soleil selon l'heure : il garde le reglage.
@export var ciel: NodePath = ^"../Ciel"
@export var main: NodePath = ^".."

const NOMS_QUALITE := ["Basse", "Moyenne", "Haute"]
var _instances := {}  # nombre d'origine des touffes de chaque MultiMesh
var _ombres_ponctuelles := {}  # lumiere ponctuelle -> ombre d'origine
## Qualite choisie dans le menu (sinon, sur le web, qualite_web s'applique meme si d'autres
## reglages ont ete enregistres avec l'ancienne qualite par defaut).
var qualite_choisie := false


## Touches changees dans le menu : action -> code de touche (les autres gardent celles des
## Controles du projet).
var touches := {}


func _ready() -> void:
	charger()
	appliquer_touches()
	appliquer.call_deferred()


## Version web, ou bureau lance avec « -- --web » pour l'essayer avec les memes reglages.
func web() -> bool:
	return OS.has_feature("web") or OS.get_cmdline_user_args().has("--web")


func charger() -> void:
	var c := ConfigFile.new()
	if c.load(fichier) != OK:
		if web():
			qualite = qualite_web
		elif RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU:
			qualite = qualite_integre
		return
	volume = c.get_value("son", "volume", volume)
	ambiance = c.get_value("son", "ambiance", ambiance)
	musique = c.get_value("son", "musique", musique)
	qualite = c.get_value("image", "qualite", qualite)
	qualite_choisie = c.get_value("image", "qualite_choisie", false)
	if web() and not qualite_choisie:
		qualite = qualite_web
	plein_ecran = c.get_value("image", "plein_ecran", plein_ecran)
	sensibilite = c.get_value("camera", "sensibilite", sensibilite)
	taille_texte = c.get_value("accessibilite", "taille_texte", taille_texte)
	langue = c.get_value("interface", "langue", langue)
	sous_titres = c.get_value("accessibilite", "sous_titres", sous_titres)
	daltoniens = c.get_value("accessibilite", "daltoniens", daltoniens)
	touches = {}
	if c.has_section("touches"):
		for a in c.get_section_keys("touches"):
			touches[a] = c.get_value("touches", a)


func enregistrer() -> void:
	var c := ConfigFile.new()
	c.set_value("son", "volume", volume)
	c.set_value("son", "ambiance", ambiance)
	c.set_value("son", "musique", musique)
	c.set_value("image", "qualite", qualite)
	c.set_value("image", "qualite_choisie", qualite_choisie)
	c.set_value("image", "plein_ecran", plein_ecran)
	c.set_value("camera", "sensibilite", sensibilite)
	c.set_value("accessibilite", "taille_texte", taille_texte)
	c.set_value("interface", "langue", langue)
	c.set_value("accessibilite", "sous_titres", sous_titres)
	c.set_value("accessibilite", "daltoniens", daltoniens)
	for a in touches:
		c.set_value("touches", a, touches[a])
	c.save(fichier)


## Donne la touche « code » a l'action : elle remplace ses touches de clavier (souris et manette
## restent). L'action qui avait deja cette touche la perd.
func changer_touche(action: String, code: Key) -> void:
	for a in touches.keys():
		if touches[a] == code and a != action:
			touches.erase(a)
	for a in InputMap.get_actions():
		if a != action and not String(a).begins_with("ui_"):
			for e in InputMap.action_get_events(a):
				if e is InputEventKey and _code(e) == code:
					InputMap.action_erase_event(a, e)
	touches[action] = code
	appliquer_touches()
	enregistrer()


## Remet les touches des Controles du projet.
func retablir_touches() -> void:
	touches = {}
	InputMap.load_from_project_settings()
	enregistrer()
	_touches_changees()


func appliquer_touches() -> void:
	for a in touches:
		if not InputMap.has_action(a):
			continue
		for e in InputMap.action_get_events(a):
			if e is InputEventKey:
				InputMap.action_erase_event(a, e)
		var k := InputEventKey.new()
		k.keycode = touches[a]
		InputMap.action_add_event(a, k)
	_touches_changees()


func _touches_changees() -> void:
	var m := get_node_or_null(main)
	if m and m.get("aide_automatique") and m.has_method("_aide") and m.get("aide"):
		m.aide.text = m._aide()


static func _code(e: InputEventKey) -> Key:
	return e.keycode if e.keycode != KEY_NONE else e.physical_keycode


## Langue choisie, ou celle du systeme si elle est traduite (sinon le francais, langue du jeu).
func _appliquer_langue() -> void:
	var code := codes_langues[clampi(langue, 0, codes_langues.size() - 1)]
	if code == "":
		code = OS.get_locale_language()
		if not code in TranslationServer.get_loaded_locales():
			code = "fr"
	if TranslationServer.get_locale() != code:
		TranslationServer.set_locale(code)


## Change un reglage (langue, volume, musique, ambiance, qualite, sensibilite, plein_ecran, taille_texte, sous_titres,
## daltoniens), l'applique et l'enregistre.
func regler(cle: String, valeur: Variant) -> void:
	set(cle, valeur)
	if cle == "qualite":
		qualite_choisie = true
	appliquer()
	enregistrer()


func _volume_bus(nom: String, v: float) -> void:
	var b := AudioServer.get_bus_index(nom)
	if b >= 0:
		AudioServer.set_bus_volume_db(b, linear_to_db(maxf(v, 0.0001)))
		AudioServer.set_bus_mute(b, v <= 0.0)


func appliquer() -> void:
	_appliquer_langue()
	get_window().content_scale_factor = facteurs_texte[clampi(taille_texte, 0, facteurs_texte.size() - 1)]
	var st := get_node_or_null(noeud_sous_titres)
	if st and "actifs" in st:
		st.actifs = sous_titres
	var ry := get_node_or_null(rythme)
	if ry and "daltoniens" in ry:
		ry.daltoniens = daltoniens
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(bus, volume <= 0.0)
	_volume_bus("Ambiance", ambiance)
	_volume_bus("Musique", musique)
	var m := get_node_or_null(main)
	if m and "sensibilite" in m:
		m.sensibilite = sensibilite
	var q := clampi(qualite, 0, 2)
	var vp := get_viewport()
	vp.msaa_3d = msaa[q] as Viewport.MSAA
	vp.scaling_3d_scale = echelle[q]
	for l in lumieres_ombre:
		var n := get_node_or_null(l) as Light3D
		if n:
			n.shadow_enabled = ombres[q]
			if n is DirectionalLight3D:
				n.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if cascades[q] >= 4 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	var racine := get_node_or_null(main)
	if racine:
		for l in racine.find_children("*", "Light3D", true, false):
			if l is OmniLight3D or l is SpotLight3D:
				if not _ombres_ponctuelles.has(l):
					_ombres_ponctuelles[l] = l.shadow_enabled
				l.shadow_enabled = _ombres_ponctuelles[l] and ombres_ponctuelles[q]
	var c := get_node_or_null(ciel)
	if c and "ombres" in c:
		c.ombres = ombres[q]
	var e := get_node_or_null(environnement) as WorldEnvironment
	if e and e.environment:
		e.environment.glow_enabled = halo[q]
	for v in vegetation:
		var mm := get_node_or_null(v) as MultiMeshInstance3D
		if mm and mm.multimesh:
			if not _instances.has(mm):
				_instances[mm] = mm.multimesh.instance_count
			mm.multimesh.visible_instance_count = int(_instances[mm] * densite_herbe[q])
	if not Engine.is_editor_hint() and DisplayServer.get_name() != "headless":
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if plein_ecran else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != mode:
			DisplayServer.window_set_mode(mode)
	change.emit()
