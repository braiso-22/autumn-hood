# Patada fuerte cargada, sin correr

- Estado: hecha
- Fecha: 2026-12-25

## Qué se pidió

> viendo jugar a alguien malillo como mi padre que no sabe ni usar bien wasd me fijé que un problema que incluso jugadores menos casual podrían
> tener es que tienes que estar en movimiento para dar una patada fuerte, entonces lo que quiero es que si mantienes pulsado quieto muevas para
> atrás la pierna y cargues la patada fuerte y si pulsas j das la patada fuerte sin correr, si no da a nadie suena el viento pero rasposo con mas
> fuerza

> vale, pero tiene que gastar de la estamina

> ahora el ataque cargado te obliga a esperar a la animación de la pierna para atrás y no me gusta eso, prefiero que cuando des un castañazo te
> quite 1/8 de la estamina y que no te obligue a esperar la animación y lo puedas hacer tan rápido como puedas, mejora la jugabilidad, si mantienes
> pulsado el ataque sin darle a patada entonces que si haga la animación completa para atrás

> cuando me golpea un castañito si estaba manteniendo la patada la pierdo quiero que no se pierda la pulsación para que cuando se termina el stun
> pueda patear castañazo

> quiero que patear enemigos o cosas duras gaste el doble de stamina

> cuando corres contra una pared fija te detecta que corres y sigue gastando estamina aunque no te mueves y no te deja dar castañazo, debería no contar como
> movimiento y dejarte dar castañazos [...] solo es cuando no te mueves, si vas en diagonal sí que te mueves

## Notas

- Para que quien no se maneja con WASD también pueda dar castañazos. Amplía la patada de la 0017.
- Amplía la D24 de `DESIGN.md`: la fuerza ya no depende solo de la velocidad.
- Decidido por el usuario el 2026-12-25: quieto, se mantiene la tecla de correr y se chuta con la de patear, sean las que sean según los ajustes. Al
  moverse se pierde la carga, y lo enseña el susurro de combinar, con otra frase.
- Diseño en `DESIGN.md` (D178 a D183). Implementado el 2026-12-25, con el gasto de aguante, y comprobado en el juego. Aprobado por el usuario ese mismo día.
- El 2026-12-26, tras jugarlo: el castañazo sale al instante, se encadena y gasta 1/8 del aguante (D182, D183 y D236). Lo gastan todos, también
  esprintando y al aire, y mantener la pierna atrás ya no gasta. Aprobado por el usuario ese mismo día.
- El 2026-12-26: si lo derriban, la pulsación de correr no se pierde, y al levantarse puede dar el castañazo (D183). Hecho, a falta de que lo apruebe.
- El 2026-12-26: el castañazo gasta el doble, 1/4 del aguante, contra castañitos y cosas duras (D182). Aprobado por el usuario ese mismo día.
- El 2026-12-26: empujar de frente contra algo cuenta como estar quieto (D254). Aprobado por el usuario ese mismo día.
