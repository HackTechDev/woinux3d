class_name Defi
extends Resource
## Un petit defi du jour (jeu/defis.gd) : faire « nombre » fois « quoi », pour une recompense.
## Ajouter un defi = creer un .tres de ce type dans jeu/defis/.

@export var texte := ""
## ramasser : objets ramasses (cible : gland, chataigne, truffe) ; pecher : poissons (cible :
## espece, vide : n'importe laquelle) ; photographier : nouvelles especes du carnet ; planter :
## glands plantes ; deterrer : truffes trouvees en fouillant ; lucioles : lucioles attrapees.
@export_enum("ramasser", "pecher", "photographier", "planter", "deterrer", "lucioles") var quoi := "ramasser"
@export var cible := ""
@export var nombre := 1
@export_enum("gland", "chataigne", "truffe") var recompense := "gland"
@export var recompense_nombre := 2
