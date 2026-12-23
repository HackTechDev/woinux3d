// Materiau des objets du decor (feuillage, bois, pierre) : couleur des sommets, nuancee par objet.
// Dans l'editeur, chaque objet a un parametre d'instance « nuance » (section Instance Shader Parameters
// de l'inspecteur) pour le teinter sans toucher au modele. vent fait onduler le haut de l'objet.
shader_type spatial;

#include "res://shaders/feuillage.gdshaderinc"
