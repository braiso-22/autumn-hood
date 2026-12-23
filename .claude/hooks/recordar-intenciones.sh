#!/bin/sh
# Hook UserPromptSubmit: con cada mensaje del usuario, recuerda a Claude la norma de las intenciones.
# No clasifica el mensaje: lo hace Claude, que ve toda la conversación.

cd "${CLAUDE_PROJECT_DIR:-.}/intenciones" 2>/dev/null || exit 0

ultimo=$(ls | sed -n 's/^\([0-9][0-9]*\)-.*\.md$/\1/p' | sort -n | tail -n 1)
siguiente=$(printf '%s\n' "${ultimo:-0}" | awk '{ printf "%04d", $1 + 1 }')

cat <<FIN
Norma de intenciones (recordatorio automático): decide si este mensaje pide una feature o un cambio nuevo en el proyecto.
- Si lo pide: antes de nada, guárdalo en intenciones/ con el formato de CLAUDE.md (siguiente número: $siguiente), o actualiza el archivo existente si amplía o cambia una intención ya guardada. Díselo al usuario en una frase.
- Si cambia el estado de una intención (se empieza, se termina o se descarta), actualiza su archivo.
- Si es una pregunta, una duda o una corrección pequeña de algo en marcha: no guardes nada ni menciones este recordatorio.
FIN
