# Casita como asset del juego

- Estado: en curso
- Fecha: 2026-12-22

## Qué se pidió

> la casita me gustó, aunque le haría unos cambios me gusta para mantener como asset

> haz que la casa parezca de ladrillos y se vea vieja

## Notas

- Modelo en `assets/casita/`, shaders en `shaders/` y script de Blender en `fuentes/casita/`.
- El 2026-12-22 la versión de ladrillo viejo sustituyó a la original, con el visto bueno del usuario.
- Mejoras detectadas: puntitos de sombra en los bordes del tejado y menos triángulos (unos 64.000 con las plantas). Convendría
  separar la casa del árbol, los arbustos, el camino y el buzón, que ahora van en el mismo modelo.
- Decidido por el usuario: la parte trasera no se modela porque no se va a ver, y las ventanas son negras, como de casa vacía.
- El 2026-12-23 el árbol se separó de la casa dentro del modelo (nodo `arbol`), con la misma forma.
