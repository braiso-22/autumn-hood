#!/bin/sh
# Sube la versión del juego (semver) y la deja en un commit propio, que solo lleva esa línea de project.godot.
# Lo demás que haya sin commit se queda como estaba. Al subir ese commit a main, GitHub compila y publica la release con esas notas.
#
#   .claude/hooks/subir-version.sh patch "- Notas para quien juega"    0.1.0 -> 0.1.1
#   .claude/hooks/subir-version.sh minor "- Notas para quien juega"    0.1.1 -> 0.2.0
#   .claude/hooks/subir-version.sh major "- Notas para quien juega"    0.2.0 -> 1.0.0
set -eu
cd "$(git rev-parse --show-toplevel)"
if [ $# -ne 2 ] || [ -z "$2" ]; then
	echo "Uso: subir-version.sh patch|minor|major \"notas de la release\"" >&2
	exit 1
fi

actual=$(git show HEAD:project.godot | sed -n 's/^config\/version="\([0-9]*\.[0-9]*\.[0-9]*\)"$/\1/p')
if [ -z "$actual" ]; then
	echo "El project.godot del último commit no tiene config/version=\"X.Y.Z\"." >&2
	exit 1
fi
mayor=${actual%%.*}
parche=${actual##*.}
menor=${actual#*.}
menor=${menor%.*}
case "$1" in
	major) nueva=$((mayor + 1)).0.0 ;;
	minor) nueva=$mayor.$((menor + 1)).0 ;;
	patch) nueva=$mayor.$menor.$((parche + 1)) ;;
	*) echo "Tiene que ser patch, minor o major, no «$1»." >&2; exit 1 ;;
esac

cambiar() { sed "s/^config\/version=.*/config\/version=\"$nueva\"/"; }
temporal=$(mktemp -d)
trap 'rm -rf "$temporal"' EXIT

# El commit se monta en un índice aparte, para no llevarse nada de lo que esté preparado o a medias.
blob=$(git show HEAD:project.godot | cambiar | git hash-object -w --stdin)
export GIT_INDEX_FILE="$temporal/indice"
git read-tree HEAD
git update-index --cacheinfo "100644,$blob,project.godot"
arbol=$(git write-tree)
unset GIT_INDEX_FILE
preparado=$(git show :project.godot | cambiar | git hash-object -w --stdin)
nuevo=$(git commit-tree "$arbol" -p HEAD -m "Versión $nueva" -m "$2")

git update-ref -m "commit: Versión $nueva" HEAD "$nuevo"
git update-index --cacheinfo "100644,$preparado,project.godot"
cambiar < project.godot > "$temporal/project.godot"
cat "$temporal/project.godot" > project.godot
echo "$nueva"
