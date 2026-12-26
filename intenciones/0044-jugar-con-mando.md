# Jugar con mando

- Estado: hecha
- Fecha: 2026-12-25

## Qué se pidió

> Quiero añadir controles por mando y no solo teclado y ratón, que gente con menos experiencia con teclado tiene problemas

Al probarlo con un mando de verdad (2026-12-26):

> acabo de probarlo y veo que no me deja cambiar los controles de mando, hazlo en un worktree

> no me diferencia r1 de r2 y l1 de l2 y no me deja poner como control de zoom el joystick derecho

## Notas

- Es para quien tiene poca experiencia con el teclado: el mando tiene que entenderse sin haber jugado antes.
- El teclado y el ratón siguen funcionando igual.
- Decidido: izquierdo corre, abajo patea, derecho usa y acepta, arriba abre el inventario, los de atrás (L y R, no los gatillos) hacen el zoom y Start para la partida.
- Los botones se dibujan por su posición. El diseño está en `DESIGN.md`, de la D204 a la D211.
- Los botones se pueden cambiar en la lista de controles, como las teclas: de la D230 a la D234.
- Si el juego deja de ser la ventana de delante, se para solo (D235). Lo decidió el usuario, porque parecía que el mando dejaba de funcionar.
- Implementado y probado con un mando simulado. El usuario lo ha probado con un mando Pro de Switch y lo ha aprobado.
