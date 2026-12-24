# Zoom a la cara del personaje

- Estado: hecha
- Fecha: 2026-12-23

## Qué se pidió

> deja apuntado que quiero que con el mouse y rueda o con el mousepad se pueda hacer zoom a la cara del personaje

Ampliación del 2026-12-24, de voz:

> ahora tenemos zoom variable, lo podemos cambiar. Pero no me puedo mover cuando estoy en el zoom máximo. Quiero que sí que me pueda mover,
> pero no en el zoom máximo. Quiero que haya un zoom máximo, que ese solo es para ver, y luego un zoom intermedio, que en ese también me
> puedo mover. El zoom intermedio máximo sería que se me vean los pies y ya está.

## Notas

- Diseñado el 2026-12-23 en `DESIGN.md` (D1 a D7). El usuario dio el visto bueno para implementarlo ese mismo día.
- Decidido por el usuario: zoom continuo hasta cabeza y hombros, solo con el personaje parado y sin girarlo; al andar vuelve solo. Valen
  la rueda, pellizcar y deslizar con dos dedos, también con un diálogo abierto.
- Afecta a la cámara (0005), a la trama de los árboles (0008) y al círculo y la estrella (0006 y 0011), que se colocan según la cámara.
- Hecho el 2026-12-23: `scripts/zoom.gd`, `scripts/camara_seguimiento.gd` y los números en `configuracion/ajustes_camara.tres`. Probado con
  gestos simulados.
- El usuario lo probó el 2026-12-23 y le gustó.
- La ampliación cambia D3: se podrá caminar con zoom hasta el punto en que aún se ven los pies. Más cerca, solo para mirar.
- Decidido por el usuario el 2026-12-24: al echar a andar desde más cerca, la cámara se aleja solo hasta que se ven los pies.
- Ampliación implementada el 2026-12-24 (`tope_en_marcha` en `AjustesCamara`) y comprobada con gestos simulados. El usuario la probó ese día y le gustó.
