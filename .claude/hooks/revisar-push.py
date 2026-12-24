#!/usr/bin/env python3
"""Antes de cada `git push` de Claude: que quede dicho si sale una versión nueva o si solo se guarda el histórico.

Claude lo dice delante del comando, y aquí se comprueba que la versión de project.godot le da la razón:

    SUBIDA=historial git push    la misma versión que en main: GitHub no compila nada
    SUBIDA=version git push      una versión mayor: GitHub la compila y publica la release
"""
import json
import os
import re
import subprocess
import sys

# Un `git push` al principio de una orden, con sus variables y sus opciones: `cd x && A=b git -C y push`.
PUSH = re.compile(r"(?:^|[\n;&|(])\s*((?:\w+=\S*\s+)*)git(?:\s+-[Cc]\s+\S+|\s+--?\S+)*\s+push\b")
SEMVER = re.compile(r"(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)")

PREGUNTA = """Antes de subir hay que saber si sale una versión nueva del juego o si solo se guardan los cambios.
- Si el usuario ya lo ha dicho en esta petición, no se lo preguntes otra vez.
- Si no, pregúntaselo con AskUserQuestion: guardar solo el histórico, o versión nueva (patch, minor o major), con tu recomendación.
Solo histórico: repite el comando con SUBIDA=historial delante de git push.
Versión nueva: haz antes, en otra orden, .claude/hooks/subir-version.sh patch|minor|major "notas de la release", y luego SUBIDA=version git push.
Las notas las lee quien juega: qué hay de nuevo, breve y sin destripar."""


def parar(motivo: str) -> None:
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": motivo}}, ensure_ascii=False))
    sys.exit(0)


def version(texto: str) -> tuple[int, ...]:
    """La versión del juego, o una tupla vacía si falta, está repetida o no es semver."""
    lineas = re.findall(r'^config/version="(.*)"$', texto, re.M)
    if len(lineas) != 1 or not (partes := SEMVER.fullmatch(lineas[0])):
        return ()
    return tuple(int(n) for n in partes.groups())


def en_commit(commit: str) -> tuple[int, ...]:
    return version(subprocess.run(["git", "show", f"{commit}:project.godot"], capture_output=True, text=True).stdout)


def escrita(v: tuple[int, ...]) -> str:
    return ".".join(map(str, v)) or "no válida"


pushes = PUSH.findall(json.load(sys.stdin).get("tool_input", {}).get("command", ""))
if not pushes:
    sys.exit(0)
subidas = {(re.findall(r"\bSUBIDA=(\w+)", variables) or [""])[-1] for variables in pushes}
if len(subidas) != 1 or not subidas <= {"historial", "version"}:
    parar(PREGUNTA)

os.chdir(os.environ.get("CLAUDE_PROJECT_DIR", "."))
en_main, local = en_commit("origin/main"), en_commit("HEAD")
if subidas == {"historial"}:
    with open("project.godot", encoding="utf-8") as archivo:
        en_disco = version(archivo.read())
    if not local == en_disco == en_main:
        parar(f"No es solo histórico: en main está la versión {escrita(en_main)}, en el último commit la {escrita(local)} y en project.godot la "
              f"{escrita(en_disco)}. Si se sube, GitHub publicará una release. Pregunta al usuario si quiere esa versión o dejarla como en main.")
elif not local > en_main:
    parar(f"No hay versión nueva: el último commit tiene la {escrita(local)} y en main está la {escrita(en_main)}. Haz antes, en otra orden, "
          '.claude/hooks/subir-version.sh patch|minor|major "notas de la release".')
