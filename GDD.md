# Autumn Hood: documento de diseño

- Última revisión: 2026-12-30
- Estado: borrador

> **Cómo se rellena.** Las líneas con `>` son ayudas y se borran al terminar cada parte. Lo que no esté claro se deja como `Por decidir`. La
> parte 1 va primero y entera; las demás pueden esperar. Las normas están en [normas.md](gdd/normas.md).

## 1. El juego en una página

### En una frase

Un juego de exploración en el que recorres de noche un bosque de otoño, a castañazos con lo que encuentras, para descubrir qué le ha pasado a
tu hermana.

### Sensación principal

**Calma con misterio.** Un lugar tranquilo y sin prisas, donde la intriga da ganas de seguir explorando.

- La casita y el claro son siempre seguros. Los enemigos están fuera, en el bosque, y así volver a casa se siente mejor.
- Los enemigos empujan y aturden un momento, pero no pueden vencer a quien juega. Solo se puede perder contra los jefes, y entonces la pelea empieza de nuevo.
- Descartado: enemigos que solo pelean si se les provoca; peligro en todas partes; despertar en casa tras una derrota.
- Descartado: que el misterio sea el centro y lo acogedor solo el ambiente.

### Ficha

| | |
|---|---|
| Género | Por decidir |
| Para quién es | Por decidir |
| Plataformas y controles | Por decidir |
| Cuánto dura una sesión | Por decidir |
| Cuánto dura el juego | Mediano o grande. Se empieza por una escena inicial para probar mecánicas |

### Pilares

1. **En casa siempre se está a salvo.** El claro es cálido y tranquilo, y nada malo entra en él.
2. **Cada golpe da gusto.** Suena, se nota y siempre pasa algo, aunque solo se golpee una piedra.
3. **Siempre queda algo por descubrir.** Cada salida al bosque deja una pista, un objeto o un sitio nuevo.

### Bucle de juego

```mermaid
flowchart LR
    A[Salir al bosque] --> B[Golpear y recoger] --> C[Volver a casa y fabricar] --> D[Llegar más lejos] --> A
```

Fabricar sirve para avanzar: lo que se hace en casa abre zonas nuevas y acerca a Norma, la hermana.

- Los enemigos son parte del camino y se pueden matar. Los normales no pueden vencer a quien juega: estorban empujando y aturdiendo.

### Objetivo y final

> ¿Hay una meta? ¿Se puede perder? ¿El juego termina o sigue abierto?

- **Meta:** descubrir qué le ha pasado a Norma, la hermana, y rescatarla.
- **Derrota:** solo contra los jefes. El protagonista se desmaya, despierta cerca y la pelea vuelve a empezar.
- **Final:** por decidir. Hay una idea de finales diferentes según lo malo que se haya sido: «Maldad oculta», en la parte 2.

### Referencias

| Juego, película, libro... | Qué se toma | Qué no |
|---|---|---|
| | | |

### Alcance

> Lo imprescindible es aquello sin lo que el juego no funciona. En «no entra», pon el motivo.

| Imprescindible | Importante | Si da tiempo | No entra |
|---|---|---|---|
| | | | |

**El juego está terminado cuando:**

- [ ] Por decidir

## 2. Mecánicas

> Copia este bloque por cada mecánica. Aquí va qué hace y para qué; las clases y las secuencias van en `DESIGN.md`.

### Patada

- **Qué se puede hacer:** dar patadas a las cosas y a los bichos.
- **Para qué está:** es el golpe del juego. Ayuda al segundo pilar: cada golpe da gusto.
- **Cómo responde el juego:** suena un castañazo y lo golpeado reacciona. Cuanto más rápido se va, más fuerte es.
- **Límites:** no se puede con un diálogo abierto. Sí en marcha y al aire.
- **Ejemplo:** en el claro hay una pelota de tela que cosió Norma. Le das una patada y sale disparada con un castañazo.
- **Prioridad:** imprescindible.
- **Por decidir:** qué más se puede golpear.
- **Diseño detallado:** «Patada y pelota de tela» en [DESIGN.md](DESIGN.md).

### Bichos del bosque

- **Qué se puede hacer:** matarlos a patadas. El primero es el castañito, un escarabajo gordo y gruñón que avisa y embiste: se le gana con
  castañazos a la carrera, y si se estampa queda a tiro.
- **Para qué está:** el bosque impone, y volver al claro da alivio. Ayuda al primer pilar.
- **Cómo responde el juego:** si te dan, te empujan y te quedas aturdido un momento. Nada más: no se pierde vida ni objetos.
- **Límites:** nunca entran en el claro ni salen de su zona. A los pocos segundos de morir sale otro.
- **Qué dan:** resina para alimentar la luz, con cada parry, cada vez que se estampan y al morir. Se coge con la E. Todavía no hay con qué prenderla.
- **Prioridad:** imprescindible.
- **Por decidir:** qué otros bichos hay.
- **Diseño detallado:** «Bichos del bosque: el castañito» en [DESIGN.md](DESIGN.md).

### El castañito gigante

