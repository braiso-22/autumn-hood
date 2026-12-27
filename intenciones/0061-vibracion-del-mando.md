# Que el mando vibre con los golpes y las explosiones

- Estado: hecha
- Fecha: 2026-12-27

## Qué se pidió

> añade para un bugfix que los mandos vibren con los golpes, golpes fuertes y con las explosiones, esto para los mandos que lo acepten

## Notas

- Va en una versión `patch`, la siguiente a la 0.6.2.
- Amplía jugar con mando (0044). En los minijuegos (0055) el mando ya vibra al salir volando, al quedarse sin aguante por una patada y al marcar un
  punto; en la aventura no vibra nunca, y al dar patadas, en ningún sitio.
- Acordado: cuentan los golpes que se dan y los que se reciben. Diseño en `DESIGN.md`, de la D275 a la D277.
- Implementado el 2026-12-27. El usuario lo ha probado con un Joy-Con y le gusta. Su otro mando, un HORI para Switch, no
  tiene motor.
