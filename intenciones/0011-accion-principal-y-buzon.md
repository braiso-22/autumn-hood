# Acción principal con Espacio y mensaje del buzón

- Estado: hecha
- Fecha: 2026-12-23

## Qué se pidió

> haz que salga un popup al acercarte al buzón y que si pulsas space se abra un diálogo que diga «me he marchado, tiene que haber unas llaves
> por aquí»; el space es el botón de acción principal cuando hagamos cualquier acción con objetos o pnjs

> en vez de poner un popup prefiero un brillo, como una estrellita de 4 puntas blanca, y un icono a su derecha como de una tecla space

> quiero que el brillo del buzón sea mas pequeño y mas como un brillo, ahora es muy plano y además tiene que estar colocado en la puertita del buzón, no arriba

## Notas

- Espacio ya servía para esprintar (0006).
- Regla de Espacio: si al pulsar hay algo a mano, lo usa; si no, esprinta mientras se mantenga. Quien pasa esprintando por delante de algo no lo
  usa, y la pulsación que cierra un diálogo no hace esprintar.
- Hecho el 2026-12-23. Cualquier objeto o vecino es una escena `escenas/interactuable.tscn` con su señal `usado`
  conectada a lo que tenga que pasar. Los textos son recursos `Dialogo` en `dialogos/`, con una o varias páginas.
- Mientras se lee, el personaje no se mueve; el resto del mundo sigue. Espacio completa el texto y después pasa página o cierra.
- El mensaje pasó a una carta en la puerta y el buzón se quedó sin destello (0014).
- Las llaves de las que habla el mensaje son la 0013, ya hecha.
- Destello rehecho el 2026-12-23: más pequeño, con rayos finos, halo y fogonazos (`shaders/estrella.gdshader`), sobre el pomo de la puertita.
  El sitio se elige en cada interactuable con `sitio_del_aviso`. Al usuario le gustó.
