# Guardar las intenciones y cargarlas en cada sesión

- Estado: hecha
- Fecha: 2026-12-22

## Qué se pidió

> quiero que cada vez que te pida una feature o cambio nuevo la guardes en una carpeta de intenciones y eso lo cargues en
> cada nueva sesión con el hook de start

Ampliación del mismo día:

> ¿y no puedes hacer un hook para cada vez que escribo que lea si es una petición y si lo es que siga la norma?

## Notas

- Regla en `CLAUDE.md`, sección «Intenciones».
- Hook `SessionStart` en `.claude/settings.json`, que ejecuta `.claude/hooks/cargar-intenciones.sh`.
- Hook `UserPromptSubmit`, que ejecuta `.claude/hooks/recordar-intenciones.sh` con cada mensaje. No clasifica el mensaje: le
  recuerda la norma a Claude, que decide con toda la conversación delante. Descartado llamar a otro modelo para clasificar:
  añade espera y coste a cada mensaje, y no ve la conversación.
