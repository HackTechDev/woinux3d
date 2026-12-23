#!/bin/sh
# Exporte le jeu Godot pour Linux (x86_64) : un seul exécutable, données incluses.
#
#   GODOT=/chemin/vers/godot scripts/exporter_linux.sh [dossier de sortie] [--debug]
#
# Sortie par défaut : export/linux/woinux-<version>-<AAAA-MM-JJ>.x86_64 (dossier ignoré par git),
# avec la version du projet (application/config/version dans godot/project.godot, ou la variable
# VERSION) et la date du build. Le préréglage
# « Linux » est dans godot/export_presets.cfg (Projet > Exporter dans l'éditeur).
# Il faut les modèles d'export de la même version de Godot (Éditeur > Gérer les modèles d'export).
set -eu
GODOT=${GODOT:-godot}
racine=$(cd "$(dirname "$0")/.." && pwd)
sortie=$racine/export/linux
mode=--export-release
for a in "$@"; do
	case $a in
		--debug) mode=--export-debug ;;
		*) sortie=$(mkdir -p "$a" && cd "$a" && pwd) ;;
	esac
done
mkdir -p "$sortie"
version=${VERSION:-$(sed -n 's/^config\/version="\(.*\)"$/\1/p' "$racine/godot/project.godot")}
fichier=woinux-${version:-0.0.0}-$(date +%Y-%m-%d).x86_64
# importe d'abord ce qui ne l'est pas encore (nouvelles ressources)
timeout 300 "$GODOT" --headless --path "$racine/godot" --import >/dev/null 2>&1 || true
journal=$sortie/export.log
if ! timeout 600 "$GODOT" --headless --path "$racine/godot" $mode "Linux" "$sortie/$fichier" >"$journal" 2>&1; then
	grep -E "ERROR|error" "$journal" | tail -20
	echo "Échec de l'export (journal complet : $journal)" >&2
	exit 1
fi
grep -E "^(ERROR|WARNING)" "$journal" | sort -u | head -20 || true
chmod +x "$sortie/$fichier"
echo "Jeu exporté : $sortie/$fichier"
