# Pestañeo del personaje

- Estado: hecha
- Fecha: 2026-12-23

## Qué se pidió

> haz que los ojos pestañeen cada poco rato

## Notas

- Afecta al personaje (0004). Se aprecia sobre todo con el zoom a la cara (0012).
- `scripts/pestaneo.gd` anima el parámetro `abierto` que ya tenía el shader de la cara. Los tiempos se ajustan en el nodo `Pestaneo` de
  `escenas/encapuchado.tscn`.
