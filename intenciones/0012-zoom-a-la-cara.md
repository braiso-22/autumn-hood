# Zoom a la cara del personaje

- Estado: hecha
- Fecha: 2026-12-23

## Qué se pidió

> deja apuntado que quiero que con el mouse y rueda o con el mousepad se pueda hacer zoom a la cara del personaje

## Notas

- Diseñado el 2026-12-23 en `DESIGN.md` (D1 a D7). El usuario dio el visto bueno para implementarlo ese mismo día.
- Decidido por el usuario: zoom continuo hasta cabeza y hombros, solo con el personaje parado y sin girarlo; al andar vuelve solo. Valen
  la rueda, pellizcar y deslizar con dos dedos, también con un diálogo abierto.
- Afecta a la cámara (0005), a la trama de los árboles (0008) y al círculo y la estrella (0006 y 0011), que se colocan según la cámara.
- Hecho el 2026-12-23: `scripts/zoom.gd`, `scripts/camara_seguimiento.gd` y los números en `configuracion/ajustes_camara.tres`. Probado con
  gestos simulados.
- El usuario lo probó el 2026-12-23 y le gustó.
