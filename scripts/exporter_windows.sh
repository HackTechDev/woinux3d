#!/bin/sh
# Exporte le jeu Godot pour Windows (x86_64) : un seul .exe, données incluses.
#
#   GODOT=/chemin/vers/godot scripts/exporter_windows.sh [dossier de sortie] [--debug]
#
# Sortie par défaut : export/windows/woinux.exe (dossier ignoré par git). Le préréglage
# « Windows » est dans godot/export_presets.cfg (Projet > Exporter dans l'éditeur).
# Il faut les modèles d'export de la même version de Godot (Éditeur > Gérer les modèles d'export).
set -eu
GODOT=${GODOT:-godot}
racine=$(cd "$(dirname "$0")/.." && pwd)
sortie=$racine/export/windows
mode=--export-release
for a in "$@"; do
	case $a in
		--debug) mode=--export-debug ;;
		*) sortie=$(mkdir -p "$a" && cd "$a" && pwd) ;;
	esac
done
mkdir -p "$sortie"
# importe d'abord ce qui ne l'est pas encore (nouvelles ressources)
timeout 300 "$GODOT" --headless --path "$racine/godot" --import >/dev/null 2>&1 || true
journal=$sortie/export.log
if ! timeout 600 "$GODOT" --headless --path "$racine/godot" $mode "Windows" "$sortie/woinux.exe" >"$journal" 2>&1; then
	grep -E "ERROR|error" "$journal" | tail -20
	echo "Échec de l'export (journal complet : $journal)" >&2
	exit 1
fi
grep -E "^(ERROR|WARNING)" "$journal" | sort -u | head -20 || true

echo "Jeu exporté : $sortie/woinux.exe"
