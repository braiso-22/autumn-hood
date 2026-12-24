# Personaje humano simplificado

- Estado: en curso
- Fecha: 2026-12-22

## Qué se pidió

> no me gustó el pingüino, haz un modelo de un humano simplificado

> [imagen de referencia] Pensaba más en algo así [...] primero una cabeza pequeña como un círculo con los laterales cortados y
> suavizados, con una nariz que es casi una esfera, bastante abajo de la cabeza y la boca es una textura, tiene un cuello pequeño y
> el torso mide lo mismo que 1 cabeza y las piernas media cabeza, primero haces eso y luego le pones la ropa por encima, los ojos
> se van a quedar tapados por la capucha como en la imagen pero van a brillar

> [2026-12-24] la nariz del personaje un poquito hazla achatada por arriba y abajo y la cabeza un poco más ancha y la capucha que no
> corte el cuello ni la capucha, revisalo bien y me lo vas mostrando cada iteración

## Notas

- Sustituye al pingüino (0002).
- Lo que el usuario fue prefiriendo con el pingüino: aire adulto y no de niño, ojos ovalados azul marino con un brillo blanco, sin
  pestañas ni iris, volumen de verdad y no de pegatina.
- En la 0005 es el personaje que maneja el jugador.
- La imagen de referencia: muñeco encapuchado vestido de arpillera hecha jirones, en pardos verdosos. Capucha grande que deja media
  cara en sombra, bufanda, capa abierta, chaleco de retales con puntadas en X, pantalón oscuro con vueltas y pies vendados.
- El primer humano (camiseta amarilla y vaqueros) no era lo que buscaba; manda la referencia.
- Guardado el 2026-12-22: modelo en `assets/encapuchado/`, shaders en `shaders/` y scripts de Blender en `fuentes/encapuchado/`
  (con la imagen de referencia).
- Decidido por el usuario: cabeza achatada y algo cilíndrica, nariz pequeña, cuello fino y un poco a la vista, ojos que brillan.
- El 2026-12-22 se le añadieron esqueleto y animaciones de estar quieto y andar (`fuentes/encapuchado/esqueleto.py`) para la 0005. La
  cabeza va algo levantada para que se vean los ojos desde la cámara alta, y la tela se aclara con `claridad` en sus materiales.
- El 2026-12-24, nariz un 20 % más baja, cabeza un 7 % más ancha y capucha abierta por abajo: antes la cerraba un disco que atravesaba el
  cuello, la bufanda y la capa. Primero se apoyó en la bufanda y el
  usuario pidió que cerrara contra los hombros, cerca del cuello: se estrecha, pasa por dentro de la bufanda y acaba ahí. Su borde sigue al
  torso y el resto, a la cabeza; por detrás cuelga más, para que no asome la nuca.
- Pendiente: que el usuario dé el visto bueno a ese retoque, y aligerarlo (unos 138.000 triángulos).
