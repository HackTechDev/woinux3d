class_name SystemeFichiers
extends Resource
## Systeme de fichiers imaginaire du terminal de la cabane (jeu/terminal.gd). Chaque fichier est un
## chemin complet et son contenu ; les dossiers se deduisent des chemins (un chemin qui finit par
## « / » est un dossier vide). Un nom qui commence par un point est cache (ls -a pour le voir).

@export var machine := "cabane"
@export var utilisateur := "woinux"
@export var dossier_depart := "/home/woinux"
@export var fichiers: Dictionary[String, String] = {}
## Recompense quand on lit un fichier pour la premiere fois : « sorte:nombre » (gland, chataigne,
## truffe), une seule fois par partie.
@export var recompenses: Dictionary[String, String] = {}


func est_fichier(chemin: String) -> bool:
	return fichiers.has(chemin) and not chemin.ends_with("/")


func est_dossier(chemin: String) -> bool:
	if chemin == "/":
		return true
	var d := chemin.trim_suffix("/") + "/"
	for k in fichiers:
		if k.begins_with(d):
			return true
	return false


## Noms directement dans un dossier (les dossiers finissent par « / »), tries.
func contenu(dossier: String) -> PackedStringArray:
	var d := "/" if dossier == "/" else dossier.trim_suffix("/") + "/"
	var noms := {}
	for k in fichiers:
		if k.begins_with(d) and k.length() > d.length():
			var reste := k.substr(d.length())
			var i := reste.find("/")
			if i >= 0:
				noms[reste.substr(0, i + 1)] = true
			else:
				noms[reste] = true
	var l := PackedStringArray(noms.keys())
	l.sort()
	return l


## Chemin absolu et simplifie (gere ~, . et ..).
func resoudre(depuis: String, chemin: String) -> String:
	var maison := dossier_depart
	var p := chemin
	if p == "" or p == "~":
		return maison
	if p.begins_with("~/"):
		p = maison + p.substr(1)
	elif not p.begins_with("/"):
		p = depuis.trim_suffix("/") + "/" + p
	var parts: Array[String] = []
	for morceau in p.split("/", false):
		if morceau == ".":
			continue
		if morceau == "..":
			if not parts.is_empty():
				parts.pop_back()
		else:
			parts.append(morceau)
	return "/" + "/".join(parts)
