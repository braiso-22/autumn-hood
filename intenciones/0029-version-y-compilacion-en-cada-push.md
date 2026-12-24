# Compilar y publicar una release al cambiar la versión

- Estado: en curso
- Fecha: 2026-12-24

## Qué se pidió

> haz una pipeline que cada vez que hacemos push a main se compile una nueva version en los artifacts de github y usa semver, o sea que
> tienes que hacer un hook de git que antes de hacer push cambie la versión del juego usando semver y que si no se cambió no deje hacer push

> ah pero no se subió como una release del juego por que? [...] Sí, en cada push

> en vez de cada push que sea una nueva release que sea que cada vez que cambiamos el numero de version se haga una nueva release, así puedo
> subir commits sin preocuparme de saturar las pipelines de build y las releases y entonces cambiamos el hook de git a un hook de claude que
> detecte que cada vez que quiere subir cambios tiene que mirar si queremos subir una versión o si son cambios temporales solo para guardar
> historico

## Notas

- Cómo funciona: D110 y D111 de `DESIGN.md`.
- La 0.1.0 salió solo en los artifacts y la 0.1.1 fue la primera release, las dos el 2026-12-24, cuando aún se compilaba en cada push.
- Falta ver en GitHub la primera versión que salga con este sistema.
