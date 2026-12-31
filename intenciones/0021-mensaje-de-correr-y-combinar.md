# Mensaje misterioso: correr y combinar

- Estado: hecha
- Fecha: 2026-12-24

## Qué se pidió

> quiero que una vez se va, salga un aviso abajo en la pantalla que diga que se puede correr con el espacio y que se puede combinar (pero que
> sea un mensaje un poco misterioso) quiero que no sea un mensaje de ui como el de la carta si no uno con degradado negro/gris oscuro con el
> entramado de comic haz pruebas y me enseñas como saldrá

> me gusta el 3 [la franja rayada] y un poco más transparente todo, incluso la parte de abajo

> me gusta la primera parte del mensaje, pero la segunda la cambiaría por "Igual puedes probar a combinarlo a ver que pasa"

> el mensaje de correr que salga después de leer la carta, y que en la carta ponga algo tipo, no te pases corriendo mientras no estoy o te
> fatigarás!

> lo de "igual puedes combinarlo" que no salga junto que salga separado si tarda mucho en dar un castañazo desde que pulsó j las 3 veces y la
> llave que no esté desde el principio, si no que caiga de la bola con el primer castañazo

> sí, el mensaje de lo del espacio no debe salir hasta que te alejes de la puerta porque igual puede llevar a confusiones, y cuando cae la llave
> tiene que sonar un sonido de clin clin como caer algo metálico al suelo

> el mensaje de igual puedes probar a combinarlo cuando ya pasó tanto tiempo no tiene sentido, igual es mejor "Prueba a patear mientras corres"
> y que sea a los 30s

> encontré un flow un poco raro, si pateas la pelota 3 veces y luego esperas 30s antes de leer la carta te sale primero lo de patear corriendo
> cuando igual aún ni sabes correr, debería salir solo 30s después de patear y además ya has corrido, si no, se activa esa cuenta atrás solo
> cuando las 2 son ciertas

> acabo de probar y el mensaje de correr con space sale sin el degradado de susurro, quítalo si ya has corrido antes de leer

## Notas

- Al principio salía al irse el aviso de la J (0020); el usuario lo cambió a después de leer la carta (0014). Enseña el sprint (0006) y a combinarlo con la patada (0017), que es lo que da el castañazo.
- Diseñado en `DESIGN.md` (D72 a D74). La primera frase y los tiempos los propuso Claude; la segunda es del usuario.
- Hecho el 2026-12-24 y comprobado en el juego. La transparencia es `opacidad`, en `shaders/trama.gdshader`; la espera y la
  duración, en `Susurro`.
- Carta con el aviso nuevo y mensaje al cerrarla: hecho el 2026-12-24 (D72 y D75).
- La segunda parte de lo pedido el 2026-12-24, la llave que cae de la pelota, está en la 0013.
- Separados en dos mensajes el 2026-12-24. El segundo sale a los 30 s, elegido por el usuario.
- El de correr espera desde el 2026-12-24 a que el personaje se aparte de la puerta (D72).
- Aprobado por el usuario el 2026-12-24.
- La cuenta de 30 s empieza cuando ya se ha pateado y ya se ha corrido, en cualquier orden: hecho el 2026-12-24 (D72) y aprobado por el usuario el 2026-12-28.
- El mensaje de correr no sale si ya se ha corrido, y ya no pierde la trama cuando el otro está esperando (compartían material): hecho el 2026-12-24 (D72) y aprobado por el usuario el 2026-12-28.
