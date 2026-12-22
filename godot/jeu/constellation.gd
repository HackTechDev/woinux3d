class_name Constellation
extends Resource
## Constellation du ciel etoile (jeu/ciel_etoile.gd) : ses etoiles (positions dans le ciel, de 0 a 1
## en largeur et en hauteur de l'ecran) et ses liens (paires d'indices d'etoiles) a retrouver.

@export var nom := ""
@export_multiline var fiche := ""
@export var etoiles: PackedVector2Array = []
## Paires d'indices : 0, 1, 1, 2... relie l'etoile 0 a la 1, puis la 1 a la 2.
@export var liens: PackedInt32Array = []
@export var couleur := Color(1, 0.95, 0.8)
@export_enum("gland", "chataigne", "truffe") var recompense := "truffe"
@export var recompense_nombre := 1
