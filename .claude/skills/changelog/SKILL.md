---
name: changelog
description: Prepara el changelog de la siguiente versión de Autumn Hood, versiones/X.Y.Z.md, con sus capturas. Usar con /changelog o cuando el usuario pida «haz el changelog» o «recopila los cambios desde la última release».
---

# Changelog de la siguiente versión

Las normas del changelog y de las capturas están en `CLAUDE.md`, en «Git» y en «README y capturas». Aquí solo está el orden de los pasos.

Termina con el changelog aprobado por el usuario. Sin commit, sin subir la versión y sin push, salvo que lo pida.

## 1. Recopilar

- La última versión es la última etiqueta `vX.Y.Z`. Las crea GitHub al publicar, así que antes hay que hacer `git fetch --tags`.
- Desde ella: los commits con su diff, y lo que ha cambiado en `intenciones/` y en `DESIGN.md`.
- Lo que está sin commit, aparte, también los archivos nuevos. No saldrá en la release si no se sube antes: preguntar al usuario si entra.
- Si ya hay un borrador en `versiones/`, partir de él sin perder lo escrito.

## 2. Filtrar

- Se queda lo que nota quien juega. Fuera refactors, herramientas, documentación y lo que esté a medias.
- Comprobar cada cambio en el código y en las escenas: que haya una intención, aunque ponga `hecha`, no demuestra que esté en el juego.
- Si algo funciona pero el usuario aún no lo ha aprobado, decírselo al preguntar.

## 3. Preguntar por los destripes

Antes de escribir y de capturar nada. Es destripe lo que desvele historia, personajes, finales, objetos que se encuentran, zonas que se descubren o
la solución de algo, también si solo se ve de fondo en una imagen.

- Preguntar por todos de una vez, junto con lo que está sin commit. De cada uno, decir qué desvela y ofrecer tres salidas: **contarlo**,
  **insinuarlo**, con la frase propuesta, o **dejarlo fuera**.
- No decidir por el usuario. Ante la duda, es destripe.
- Lo que ya contó un changelog publicado no se vuelve a preguntar.

## 4. Imágenes

- Elegir los cambios que ganan al verse, normalmente entre uno y tres. Si ninguno lo merece, no poner ninguna.
- Capturar el juego de verdad y guardarlas en `capturas/`.
- En el guion, llamar a `RenderingServer.force_draw(false)` en cada `process_frame` evita los fotogramas repetidos aunque la ventana quede tapada, y
  quitar el nodo `Pausa` evita que salga el menú al perder el foco. Aun así, comprobar que todos los fotogramas son distintos, por ejemplo con `md5`.
- Mirar el resultado antes de darlo por bueno, los GIF fotograma a fotograma: encuadre, ventana entera, sin fotogramas repetidos, dentro del peso y
  sin ningún destripe que el usuario haya dejado fuera.

## 5. Escribir

- Proponer `patch` o `minor` según los cambios; `major`, solo si lo dice el usuario. Si el borrador tenía otro número, cambiarle el nombre.
- Leer antes los changelogs anteriores y seguir su tono y sus apartados: una frase de entrada, apartados con emoji, puntos cortos sobre lo que se vive
  al jugar y «Cómo abrirlo» con los nombres de archivo de la versión nueva.
- Quitar las notas de borrador.

## 6. Enseñarlo

Mostrar el texto y las imágenes, con la lista de lo que se ha quedado fuera y por qué, y esperar los cambios del usuario.

Al aprobarlo, recordarle que las capturas y los cambios pendientes tienen que estar en un commit antes de ejecutar `subir-version.sh`: ese script solo
incluye el changelog y `project.godot`, y sin las capturas las imágenes de la release saldrían rotas.
