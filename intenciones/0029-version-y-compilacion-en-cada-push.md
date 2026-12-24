# Versión nueva y compilación en cada push

- Estado: en curso
- Fecha: 2026-12-24

## Qué se pidió

> haz una pipeline que cada vez que hacemos push a main se compile una nueva version en los artifacts de github y usa semver, o sea que
> tienes que hacer un hook de git que antes de hacer push cambie la versión del juego usando semver y que si no se cambió no deje hacer push

## Notas

- Cómo funciona: D110 de `DESIGN.md`. Se empieza en la 0.1.0.
- Probado el gancho con un remoto falso y la compilación desde un clon limpio en Mac. Falta verla funcionar en GitHub, con el primer push.
