# Carta en la puerta y llamar con los nudillos

- Estado: hecha
- Fecha: 2026-12-23

## Qué se pidió

> Quiero que la puerta tenga destello en el pomo y si le das suena pun pun pun, y el destello del buzón pasa a ser una carta pegada con celo en
> la puerta que se recoge una sola vez y luego es cuando puedes hacer pun pun

> en la carta pon en vez de lo que pone, puedes jugar con la pelota mientras no vuelvo pero no te pases corriendo, o algo así

## Notas

- Cambia la 0011: el mensaje deja de estar en el buzón, que se queda sin destello.
- Por los colores acordados (D15 de `DESIGN.md`), la carta destella en amarillo y el pomo en blanco.
- Diseñada el 2026-12-23 en `DESIGN.md` (D16 a D20). El usuario dio el visto bueno ese mismo día.
- Decidido por el usuario: la carta se lee en grande, como la llave; llamar solo suena, sin texto; la llave aún no cambia
  nada; el pomo es un interactuable apagado que la carta enciende.
- Hecho el 2026-12-23: carta en `escenas/carta.tscn` y `objetos/carta.tres`, dibujada por `fuentes/carta/carta.py` (ahí se cambia el mensaje; el
  del cuadro de texto está en `dialogos/carta.tres`). Los golpes salen de `fuentes/sonidos/golpes.py`. Aprobado por el usuario.
- Cambio pedido tras probarlo:
  > los golpes de la puerta que sean más rápidos y que no te puedas mover hasta que terminen de sonar
- El audio de los golpes se corta al acabar el último, sin silencio, para recuperar el control al instante.
- El 2026-12-24 el usuario pide que la carta vaya firmada por Norma, la hermana (0016). Hecho (D69) y aprobado por el usuario.
- El 2026-12-24 el usuario pide que la carta avise también de no pasarse corriendo, y que al cerrarla salga el mensaje de correr (0021).
- Carta con el aviso nuevo y mensaje al cerrarla: hecho el 2026-12-24 (D72 y D75). El usuario pidió ordenar mejor el texto y eligió la versión
  que empieza por «He tenido que marcharme».
- Aprobado por el usuario el 2026-12-24.
- El segundo párrafo invita a jugar con la pelota: «Puedes jugar con la pelota mientras no vuelvo, pero no te pases corriendo.». Hecho el 2026-12-24 (D75) y aprobado por el usuario el 2026-12-28.
