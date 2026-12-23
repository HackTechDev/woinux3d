#!/usr/bin/env bash
# Génère le site web de Woinux : la page de présentation (website/source/), la version web du
# jeu (jouer/) et l'archive de la version Linux (telecharger/).
#
#   GODOT=/chemin/vers/godot website/generateWebsite.sh [dossier de sortie] [--sans-jeu] [--servir [port]]
#
# Sortie par défaut : website/public/ (ignoré par git), à copier tel quel sur n'importe quel
# hébergement statique. La page reçoit la version du jeu (application/config/version dans
# godot/project.godot, ou la variable VERSION) et la date du jour.
#   --sans-jeu       ne refait pas les exports : garde jouer/ et telecharger/ d'une génération
#                    précédente et ne met à jour que la page (rapide) ;
#   --servir [port]  sert ensuite le site sur http://localhost:8070/ (python3) : la version web
#                    du jeu ne marche pas ouverte directement depuis le disque.
# Il faut les modèles d'export de la même version de Godot (voir scripts/exporter_*.sh).
set -euo pipefail

racine=$(cd "$(dirname "$0")/.." && pwd)
source_site=$racine/website/source
sortie=$racine/website/public
sans_jeu=
servir=
port=8070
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
		--sans-jeu) sans_jeu=1 ;;
		--servir) servir=1; attend_port=1 ;;
		-h|--help) sed -n '2,15p' "$0"; exit 0 ;;
		-*) echo "Option inconnue : $a" >&2; exit 2 ;;
		*) mkdir -p "$a"; sortie=$(cd "$a" && pwd) ;;
	esac
done

version=${VERSION:-$(sed -n 's/^config\/version="\(.*\)"$/\1/p' "$racine/godot/project.godot")}
version=${version:-0.0.0}
date_build=$(date +%Y-%m-%d)
export VERSION=$version

mkdir -p "$sortie"
# la page et ses fichiers sont refaits à chaque fois ; jeu et archive seulement sans --sans-jeu
find "$sortie" -mindepth 1 -maxdepth 1 ! -name jouer ! -name telecharger -exec rm -rf {} +

if [ -z "$sans_jeu" ]; then
	echo "== Version web du jeu"
	rm -rf "$sortie/jouer"
	"$racine/scripts/exporter_web.sh" "$sortie/jouer"
	rm -f "$sortie/jouer/export.log"

	echo "== Version Linux du jeu"
	rm -rf "$sortie/telecharger"
	mkdir -p "$sortie/telecharger"
	temporaire=$(mktemp -d)
	trap 'rm -rf "$temporaire"' EXIT
	"$racine/scripts/exporter_linux.sh" "$temporaire"
	executable=$(cd "$temporaire" && ls woinux-*.x86_64 | head -1)
	archive=${executable%.x86_64}-linux.tar.gz
	tar -czf "$sortie/telecharger/$archive" -C "$temporaire" "$executable"
fi

[ -f "$sortie/jouer/index.html" ] || { echo "Pas de version web dans $sortie/jouer : relancer sans --sans-jeu" >&2; exit 1; }
archive=$(cd "$sortie/telecharger" 2>/dev/null && ls -t woinux-*-linux.tar.gz 2>/dev/null | head -1 || true)
[ -n "$archive" ] || { echo "Pas d'archive Linux dans $sortie/telecharger : relancer sans --sans-jeu" >&2; exit 1; }
executable=$(tar -tzf "$sortie/telecharger/$archive" | head -1)
taille=$(stat -c %s "$sortie/telecharger/$archive" | awk '{ printf "%d Mo", ($1 + 524288) / 1048576 }')

echo "== Page de présentation"
cp -r "$source_site/." "$sortie/"
sed -i \
	-e "s|@VERSION@|$version|g" \
	-e "s|@DATE@|$date_build|g" \
	-e "s|@ARCHIVE_LINUX@|$archive|g" \
	-e "s|@EXECUTABLE_LINUX@|$executable|g" \
	-e "s|@TAILLE_LINUX@|$taille|g" \
	"$sortie/index.html"
if grep -q "@[A-Z_]*@" "$sortie/index.html"; then
	echo "Marques non remplacées dans index.html :" >&2
	grep -o "@[A-Z_]*@" "$sortie/index.html" | sort -u >&2
	exit 1
fi

echo "Site généré : $sortie (version $version, $archive, $taille)"
if [ -n "$servir" ]; then
	echo "Ouvrir http://localhost:$port/ (Ctrl+C pour arrêter)"
	exec python3 -m http.server "$port" --directory "$sortie"
fi
