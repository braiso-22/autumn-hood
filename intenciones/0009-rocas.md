# Rocas grandes en el claro y en el bosque

- Estado: en curso
- Fecha: 2026-12-23

## Qué se pidió

> me faltan rocas grandes, más o menos del tamaño del personaje, y 2 o 3 repartidas por el bosque del tamaño de un árbol

> quiero que rodees el bosque de peñones grandes y que no se vean huecos de césped después del bosquecito, solo peñones

> hay rocas en el mapa principal que nunca se ven, las que están detrás de camara nunca se van a ver, esas se pueden quitar

## Notas

- Amplía la escena de la 0005 y la 0008.
- Hecho el 2026-12-23: seis rocas medianas en el claro, cuatro asomando entre los arbustos y tres peñascos del tamaño de un árbol en primera
  línea del bosque. Escenas en `escenas/rocas/`, generadas con `fuentes/rocas/rocas.py`. Tienen choque.
- Cada peñasco ocupa el sitio de uno o dos árboles (se quitaron cuatro), porque más adentro no se veían.
- Muralla hecha el 2026-12-23: 51 peñones en dos filas solapadas alrededor del bosque (nodo `Muralla`), con dos modelos nuevos más anchos,
  `risco_a` y `risco_b`. En el sur va más lejos para no tapar al personaje. Se quitaron 22 árboles que quedaban dentro o pegados a la piedra.
- Comprobado desde 76 sitios del claro y con tres formas de ventana: no se ve césped ni cielo detrás de la muralla.
- El 2026-12-24 se quitaron de la muralla los 21 peñones del sur, que quedaban siempre detrás de la cámara. Quedan 30. Si algún día la cámara
  puede girar, harán falta otra vez.
- Pendiente: que el usuario le dé el visto bueno.
