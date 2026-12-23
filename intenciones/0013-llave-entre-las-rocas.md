# Llave entre las rocas del patio

- Estado: hecha
- Fecha: 2026-12-23

## Qué se pidió

> Quiero que haya una llave entre una de los montones de las rocas del patio. La llave tiene que estar en un brillo como el del buzón, pero
> cuando la coges sale como una previsualización de la llave en 3D. O sea, no es que la llave esté en 3D, no va a estar girando ni nada, sino
> que quiero que saques una imagen de esa llave modelada en 3D, pero la imagen va a salir en 2D. Quiero que esté bien renderizada, se vea muy
> bonita y de calidad, como de un juego clásico tipo el profesor Layton.

> El brillo de los objetos quiero que sea amarillo y el de las puertas u objetos accionables quiero que sea blanco. Por el resto todo bien.
> Implementa.

> Me gusta mucho, guarda el resultado pero quiero probar a ver distintos ángulos y no solo el que me mostraste. Me gustaría también ver varias
> opciones de esta misma llave, pero con efectos visuales diferentes en el render. [...] algunas versiones un poco más cartoon, sobre todo
> refiriéndome a los bordes del objeto 3D, porque me gustaba que tuviera como borde negro tipo anime 3D.

## Notas

- Es la llave de la que habla el mensaje del buzón (0011).
- Diseñada el 2026-12-23 en `DESIGN.md` (D8 a D14). El usuario dio el visto bueno ese mismo día.
- Decidido por el usuario: en el montón del sureste y desde el principio; destello visible a unos metros; latón con cabeza de hoja de otoño;
  render 3D con toque ilustrado; escena de hallazgo con el juego oscurecido y melodía corta; por ahora solo se recuerda que se lleva.
- Pendiente de otra intención: qué pasa al usarla en la puerta de la casita.
- Hecho el 2026-12-23: el objeto está en `objetos/llave_antigua.tres` y su imagen en `assets/objetos/llave.png`, generada con `fuentes/llave/`
  (`llave.py` la modela y `acabados.py` le da el aspecto de dibujo). Lo que se coge usa `escenas/recogible.tscn`; la melodía sale de
  `fuentes/sonidos/hallazgo.py`. Al usuario le gustó mucho.
- La primera imagen elegida se conserva en `fuentes/llave/llave_v1.png` mientras se prueban otros ángulos y acabados.
- Variantes del 2026-12-23: seis ángulos (`llave.py`) por siete acabados (`acabados.py`: anime, metal con borde anime, cómic, anime de noche,
  tinta, pegatina y el actual).
- El usuario duda entre los acabados anime de noche y tinta, y entre los ángulos diagonal y tumbada. Se añadió una mezcla, `tinta_noche`.
- Elegida por el usuario el 2026-12-23: tinta en diagonal. Ya está en el juego.
