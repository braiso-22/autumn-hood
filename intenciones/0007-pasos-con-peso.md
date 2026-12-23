# Pasos con peso: sin derrape y con sonido

- Estado: hecha
- Fecha: 2026-12-23

## Qué se pidió

> no se siente muy bien, se siente como si el personaje derrapase, creo que le faltan sonidos con cada paso

> quiero un sonido más relajante para los pasos, suena muy a madera rota o a plástico, algo más hierba

> me gusta el A para suelo que sea arenoso, pero para hierba me gusta el C, incluso algo más suave aún

> quiero que cada paso del personaje sea el sonido más corto y menos ruido, suena mucho a sintetizador

> eran mejores los anteriores

> prueba que la onda que usamos ahora dure hasta 250 en vez de 420 y que sea un poco más baja

> los pasos no sé si se puede hacer que suenen como en un sitio más abierto

> me gustó el sonido de claro con aire

## Notas

- Amplía el movimiento de la 0005 y la 0006. Los pies deben seguir yendo lentos, como pidió el usuario: se alarga la zancada en vez
  de acelerar los pasos.
- Hecho: la animación de andar es un trote en el que el pie apoyado queda clavado en el suelo; frenada y giro con `agarre`; y un
  sonido por pisada (`scripts/pasos.gd`, seis variantes de hierba generadas con `fuentes/sonidos/pasos.py`).
- Los primeros pasos sonaban a madera rota y a plástico: rehechos sin crujidos ni golpe con tono, solo roce suave.
- Decidido por el usuario: para la hierba, la versión C (hierba alta) algo más suave; para suelos arenosos, la A (roce suave). La A
  está guardada en `assets/sonidos/pasos_arena.tres` sin usar, porque aún no hay ningún suelo arenoso. Cuando lo haya, falta diseñar
  cómo sabe el personaje qué suelo pisa.
- Descartado: pasos de 0,1 s hechos de muchas briznas sueltas, en tres versiones. Al usuario le gustaban más los de antes, y se han
  recuperado, acortando la cola de 0,42 a 0,25 s y bajándolos 3 dB. Su entrada suave no ha cambiado.
- Elegido por el usuario: los mismos, más brillantes y con lo que devolverían los árboles de alrededor, para que suenen a sitio abierto. El eco va
  dentro del sonido; si un día hay interiores o cuevas, habrá que llevarlo al lugar.
- Aprobados por el usuario. Queda para más adelante: suena siempre a hierba, también sobre las losas y los escalones.
