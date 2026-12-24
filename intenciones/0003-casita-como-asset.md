# Casita como asset del juego

- Estado: hecha
- Fecha: 2026-12-22

## Qué se pidió

> la casita me gustó, aunque le haría unos cambios me gusta para mantener como asset

> haz que la casa parezca de ladrillos y se vea vieja

> en la casa ponle más musgo por el tejado y la chimenea y la lámpara que esté rota pero que ilumine igual y que haya más arbusto alto cerca de
> las paredes de la casa, tipo más abandonada

## Notas

- Modelo en `assets/casita/`, shaders en `shaders/` y script de Blender en `fuentes/casita/`.
- El 2026-12-22 la versión de ladrillo viejo sustituyó a la original, con el visto bueno del usuario.
- Mejoras detectadas: puntitos de sombra en los bordes del tejado y menos triángulos (unos 64.000 con las plantas). Convendría
  separar la casa del árbol, los arbustos, el camino y el buzón, que ahora van en el mismo modelo.
- Decidido por el usuario: la parte trasera no se modela porque no se va a ver, y las ventanas son negras, como de casa vacía.
- El 2026-12-23 el árbol se separó de la casa dentro del modelo (nodo `arbol`), con la misma forma.
- Casa abandonada: más musgo en el tejado y la chimenea, farol roto que sigue alumbrando y arbustos altos junto a las paredes. El usuario la dio por
  buena el 2026-12-24. Los arbustos de los lados no tienen choque: se atraviesan.
