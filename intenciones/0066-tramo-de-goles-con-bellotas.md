# Ruta más larga, con un tramo de goles con bellotas

- Estado: hecha
- Fecha: 2026-12-29

## Qué se pidió

> hacer mas larga la ruta, con una parte con camino en horizontal que tenga como mini puzzle de marcar gol con bellotas y si marcas salgan castañitos
> felicitando, igual hacer esta parte antes de la vertical que ya tenemos, para que tengas menos ganas de matarlos

> no en esta parte salen como animación de gol y se marchan no se quedan en la zona, solo el portero y ese no se puede matar

> no se como te lo imaginas, pero lo del portero no me tiene mucho sentido, para mi tiene que ser como campos de entrenamiento y solo puedes darle a la
> bellota desde lejos, no te puedes acercar a la portería, debería tener una textura diferente desde donde puedes disparar que la que está cerca de la
> portería, por ejemplo tierra desde donde puedes y el resto cesped normal

> si que veo bien que haya portero en la ultima que se mueva de izquierda a derecha y que sea portería ancha, y que si le das al castañito se enfade pero no
> sume a lo malvado, puedes saltarte las porterías y al pasar a la siguiente zona de pegan los castañitos como hasta ahora, si aciertas las 3 zonas gol
> entonces no te pegan salvo que les pegues tú antes, ahí se les activa el enfado

> te dan una resina cada gol

> no quiero que cada gol en la misma portería de una resina, solo 1 por portería y no más

> El tramo de goles no puede empezar completamente en horizontal, tiene que ser L o diagonal y luego horizontal porque si no no cuadra con la casa

> ahora en vez de salir delante de ti y darte la resina prefiero que salgan del arbusto y festejeen desde ahí, saltando en vez de tardar tanto la animación
> igual puede saltar uno a la portería y bailar y luego saltar fuera de pantalla

## Notas

- Va antes del camino del bosque (0019), y el gigante (0033) sigue al final de este.
- Da más peso a la maldad oculta (0035): primero se les conoce de buenas.
- Las piezas parecidas que ya hay: el gol entre las piedras (0040) y las bellotas del gigante.
- Diseñado y aprobado el 2026-12-29 (D294 a D296 y D312 a D319 de `DESIGN.md`): tres campos de entrenamiento que se pueden saltar, con portero solo en el último.
- Implementado el 2026-12-30 y probado en el juego: viajes, borde del césped, tiros, una resina por portería, portero, castañitos amigos y enfadados, y el modo de la
  versión web. Retocado después (D320 a D324) y aprobado por el usuario el mismo día. La curva del final (D340), hecha después, a falta de que la vea.
