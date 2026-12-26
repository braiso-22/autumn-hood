# Colisiones suaves: resbalar por las paredes sin atascarse

- Estado: hecha
- Fecha: 2026-12-25

## Qué se pidió

> quiero cambiar para la 0.3.2 las colisiones en general, del claro por ejemplo si voy contra una pared tiene mucha fricción o si voy contra las
> rocas u arboles en el camino del bosque también me quedo atascado, haz pruebas para ver como me gusta

> me gusta el 4 pero solo para los bordes de los escenarios

> [los árboles y las rocas] Que resbalen (3)

> dentro de casa quiero que lo de deslizarse por paredes no se haga, porque intento patear los muebles y me mira para otro lado

## Notas

- Para la versión 0.3.2. Primero, pruebas para que el usuario elija.
- Causa, medida el 2026-12-25: al rozar una pared, `Jugador` toma la velocidad que le queda tras el choque como punto de partida y le vuelve a quitar
  lo que va de lado. En diagonal contra un muro se queda en 0,4 m/s de 3,8. De frente contra un tronco o una roca, se para aunque esté casi en la esquina.
- Cuatro variantes para elegir, en una copia aparte del proyecto: 1 como está, 2 sin roce, 3 resbala sin perder rapidez y 4 además rodea lo que
  tenga de frente.
- Elegidas la 4 para los bordes y la 3 para lo demás. Diseño en `DESIGN.md` (D192 a D196). Implementado y aprobado por el usuario el 2026-12-25.
- El 2026-12-26: dentro de casa ya no resbala (D248). Hecho, a falta de que lo apruebe.
