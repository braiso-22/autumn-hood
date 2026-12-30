# Salir de la partida lleva al menú principal

- Estado: hecha
- Fecha: 2026-12-30

## Qué se pidió

> cuando le demos a salir en modo individual quiero que te lleve al menú principial en vez de cerrar el juego

## Notas

- Es el «Salir» del menú de pausa de la historia (D166 de `DESIGN.md`), que antes cerraba el juego.
- La partida no se guarda, así que al salir al menú se pierde lo que se lleve hecho.
- Decidido el 2026-12-30 (D291): va directo al menú, sin preguntar, y en la pausa de los minijuegos «Salir» hace lo mismo.
- Implementado el 2026-12-30 y comprobado con un guion: historia, minijuegos y volver a empezar de cero. Aprobado por el usuario, que pidió
  un fundido algo más rápido: de 0,8 a 0,4 s.
