#!/bin/sh
# Lance les tests automatiques du jeu Godot (godot/tests/test_*.gd), sans fenêtre.
#
#   GODOT=/chemin/vers/godot scripts/tester.sh [test_deplacement ...]
#
# Chaque test charge la scène principale, joue quelques secondes et vérifie un comportement ;
# il échoue aussi si Godot signale une erreur de script. Les tests écrivent leurs sauvegardes dans
# un dossier temporaire (XDG_DATA_HOME), jamais dans celles du joueur. Code de sortie : 0 si tout
# est réussi. GitHub Actions les lance à chaque envoi (.github/workflows/tests.yml).
set -u
GODOT=${GODOT:-godot}
racine=$(cd "$(dirname "$0")/.." && pwd)
donnees=$(mktemp -d)
trap 'rm -rf "$donnees"' EXIT
export XDG_DATA_HOME=$donnees
# importe d'abord les ressources (dossier .godot absent sur une copie neuve)
timeout 600 "$GODOT" --headless --path "$racine/godot" --import >/dev/null 2>&1 || true
if [ $# -gt 0 ]; then tests=$*; else tests=$(cd "$racine/godot/tests" && ls test_*.gd | sed 's/\.gd$//'); fi
echecs=0
for t in $tests; do
	journal=$donnees/$t.log
	timeout 300 "$GODOT" --headless --fixed-fps 60 --path "$racine/godot" -s "res://tests/$t.gd" >"$journal" 2>&1
	code=$?
	grep -E "^  (ok|ÉCHEC)" "$journal"
	if [ $code -ne 0 ] || grep -q "SCRIPT ERROR" "$journal"; then
		grep -E -A2 "SCRIPT ERROR" "$journal" | head -20
		echo "✗ $t (code $code)"
		echecs=$((echecs + 1))
	else
		echo "✓ $t"
	fi
	rm -rf "$donnees/godot"  # chaque test part d'une partie neuve
done
[ $echecs -eq 0 ] && echo "Tous les tests sont réussis." || echo "$echecs test(s) en échec."
exit $echecs
