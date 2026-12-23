# Ambiente sonoro de noche

- Estado: en curso
- Fecha: 2026-12-23

## Qué se pidió

> pon de fondo un sonido de viento muy bajito, un búho que suene random entre 5 y 10 sec y grillos también bajitos

## Notas

- Es para la escena de noche (0005).
- Hecho el 2026-12-23: nodo `Ambiente` de la escena, con `Viento` y `Grillos` en bucle y `Buho` (`scripts/sonido_a_ratos.gd`). El volumen de cada
  uno se cambia en su nodo. Los sonidos los genera `fuentes/sonidos/ambiente.py`.
- Elegido al implementarlo, por confirmar con el usuario: el búho está en el roble viejo del fondo a la izquierda, tiene tres ululatos y la
  espera se cuenta desde que empieza a sonar.
- Los dos bucles van sin comprimir en su `.import`: comprimidos se oía un chasquido al repetirse.
- Pendiente: que el usuario le dé el visto bueno de oído.
