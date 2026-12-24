# Menú de inicio y controles que se pueden cambiar

- Estado: hecha
- Fecha: 2026-12-24

## Qué se pidió

> quiero que antes de empezar haya un menú con una panoramica girando borrosa que arriba ponga empezar partida, abajo salir y en el medio
> controles y que los controles ponga la lista de awsd hj y zoom +- individualmente para poder cambiar las teclas porque por ejemplo a Yle y
> Adri le gustaría que pueda dar castañazo con click en vez de con la J

> separa correr y usar y permite duplicadas pero saliendo con el borde rojo en las opciones

> en los ajustes de controles crea un botón que sea "ajustes del creador" que pone el correr y el recoger objetos en la misma tecla de espacio y el
> atacar en la J, el por defecto que sea pegar con el click y el recoger objetos con la E y correr con el espacio

## Notas

- Orden del menú: empezar partida, controles, salir. De fondo, una panorámica del juego que gira, borrosa.
- En controles, cada acción va por separado y se le puede poner otra tecla o un botón del ratón.
- Para qué sirve: que cada uno juegue con lo que le resulte cómodo, por ejemplo dar la patada con un clic.
- Decidido (D162 a D166): se empieza con un fundido a negro, el Espacio también se puede cambiar y Escape abre el
  mismo menú con la partida en marcha.
- Propuesta de `DESIGN.md` aprobada el 2026-12-24.
- Implementado, probado también en la web y aprobado por el usuario el 2026-12-24.
- Correr iba de serie con Mayús, elegido por Claude: si siguiera en el Espacio, las dos saldrían en rojo desde el principio.
- A mitad de la implementación pidió separar usar y correr, que antes iban los dos en el Espacio, y que las teclas repetidas se permitan en vez de intercambiarse.
- El 2026-12-24 cambian las teclas de serie (D175) y se añade «Ajustes del creador» (D176). Implementado y aprobado por el usuario.
