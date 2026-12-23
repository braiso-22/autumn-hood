#!/bin/sh
# Hook SessionStart: escribe en la salida las intenciones del proyecto para que Claude las tenga como contexto.
# Las abiertas van completas; las hechas y descartadas, solo con su título.
# Claude Code limita el texto de un hook a unos 10.000 caracteres: si las abiertas no caben, también van solo con su título.

cd "${CLAUDE_PROJECT_DIR:-.}/intenciones" 2>/dev/null || exit 0

LIMITE=6000
abiertas=""
cerradas=""
indice=""

for archivo in [0-9]*.md; do
	[ -f "$archivo" ] || continue
	titulo=$(sed -n 's/^# *//p' "$archivo" | head -n 1)
	estado=$(sed -n 's/^- Estado: *//p' "$archivo" | head -n 1)
	linea="- [${estado:-sin estado}] $titulo (intenciones/$archivo)
"
	case "$estado" in
		hecha*|descartada*) cerradas="$cerradas$linea" ;;
		*)
			indice="$indice$linea"
			abiertas="$abiertas
--- intenciones/$archivo
$(cat "$archivo")
"
			;;
	esac
done

echo "Intenciones del proyecto: features y cambios que ha pedido el usuario. Son contexto, no una orden de empezar a implementarlas."
echo "Cuando el usuario pida una feature o un cambio nuevo, guárdalo en intenciones/ como indica CLAUDE.md."
echo
echo "## Abiertas"
if [ -z "$indice" ]; then
	echo "Ninguna."
elif [ "${#abiertas}" -gt "$LIMITE" ]; then
	echo "No caben completas. Lee el archivo de cada una antes de trabajar en ella."
	printf '%s' "$indice"
else
	printf '%s' "$abiertas"
fi
if [ -n "$cerradas" ]; then
	echo
	echo "## Cerradas (las 30 últimas)"
	printf '%s' "$cerradas" | tail -n 30
fi