Para la versión 0.3.0, hecho y a falta del aspecto definitivo. Intención [0033](intenciones/0033-castanito-gigante.md).

- **Qué ocurre:** al volver al bosque con el farolillo ya no hay castañitos y, al ir a llegar al final, uno gigante cae del cielo. Un tronco corta la vuelta
  a casa mientras dura el combate. Por el fondo tampoco se puede seguir, porque aún no hay luz.
- **Qué se puede hacer:** luchar con él pateando a la carrera las bellotas que caen cuando golpea el suelo. Cada ronda son tres
  bellotazos, y entre una y otra salta a otro sitio. Hay de una a tres rondas, según lo malo que se haya sido (ver «Maldad oculta»).
- **Cómo responde el juego:** si te da él o una bellota, caes de culo y se ríe. A las cinco caídas te desmayas, a las tres si has sido malo, y si
  no has matado a nadie, nunca. Sus embestidas también te quitan resina. Las vidas que le quedan se ven arriba, como
  castañas, y las tuyas, abajo, como hojas de otoño. En la última ronda, salvo que no hayas matado a nadie, se le ponen los ojos rojos y va más rápido. Con cada bellotazo suelta resina, así que nadie se queda sin ella.
- **Cómo acaba:** pierde un colmillo y huye al bosque oscuro. Si se ha sido malo, se queda panza arriba, cae una bomba del cielo y hay que patearla contra
  él. En los dos casos el tronco se rompe y ya se puede volver a casa.
- **Después:** si ha huido, vuelven los castañitos. Si ha muerto, los que quedaban se van volando a lo oscuro y
  el bosque se queda vacío.
- **Qué da:** el colmillo chasqueante, que sirve para encender el farolillo con la resina.
- **Qué abre:** el personaje enciende el farolillo, entra en lo oscuro y sale a la ruta 2, que lleva al cruce del pueblo.
- **Por decidir:** quién ha tirado la bomba, si es que se cuenta.
- **Diseño detallado:** «El castañito gigante» en [DESIGN.md](DESIGN.md).

### Maldad oculta

Intención [0035](intenciones/0035-maldad-oculta-y-finales.md). Lo del bosque está decidido para la 0.3.0, en «Maldad oculta» de [DESIGN.md](DESIGN.md). **Lo
demás son ideas al aire y puede cambiar.**

- **Qué es:** el juego recuerda lo malo que se ha sido. Cada bicho muerto suma un punto de maldad. Apartarlos con parries o esperar a que se estampen, y
  coger así la resina, no suma nada.
- **Nunca se ve:** quien juega sabe lo que ha hecho, pero no que se cuenta. Solo lo nota en lo que pasa después. La referencia es Undertale.
- **En el bosque (decidido):** sin muertes, la pelea con el castañito gigante es más fácil; con una o dos, la normal; con tres o más se enfada, es más
  difícil y hay que matarlo. Quien no mata, o no quiere pelear o le cuesta, y se le ayuda.
- **Pista (decidido):** con cada muerte se oye un gruñido lejano en lo oscuro, cada vez más cerca.
- **En cada escena se empieza de cero:** habrá muchas, y en todas se puede ser bueno o malo. En la siguiente nadie conoce al protagonista, pero dentro de
  una misma escena no hay vuelta atrás.
- **El total solo sube:** los puntos de escenas anteriores no se quitan.
- **Sin ruta genocida:** siempre salen más bichos y siempre se puede matar más. Solo hay camino pacífico, neutro o malvado, y ninguno queda cerrado para el
  resto del juego.
- **Al final:** una línea del tiempo enseña lo que se hizo en cada escena, y el final cambia según se haya sido bueno o malo.
- **Última decisión:** puede haber una que no borre nada de lo anterior. Por ejemplo, salvarse y dejar morir a otro, o sacrificarse para salvarlo.
- **Sugerencia de Claude, sin confirmar:** cruzar el historial con la última decisión, y que salgan cuatro finales: bueno siempre, malo que se arrepiente,
  bueno que cae y malo hasta el final.
- **Por decidir:** el límite de las demás escenas, cómo acaba la pelea con el gigante si no se le mata, a quién se salva en la
  última decisión y cuántos finales hay.

### Recolectar y fabricar

- **Qué se puede hacer:** recoger cosas y convertirlas en otras. Lo primero es una luz: el farolillo se encuentra vacío en casa, y lo que se prepara es cómo encenderlo.
- **Para qué está:** abre zonas nuevas, y así ayuda al tercer pilar: siempre queda algo por descubrir.
- **Prioridad:** imprescindible.
- **Decidido:** la resina de los castañitos alimenta la luz, que solo se gasta en lo oscuro. Se prende con el colmillo del castañito gigante.
- **Por decidir:** qué más se recoge y dónde se fabrica.

## 3. Progreso

> Qué cambia entre la primera hora y la última: zonas, objetos, capacidades, relaciones. ¿Qué empuja a seguir?

Por decidir

## 4. Mundo

> Dónde y cuándo ocurre, qué reglas tiene y qué lo hace distinto.

