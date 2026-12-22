#!/bin/sh
# Exporte le jeu Godot pour le web (HTML5, WebAssembly, rendu Compatibilité / WebGL 2).
#
#   GODOT=/chemin/vers/godot scripts/exporter_web.sh [dossier de sortie] [--debug] [--servir [port]]
#
# Sortie par défaut : export/web/index.html (dossier ignoré par git). La version sans fils
# d'exécution (threads) est utilisée : elle marche sur n'importe quel hébergement statique, sans
# en-têtes COOP/COEP. --servir lance ensuite un petit serveur local (python3) sur le port 8060 :
# ouvrir http://localhost:8060/ dans le navigateur (un fichier ouvert directement ne marche pas).
# Le préréglage « Web » est dans godot/export_presets.cfg.
set -eu
GODOT=${GODOT:-godot}
racine=$(cd "$(dirname "$0")/.." && pwd)
sortie=$racine/export/web
mode=--export-release
servir=
port=8060
attend_port=
for a in "$@"; do
	if [ -n "$attend_port" ]; then
		attend_port=
		case $a in
			''|*[!0-9]*) ;;
			*) port=$a; continue ;;
		esac
	fi
	case $a in
		--debug) mode=--export-debug ;;
		--servir) servir=1; attend_port=1 ;;
		*) sortie=$(mkdir -p "$a" && cd "$a" && pwd) ;;
	esac
done
mkdir -p "$sortie"
timeout 300 "$GODOT" --headless --path "$racine/godot" --import >/dev/null 2>&1 || true
journal=$sortie/export.log
if ! timeout 600 "$GODOT" --headless --path "$racine/godot" $mode "Web" "$sortie/index.html" >"$journal" 2>&1; then
	grep -E "ERROR|error" "$journal" | tail -20
	echo "Échec de l'export (journal complet : $journal)" >&2
	exit 1
fi
grep -E "^(ERROR|WARNING)" "$journal" | sort -u | head -20 || true
echo "Jeu exporté : $sortie/index.html"
if [ -n "$servir" ]; then
	echo "Serveur : http://localhost:$port/ (Ctrl+C pour arrêter)"
	cd "$sortie" && exec python3 -m http.server "$port" --bind 127.0.0.1
fi
