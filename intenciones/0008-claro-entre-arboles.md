# Claro entre árboles con el borde redondeado

- Estado: en curso
- Fecha: 2026-12-23

## Qué se pidió

> pon árboles, no en los bordes invisibles sino un poco más apartados para que la persona se vea y no le tape el árbol, y haz el
> borde algo redondeado, no un rectángulo que no parece nada natural

> pon arbustos entre todos los árboles justo donde esté el borde real, porque si no da rabia no poder caminar entre los árboles por un
> borde invisible

> acerca todos los árboles más a la línea de arbustos, que estén tocando, incluido en la parte sur; quiero ver cómo queda

> aleja los del sur solo un metro de los arbustos y haz transparentes los árboles con un entramado como de cómic solo cuando pase por
> detrás de ellos; en el resto del mapa está bien la posición de los árboles

> me gustan cómo están los árboles de la derecha que tapan más el muro de arbustos, ponlos así también por la izquierda y rellena el bosque más de arbustos, que se ve poco poblado, y haz algún árbol como más alto para que parezca un bosque antiguo, no uno artificial

## Notas

- Amplía la escena de la 0005.
- Hecho el 2026-12-23: 94 árboles de tres tipos (`escenas/arboles/`, generados con `fuentes/arboles/arboles.py`) y borde curvo
  (`scripts/borde.gd`), que sigue la curva del nodo `Borde` y se edita en Godot moviendo sus puntos.
- Comprobado en 168 puntos del borde que ningún árbol tapa al personaje. Por delante están a 4,7 m o más: más cerca lo taparían, porque
  la cámara mira desde ese lado. Si se mueve el borde o un árbol, hay que volver a mirarlo.
- Los árboles no tienen choque, porque quedan fuera de la zona por la que se camina.
- Hecho el 2026-12-23: arbustos por todo el borde real, algunos con flores, y otros sueltos entre los árboles. Los planta
  `scripts/seto.gd` siguiendo la misma curva que el muro, así que marcan siempre el límite aunque cambie la forma del claro. Son bajos
  para no tapar al personaje: como mucho le cubren los pies.
- Prueba del 2026-12-23: árboles pegados a los arbustos por todo el contorno (los troncos a entre 1,1 y 1,6 m del borde). Por el norte y
  los lados funciona; por el sur las copas tapan al personaje del todo en muchos puntos, hasta unos 2 m hacia dentro del claro o más.
- Decidido por el usuario: los árboles pegados a los arbustos, menos los del sur, que van un metro más atrás; y trama de cómic en el
  árbol que tape al personaje, solo mientras pasa por detrás.
- Hecho el 2026-12-23: `scripts/trama_al_tapar.gd` pone la trama a lo que esté en el grupo `se_transparenta` y use un material con
  `shaders/trama.gdshaderinc`. Incluye el árbol de la casita, que ahora va aparte dentro de su modelo. La sombra no cambia.
- Bosque antiguo, hecho el 2026-12-23: la primera fila de la izquierda copia en espejo la de la derecha, y el peñasco que abría ahí un hueco
  pasó detrás. Diez árboles viejos (`roble_viejo` y `abeto_viejo`, de unos 8 m), y los de las filas de atrás varían de tamaño y se inclinan un poco.
- `scripts/sotobosque.gd` llena el suelo del bosque con unos 300 arbustos; densidad, tamaños y calvas se ajustan en el nodo `Sotobosque`.
- Los árboles viejos no van en el sur, porque quedarían delante de la cámara.
- Pendiente: que el usuario le dé el visto bueno.