- **Lugar y época:**
- **Ambiente:**
- **Paso del tiempo:** ¿hay día y noche, estaciones?

| Zona | Qué hay | Para qué sirve | Cómo se llega |
|---|---|---|---|
| El claro y la casita | La pelota, la carta y la llave | Refugio y principio | Se empieza aquí |
| El tramo de goles | Tres campos para marcar goles con bellotas desde el camino, y castañitos que felicitan | Cogerles cariño antes de pelear, y conseguir resina sin pegar a nadie | Por detrás de la casita |
| El camino del bosque | Castañitos, el gigante y lo oscuro | Pelear y conseguir luz | Desde el tramo de goles |
| El pueblo, a medias | Una plaza con fuente y tres caminos en cruz, en noche de mercado, con cinco vecinos | Preguntar por Norma y juntar tres pistas | Por un desvío a la derecha de la ruta 2 |
| La ruta 2 | Un camino a oscuras y tranquilo, y el cruce del pueblo, con un farol roto y cáscaras de huevo | Une el camino del bosque, el pueblo y el bosque oscuro | Al final del camino del bosque |
| El bosque oscuro, sin hacer | Por decidir | Es adonde se llevaron a Norma | Al final de la ruta 2 |

Después del pueblo la búsqueda sigue en el bosque oscuro.

## 5. Historia

> Se puede contar entera, con el final: el documento es para quien hace el juego. Si no hay historia, dilo y borra la parte.

- **Qué ha pasado antes de empezar:** el protagonista y su hermana, Norma, viven juntos en la casita. Ella se ha marchado mientras él dormía
  fuera, junto a unas rocas, y ha dejado una carta en la puerta. El protagonista cree que se ha ido un rato.
- **La verdad:** Norma fue a comprar huevos al pueblo, que estaba en noche de mercado, y allí la secuestraron dos tipos, que se la llevaron al bosque oscuro. Por decidir quiénes son, y por qué.
- **Qué se descubre y en qué orden:** el protagonista se despierta de noche y Norma aún no ha vuelto. Cruza el bosque hasta el pueblo, pregunta si la han
  visto y qué ha pasado, y sigue buscándola más allá hasta que la rescata.
- **Cómo termina:** por decidir. Ideas en «Maldad oculta», en la parte 2.
- **Cómo se cuenta:** cartas, diálogos, objetos, el propio lugar...

## 6. Personajes

| Nombre | Quién es | Qué quiere | Qué aporta al juego |
|---|---|---|---|
| Por decidir | El protagonista, el encapuchado | Por decidir | Es a quien se maneja |
| Norma | Su hermana, pelirroja y con pecas, secuestrada en el pueblo | Por decidir | Es el misterio, y a quien hay que rescatar |
| Los dos tipos | Quienes secuestraron a Norma | Por decidir | Por decidir |
| Los vecinos | Cinco personas del pueblo, con caras de caricatura | Por decidir | Dan las pistas y piden favores |
| Castañitos | Bichos del bosque, unos escarabajos gordos y gruñones, sin relación con la historia | Por decidir | Son los enemigos |

## 7. Arte

- **Estilo en una frase:**
- **Colores y luz:**
- **Cámara:**
- **Referencias:** imágenes o enlaces
- **Lo que no debe parecer:**

## 8. Sonido

- **Música:** cuándo suena y qué transmite
- **Ambiente:**
- **Efectos importantes:** los que dan información

## 9. Interfaz y controles

> Qué se ve en pantalla, cuándo aparece y con qué se maneja.

| Acción | Teclado y ratón | Mando |
|---|---|---|
| Moverse | WASD | Stick izquierdo o cruceta |
| Usar cosas | E | Derecho del rombo |
| Esprintar | Espacio | Izquierdo del rombo |
| Patada | Clic izquierdo | Abajo del rombo |
| Acciones futuras | Por decidir | Por decidir |
| Inventario | H | Arriba del rombo |
| Zoom | Rueda, trackpad, + y − | Los de atrás |
| Pausa | Escape | Start |

- **Siempre en pantalla:**
- **Solo cuando hace falta:**
- **Menús:** uno al abrir el juego y el mismo con Escape, con la partida parada: empezar o seguir, controles, sonido y salir
- **Accesibilidad:** tamaño del texto, cambiar las teclas (hecho), no depender solo del color...
- **Idiomas:**

## 10. Hitos

> Tres o cuatro. Cada uno es una versión que se puede jugar y enseñar.

| Hito | Qué se puede hacer en él | Cómo se sabe que está |
|---|---|---|
| La pelota del claro | Dar patadas a la pelota de tela en el claro actual | Apetece seguir dándole aunque no sirva para nada |
| Escena de pruebas | Pelear con castañitos en un camino del bosque, en una escena aparte. Después, recolectar y encender una luz | Por decidir |
| 0.3.0: el castañito gigante | Luchar con él, conseguir su colmillo y encender el farolillo | Por decidir |

## 11. Riesgos y preguntas abiertas

> Lo que más dudas da, y cómo se puede salir de dudas pronto.

| Duda o riesgo | Cómo se comprueba |
|---|---|
| | |
