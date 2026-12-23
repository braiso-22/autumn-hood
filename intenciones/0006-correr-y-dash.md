# Correr y dash

- Estado: hecha
- Fecha: 2026-12-23

## Qué se pidió

> que si tengo el shift vaya más rápido, un 20 % y si pulso space haga un dash que tarda 2 sec en recargar

> el dash que dure 0.2 más y que se refresque cada 0.9 en vez de cada 2 y que el shift te dé 50 % extra en vez de 20 %

> haz que la velocidad por defecto sea la del shift y con shift sea 50 % más rápido, y que los pies se muevan más lentos

> quiero que nada más terminar el dash se pueda hacer otro

> con el dash quiero que mueva los pies muy rápido como si hiciera un sprint

> quiero que en vez de pulsar shift se camine a velocidad normal cuando acabas de pulsar el botón de caminar y que se pase a
> velocidad rápida cuando llevas un poquito caminado

## Notas

- Shift ya no hace nada: sustituido por la carrera automática. Elegido al implementarlo: empieza a los 0,6 s y tarda 0,4 s en
  alcanzar la velocidad rápida.

- Amplía el movimiento de la 0005. Los números están en `configuracion/ajustes_jugador.tres`.
- Elegido al implementarlo, por confirmar con el usuario: el dash recorre 3,6 m en 0,4 s (al alargarlo se mantuvo la rapidez), va hacia donde se pulsa (o hacia donde
  mira si está parado).
- La recarga es ahora 0; el ajuste se conserva por si se quiere volver a poner.
- La regla del dash está en `scripts/dash.gd`, separada de las teclas y del personaje.
