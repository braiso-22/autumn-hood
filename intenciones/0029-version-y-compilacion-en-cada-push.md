# Versión nueva y compilación en cada push

- Estado: hecha
- Fecha: 2026-12-24

## Qué se pidió

> haz una pipeline que cada vez que hacemos push a main se compile una nueva version en los artifacts de github y usa semver, o sea que
> tienes que hacer un hook de git que antes de hacer push cambie la versión del juego usando semver y que si no se cambió no deje hacer push

> ah pero no se subió como una release del juego por que? [...] Sí, en cada push

## Notas

- Cómo funciona: D110 de `DESIGN.md`. Se empieza en la 0.1.0.
- Funciona en GitHub desde la 0.1.0, el 2026-12-24.
- Ampliada el mismo día: además de los artifacts, cada push publica una release. La primera es la 0.1.1.
