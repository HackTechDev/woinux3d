#!/bin/sh
# Woinux de Blender jusqu'a Godot, en une commande, sans perdre les retouches faites dans l'editeur :
#   1. scripts/godot.py exporte godot/woinux.glb (squelette, animations, tenues) ;
#   2. Godot importe le .glb ;
#   3. godot/outils/importer_woinux.gd le convertit en godot/personnage/, en gardant les
#      animations, matieres et maillages retouches et la scene personnage/woinux.tscn.
#
#   scripts/vers_godot.sh            # garde les retouches
#   scripts/vers_godot.sh --forcer   # refait tout depuis Blender
#
# Blender et Godot sont pris dans $BLENDER et $GODOT, sinon cherches sous ces noms dans le PATH.
# Fermez l'editeur Godot avant, ou rechargez le projet apres.
set -e
cd "$(dirname "$0")/.."
BLENDER=${BLENDER:-blender}
GODOT=${GODOT:-godot}
for p in "$BLENDER" "$GODOT"; do
	command -v "$p" >/dev/null 2>&1 || { echo "Introuvable : $p (reglez BLENDER et GODOT)" >&2; exit 1; }
done
echo "== Blender : export de godot/woinux.glb"
"$BLENDER" -b --factory-startup --python-exit-code 1 --python scripts/godot.py
echo "== Godot : import"
# Godot reste parfois bloque en quittant apres un import reussi : on le limite dans le temps
timeout 300 "$GODOT" --headless --path godot --import || [ $? -eq 124 ]
echo "== Godot : conversion en scene (personnage/)"
timeout 300 "$GODOT" --headless --path godot -s outils/importer_woinux.gd -- "$@" || [ $? -eq 124 ]
