# Autumn Hood: documento de diseño

- Última revisión: 2026-12-24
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
- Los enemigos empujan y aturden un momento, pero no pueden vencer a quien juega: no hay vida ni derrota.
- Descartado: enemigos que solo pelean si se les provoca; peligro en todas partes; perder cosas o despertar en casa tras una derrota.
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

- Los enemigos son parte del camino y se pueden matar. No pueden vencer a quien juega: estorban empujando y aturdiendo.

### Objetivo y final

> ¿Hay una meta? ¿Se puede perder? ¿El juego termina o sigue abierto?

- **Meta:** descubrir qué le ha pasado a Norma, la hermana.
- **Derrota:** no se puede perder.
- **Final:** por decidir.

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
- **Qué dan:** resina para alimentar la luz, con cada parry, cada vez que se estampan y al morir. Se coge con Espacio. Todavía no hay con qué prenderla.
- **Prioridad:** imprescindible.
- **Por decidir:** qué otros bichos hay.
- **Diseño detallado:** «Bichos del bosque: el castañito» en [DESIGN.md](DESIGN.md).

### El castañito gigante

Idea para la versión 0.3.0, sin diseñar todavía: [0033](intenciones/0033-castanito-gigante.md).

- **Qué ocurre:** al volver al bosque con el farolillo ya no hay castañitos y, al ir a llegar al final, uno gigante cae del cielo. Un tronco corta la vuelta
  a casa mientras dura el combate. Por el fondo tampoco se puede seguir, porque aún no hay luz.
- **Qué se puede hacer:** luchar con él pateando las bellotas que caen cuando se enfada y golpea el suelo. A los tres golpes salta a otro sitio, y se
  repite. En la última ronda se le rompe un colmillo.
- **Cómo acaba:** no muere. Huye al bosque oscuro, el tronco se rompe y ya se puede volver a casa.
- **Qué da:** el colmillo chasqueante, que sirve para encender el farolillo con la resina.
- **Por decidir:** cuántas rondas hay, cómo ataca, qué rompe el tronco y qué pasa si se llega sin resina.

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
| | | | |

## 5. Historia

> Se puede contar entera, con el final: el documento es para quien hace el juego. Si no hay historia, dilo y borra la parte.

- **Qué ha pasado antes de empezar:** el protagonista y su hermana, Norma, viven juntos en la casita. Ella se ha marchado mientras él dormía
  fuera, junto a unas rocas, y ha dejado una carta en la puerta. El protagonista cree que se ha ido un rato.
- **La verdad:** alguien o algo se la llevó, o la obligó a irse. Por decidir quién o qué, y por qué.
- **Qué se descubre y en qué orden:**
- **Cómo termina:**
- **Cómo se cuenta:** cartas, diálogos, objetos, el propio lugar...

## 6. Personajes

| Nombre | Quién es | Qué quiere | Qué aporta al juego |
|---|---|---|---|
| Por decidir | El protagonista, el encapuchado | Por decidir | Es a quien se maneja |
| Norma | Su hermana, que ha desaparecido | Por decidir | Es el misterio |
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
| Moverse | WASD | Por decidir |
| Usar cosas y esprintar | Espacio | Por decidir |
| Patada | J | Por decidir |
| Acciones futuras | K, L y Ñ | Por decidir |
| Inventario | H | Por decidir |
| Zoom | Rueda o trackpad | Por decidir |

- **Siempre en pantalla:**
- **Solo cuando hace falta:**
- **Menús:**
- **Accesibilidad:** tamaño del texto, cambiar las teclas, no depender solo del color...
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
