# Autumn Hood

Juego 3D de exploración, tranquilo y con misterio, hecho con Godot 4.8 (edición estándar, GDScript). La carpeta local conserva el nombre
provisional que tuvo al principio, `cozy-village`.

## Cómo trabajamos

- **El diseño lo dirige el usuario; Claude implementa.** El usuario quiere entender y decidir las abstracciones.
- **Primero el diseño, después el código.** Cada funcionalidad nueva se diseña antes, entre los dos, en `DESIGN.md` con
  diagramas mermaid (clases, secuencias, escenas...). Claude pregunta, propone opciones con una recomendación y
  escribe en el documento solo lo acordado.
- **No crear escenas, scripts ni recursos hasta que el usuario lo diga explícitamente.**
- Cada decisión de `DESIGN.md` va numerada, con su porqué y las alternativas descartadas. Si el código y el documento
  dejan de coincidir, avisar y actualizar el que corresponda.

## Intenciones

Cada vez que el usuario pida una feature o un cambio nuevo, guardarlo en `intenciones/` **antes de empezar a trabajar en ello**,
sin esperar a que lo pida. Dos hooks de `.claude/settings.json` ayudan: `SessionStart` carga la carpeta al empezar cada sesión
y `UserPromptSubmit` recuerda esta norma con cada mensaje.

- Un archivo por intención: `intenciones/NNNN-titulo-corto.md`, con el número siguiente al último.
- Si la petición matiza o amplía una intención que ya existe, actualizar ese archivo en vez de crear otro.
- No guardar preguntas, dudas ni correcciones pequeñas de algo que ya está en marcha.
- Guardar una intención no es permiso para implementarla: primero se diseña (ver «Cómo trabajamos»).
- Mantener el estado al día: `pendiente`, `en diseño`, `en curso`, `hecha` o `descartada` (con el motivo en las notas).
- Ser breve: las abiertas se cargan enteras en cada sesión. El diseño detallado va en `DESIGN.md`.

```markdown
# Título

- Estado: pendiente
- Fecha: AAAA-MM-DD

## Qué se pidió

> Las palabras del usuario.

## Notas

- Para qué sirve, si lo ha dicho, y las decisiones o dudas que afecten a la intención.
```

## Principios de diseño

- **Top-down**: pensar cómo se va a usar cada abstracción antes de decidir cómo se construye.
- **Variación por datos y composición, no por subclases**: objetos, muebles, vecinos, etc. son instancias configuradas
  (en Godot, `Resource` propios y escenas compuestas), no una clase por tipo.
- **Abstracciones que reduzcan complejidad**: no añadir clases que hoy no aporten nada.
- **Hacer imposibles los estados imposibles** cuando se pueda. Usar GDScript con tipos estáticos.
- **Reglas separadas de la presentación**: la lógica del juego no depende de nodos, de la interfaz ni del guardado en disco.
- **Invariantes en el código, parámetros en datos**: los números que se ajustan al probar el juego (precios, tiempos,
  tamaños) van en recursos de configuración, no repartidos por los scripts.

## README y capturas

`README.md` tiene que dar ganas de jugar, no contar el juego: una frase y unas pocas capturas, que están en `capturas/`. Cuando se termina algo
nuevo que merece la pena ver y el usuario lo aprueba, su captura o GIF entra en el README sin esperar a que lo pida.

- Pocas, tres o cuatro como mucho. Si entra una y ya hay bastantes, sale la que menos diga, y se borra de `capturas/`.
- Sin explicar mecánicas ni controles, y sin destripar la historia, los objetos que se encuentran ni las zonas que se descubren.
- GIF si la gracia está en el movimiento; si no, una imagen.
- Se captura el juego de verdad, con un guion temporal fuera del proyecto (`--script`) que coloca al personaje y pulsa las teclas. La cámara
  puede ser otra si así se ve mejor.
- Para un GIF, `--write-movie ruta/f.png --fixed-fps 50` saca todos los fotogramas, y `ffmpeg` los une con `palettegen` y `paletteuse`:
  640 px de ancho, 25 fps (50 si se mueve muy rápido), 2 o 3 segundos y menos de 8 MB. Las imágenes, en JPG de 1280 × 720.
- La ventana del juego tiene que verse entera (`--always-on-top`): tapada, repite fotogramas; y al perder el foco se para y sale el menú.

## Tests

- Claude escribe tests cuando el usuario los pide.
- No reescribir ni borrar los tests del usuario sin preguntar. Si uno parece incorrecto, decirlo antes de tocarlo.

## Git

- Repositorio: `braiso-22/autumn-hood` en GitHub, público: lo que se sube lo ve cualquiera. Trabajar directamente en `main`: sin worktrees, ramas ni pull requests.
- La versión del juego (semver) está en `config/version` de `project.godot`. Al subir a `main` una nueva, GitHub la compila y publica la release;
  los demás push solo guardan el histórico.
- Antes de cada push hay que saber cuál de los dos es. Si el usuario no lo ha dicho, preguntárselo. Un hook para el push que no lo diga:
  - Solo histórico: `SUBIDA=historial git push`.
  - Versión nueva: escribir su changelog, `.claude/hooks/subir-version.sh patch|minor|major` y, en otra orden, `SUBIDA=version git push`. `patch`
    para arreglos, `minor` para algo nuevo en el juego y `major` solo si lo dice el usuario.
- El changelog es `versiones/X.Y.Z.md`, y GitHub lo pone de descripción de la release. Lo lee quien juega: qué hay de nuevo desde la release anterior,
  bonito, breve y sin destripar, con el tono y los apartados del de la 0.1.1. Cada párrafo va en una sola línea, porque GitHub respeta los saltos, y
  las imágenes, con la dirección completa y la etiqueta de su versión (`.../autumn-hood/vX.Y.Z/capturas/...`), para que no se rompan si se borran.

## Comandos

Godot está en `~/Applications/Godot.app` y no está en el `PATH`.

```shell
# Abrir el proyecto en el editor
~/Applications/Godot.app/Contents/MacOS/Godot --editor --path .

# Importar los recursos sin abrir ventana y ver si hay errores
~/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --import

# Compilar, con las plantillas de exportación de Godot 4.8 instaladas. Deja cada una en compilaciones/
~/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release Windows compilaciones/windows/AutumnHood.exe
~/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release Mac compilaciones/mac/AutumnHood.zip
~/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release Web compilaciones/web/index.html

# Probar la web en http://localhost:8137 (abrir index.html con doble clic no funciona)
python3 -m http.server 8137 --bind 127.0.0.1 --directory compilaciones/web
```
