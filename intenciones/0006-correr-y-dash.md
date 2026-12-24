# Correr y dash

- Estado: en curso
- Fecha: 2026-12-23

## Qué se pidió

> que si tengo el shift vaya más rápido, un 20 % y si pulso space haga un dash que tarda 2 sec en recargar

> el dash que dure 0.2 más y que se refresque cada 0.9 en vez de cada 2 y que el shift te dé 50 % extra en vez de 20 %

> haz que la velocidad por defecto sea la del shift y con shift sea 50 % más rápido, y que los pies se muevan más lentos

> quiero que nada más terminar el dash se pueda hacer otro

> con el dash quiero que mueva los pies muy rápido como si hiciera un sprint

> quiero que en vez de pulsar shift se camine a velocidad normal cuando acabas de pulsar el botón de caminar y que se pase a
> velocidad rápida cuando llevas un poquito caminado

> haz que en vez de un sprint, si mantengo pulsado el espacio, esa es la velocidad, y hay un círculo azul que se va gastando (se va borrando por
> quesitos), y cuando se gasta voy a la velocidad lenta de iniciar a andar durante 2 segundos y el círculo azul se pone en gris y no puedo
> correr; se gasta a 1/4 de círculo cada 2 sec o la subdivisión que digas, 1/8 por sec

> se recupera demasiado pronto del gris y los quesitos, hazlo más lento, el doble

> que la velocidad de gastar sea el doble de recuperar siempre, y en vez de gastar por quesitos que sea porcentaje de círculo, un poquito cada
> milisegundo

> que el círculo de estamina tenga la mitad de contenido y se rellene al doble de velocidad

> quiero que cuando está cansado el personaje por correr demasiado camine agachando la cabeza

> que se agache un poco más y se le mueva la cabeza arriba y abajo

## Notas

- Shift ya no hace nada: sustituido por la carrera automática. Elegido al implementarlo: empieza a los 0,6 s y tarda 0,4 s en
  alcanzar la velocidad rápida.

- El dash ya no existe: desde el 2026-12-23, Espacio mantenido es un sprint a 9 m/s (la rapidez que tenía el dash) con un círculo de aguante
  que se vacía poco a poco en 4 s y se rellena igual de rápido (4 s de vacío a lleno). Antes eran 8 s y 16 s.
- Al gastarlo, cuatro segundos andando a la velocidad lenta y con el círculo gris. En ese rato se rellena al mismo ritmo, así que al acabar
  está lleno.
- Elegido al implementarlo, por confirmar con el usuario: quieto no gasta; el círculo va junto a la cabeza.
- El círculo se esconde cuando está lleno, a petición del usuario.
- Amplía el movimiento de la 0005. Los números están en `configuracion/ajustes_jugador.tres`, grupo «Sprint».
- La regla está en `scripts/aguante.gd`, separada de las teclas y del personaje; el círculo, en `escenas/interfaz/circulo_de_aguante.tscn`.
- Cabeza agachada al cansarse: hecho el 2026-12-24 (D84 y D85 de `DESIGN.md`), con jadeo. Aprobado por el usuario.
