// Materiau du decor pour le rendu Compatibilite (WebGL) : le meme que feuillage.gdshader, mais la
// nuance est un reglage du materiau et non de l'objet (voir jeu/teintes_web.gd).
shader_type spatial;

#define NUANCE_MATERIAU
#include "res://shaders/feuillage.gdshaderinc"
