# Escena de noche con el personaje caminando

- Estado: en curso
- Fecha: 2026-12-22

## Qué se pidió

> [imagen de la casita vista desde arriba] móntame la escena con el personaje que camine con WASD con este ángulo de cámara y con
> iluminación de noche

> haz la zona delante de la casa que se puede caminar más grande, como el doble de ancho y triple de largo

## Notas

- El personaje es el encapuchado (0004) y la casa, la casita (0003). El ángulo es el de la vista de juego de la casita.
- Primera escena jugable del proyecto. Se monta directamente porque el usuario lo pidió; las decisiones de diseño quedan por acordar
  en `DESIGN.md`.
- Hecho el 2026-12-22: `escenas/claro.tscn` (escena principal; antes, `pueblo_de_noche.tscn`), que usa `casita.tscn` y `encapuchado.tscn`. Los números
  del movimiento están en `configuracion/ajustes_jugador.tres` y el ambiente nocturno en `configuracion/noche.tres`.
- El paso queda cerrado a la altura de la parte trasera de la casa, que no está modelada.
- Ampliada el 2026-12-23: la zona de delante, contada desde la fachada, pasa de 16 x 6,2 m a 32 x 18,6 m. La hierba crece con ella.
  Después el borde pasó a ser curvo y rodeado de árboles (0008).
- Decidido por el usuario: la cámara no se adelanta ni rebota; se para justo cuando se para el personaje.
- Pendiente: rendimiento a pantalla grande (24 ms por fotograma a 2560x1600, 7 ms a 1280x800).
- En una prueba la cámara perdió de vista al personaje y no se pudo repetir. Se cambió a seguirlo al ritmo de la física; vigilarlo.
