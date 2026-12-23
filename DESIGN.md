# Diseño de Autumn Hood

Decisiones acordadas, numeradas, con su porqué y lo que se descartó.

## Zoom a la cara

Intención: [0012](intenciones/0012-zoom-a-la-cara.md). Estado: implementado y probado por el usuario.

Con el personaje parado, la rueda del ratón o el trackpad acercan la cámara desde la vista de juego hasta su cabeza y sus hombros.
Al echar a andar, la cámara vuelve sola.

### Decisiones

**D1. El zoom es continuo.** Se queda donde se deje, también a medio camino. Al acercarse, la cámara baja: lejos mira desde arriba y
cerca queda a la altura de la cara.
- Porqué: permite elegir el encuadre, y la rueda y el trackpad ya son gestos graduales.
- Descartado: dos posiciones fijas; zoom libre que al soltar se va al extremo más cercano.

**D2. El zoom no gira a nadie.** La cámara sigue siempre al sur y el personaje se queda como esté. De espaldas se le ve la capucha.
- Porqué: el zoom solo mueve la cámara, y WASD no cambia de sentido.
- Descartado: que el personaje se vuelva hacia la cámara; que la cámara lo rodee, que además enseñaría la parte sur del claro, sin
  plantar porque nunca se ve.

**D3. Solo hay zoom con el personaje parado.** Al echar a andar, la cámara vuelve suavemente a la vista de juego, y los gestos que se
hagan en marcha no hacen nada. Al pararse no se recupera el zoom que había.
- Porqué: nunca se camina sin ver por dónde se va, y el gesto y la vuelta no tiran cada uno para un lado.
- Descartado: caminar con el zoom puesto; que vuelva solo al correr; que en marcha se acerque un poco mientras dure el gesto.

**D4. Valen la rueda, pellizcar y deslizar con dos dedos arriba o abajo.**
- Porqué: deslizar es el equivalente de la rueda y pellizcar es el gesto habitual para ampliar.
- Descartado: aceptar solo uno de los dos gestos del trackpad.

**D5. Al máximo se ven la cabeza y los hombros**, con algo de bosque alrededor.
- Porqué: de espaldas también queda un buen encuadre, y no se fuerza el detalle del modelo.
- Descartado: solo la cara; medio cuerpo.

**D6. Con un diálogo abierto el zoom funciona igual.**
- Porqué: durante un diálogo el personaje está parado, así que lo cubre D3 sin otra regla.
- Descartado: bloquearlo hasta cerrar el diálogo.

**D7. La regla va aparte de la cámara**, como `Aguante`. `Zoom` decide cuánto zoom hay y no sabe de gestos ni de nodos;
`AjustesCamara` guarda los números; `CamaraSeguimiento` lee los gestos y se coloca.
- Porqué: separa regla y presentación, y los números se ajustan probando el juego.
- Descartado: llevarlo todo en `CamaraSeguimiento`.

### Clases

```mermaid
classDiagram
    class CamaraSeguimiento {
        <<Camera3D>>
        +Jugador objetivo
        +AjustesCamara ajustes
    }
    class Zoom {
        <<RefCounted>>
        +cuanto() float
        +acercar(cantidad)
        +avanzar(delta, parado)
    }
    class AjustesCamara {
        <<Resource>>
        encuadre de cerca
        sensibilidad de cada gesto
        suavidad al acercar y al volver
    }
    class Jugador {
        <<CharacterBody3D>>
        +parado() bool
    }
    CamaraSeguimiento *-- Zoom
    CamaraSeguimiento --> AjustesCamara
    CamaraSeguimiento --> Jugador : sigue
    Zoom --> AjustesCamara
```

- `cuanto()` va de 0, vista de juego, a 1, cabeza y hombros. La cámara solo mezcla las dos vistas con ese número.
- La vista de juego sigue siendo la que tenga la cámara en la escena; la de cerca sale de `AjustesCamara`.
- `parado()` es nuevo en `Jugador`: ni se está pulsando moverse ni se desplaza. Por eso `objetivo` pasa de `Node3D` a `Jugador`.

### Un gesto y la vuelta

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant C as CamaraSeguimiento
    participant Z as Zoom
    participant J as Jugador
    P->>C: rueda, pellizco o dos dedos
    C->>Z: acercar(cantidad)
    loop cada paso de física
        C->>J: parado()
        C->>Z: avanzar(delta, parado)
        alt parado
            Z->>Z: se acerca suavemente a lo pedido
        else andando
            Z->>Z: olvida lo pedido y vuelve hacia 0
        end
        C->>Z: cuanto()
        C->>C: mezcla la vista de juego y la de cerca
    end
```

### Lo que hizo falta al implementarlo

- **Encuadre a medio camino:** lo que el personaje se aparta del centro de la pantalla se mide en proporción a la distancia. En metros, se
  hundía hacia el borde de abajo al acercarse.
- **Trama:** los puntos se van haciendo más pequeños en lo que está a menos de 4,5 m de la cámara y desaparecen a 2 m. Sin eso, en el borde
  sur la cámara se metía en un árbol y la trama llenaba la pantalla.
- **Círculo de aguante:** se aparta del personaje en metros y no en píxeles, para que de cerca no le caiga encima. En la vista de juego
  queda donde estaba.
- **Gestos del trackpad:** al simularlos, Godot 4.8 entrega cada uno dos veces (la rueda no). Se compensa con la sensibilidad en `AjustesCamara`.
- El fondo del bosque y el horizonte aguantan bien con la cámara baja.

## Llave entre las rocas

Intención: [0013](intenciones/0013-llave-entre-las-rocas.md). Estado: implementado y aprobado por el usuario.

En uno de los montones de rocas del patio brilla algo. Al cogerlo, el juego se oscurece y aparece la imagen de una llave antigua, como en
los juegos clásicos de misterio.

### Decisiones

**D8. La llave está en el montón del sureste**, entre las dos rocas juntas de abajo a la derecha, desde el principio de la partida.
- Porqué: queda lejos de la casa y del buzón, así que hay que explorar. Quien la encuentre antes de leer el buzón no se salta nada.
- Descartado: el montón del oeste, más cerca; que aparezca solo tras leer el mensaje.

**D9. El destello se ve desde unos metros**, más suave que a mano. La tecla Espacio solo sale al llegar a su lado.
- Porqué: es una pista, y sin ella habría que ir probando rocas a ciegas.
- Descartado: verlo solo al lado, como estaba entonces el buzón; verlo desde todo el patio.

**D10. Es una llave antigua de latón envejecido con la cabeza en forma de hoja de otoño calada.**
- Porqué: le da un sello propio al juego.
- Descartado: la clásica de tres anillas; una con filigrana y piedra engarzada.

**D11. La imagen parte de un modelo 3D y se acaba como una ilustración a tinta y acuarela**: línea marrón oscura en el borde y en las
formas de dentro, color de aguada y sombras rayadas. La llave va en diagonal. En el juego solo está la imagen, en 2D y quieta; el modelo se
queda en `fuentes/`.
- Porqué: es el acabado más parecido a las ilustraciones de los juegos clásicos de misterio, y casa con el papel de la interfaz.
- Elegida por el usuario entre seis ángulos y ocho acabados, comparados dentro del juego.
- Descartado: metal ilustrado (la primera versión, en `fuentes/llave/llave_v1.png`); anime, cómic, anime de noche, pegatina y la mezcla de
  tinta y noche; la llave tumbada, de pie o en escorzo; la llave en 3D girando.

**D12. Al cogerla hay una escena de hallazgo**: el juego se oscurece, la llave sale grande en el centro con rayos de luz suaves detrás, y
el cuadro de texto de siempre dice qué se ha encontrado. Suena una melodía corta de caja de música.
- Porqué: encontrar algo tiene que sentirse como un premio.
- Descartado: una ficha de papel; una imagen mediana sobre el diálogo sin oscurecer; un tintineo; sin sonido.

**D13. Por ahora la llave solo se recuerda.** El destello desaparece y el juego sabe que se lleva, sin inventario en pantalla.
- Porqué: la puerta tiene que decidirse aparte, y así ya podrá preguntar por la llave.
- Descartado: abrir ya la puerta, que no tiene interior; no recordar nada.

**D14. Los objetos son datos y la mochila es una regla.** `Objeto` es un recurso, y la llave es uno. `Mochila` sabe qué se lleva y no
conoce nodos ni pantallas, como `Aguante`.
- Porqué: el siguiente objeto será otro recurso, sin código nuevo.
- Descartado: una escena solo para la llave y un «tiene_llave» en el jugador.

**D15. El color del destello dice qué se puede hacer**: amarillo en lo que se coge y blanco en lo que se acciona, como el pomo de la puerta.
- Porqué: se distingue de lejos un objeto que llevarse de algo que usar.
- Descartado: el mismo color para todo.

### Clases

```mermaid
classDiagram
    class Objeto {
        <<Resource>>
        +String nombre
        +Texture2D imagen
        +Dialogo hallazgo
    }
    class Mochila {
        <<RefCounted>>
        +guardar(objeto)
        +tiene(objeto) bool
    }
    class Recogible {
        <<Node>>
        +Objeto objeto
        +coger()
        recogido(objeto)
    }
    class Interactuable {
        <<Area3D>>
        +float se_ve_desde
        +Color color_del_destello
        usado()
    }
    class EscenaDeHallazgo {
        <<Control>>
        +mostrar(objeto)
    }
    Jugador *-- Mochila
    Mochila o-- Objeto
    Interactuable *-- Recogible : hijo
    Recogible --> Objeto
    EscenaDeHallazgo ..> Objeto
    EscenaDeHallazgo --> CuadroDeDialogo : texto
```

- `se_ve_desde` es la distancia a la que ya se ve el destello. A cero, solo se ve a mano.

### Coger la llave

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant I as Interactuable
    participant R as Recogible
    participant J as Jugador
    participant H as EscenaDeHallazgo
    participant C as CuadroDeDialogo
    P->>I: Espacio junto a las rocas
    I->>R: usado
    R->>J: recogido(llave)
    J->>J: la guarda en la mochila
    R->>H: recogido(llave)
    R->>I: lo quita del mundo
    H->>H: oscurece, muestra la imagen y suena la melodía
    H->>C: abrir(texto del hallazgo)
    C-->>J: ocupado mientras se lee
    P->>C: Espacio
    C-->>H: cerrado
    H->>H: se desvanece
```

## Carta en la puerta y llamar con los nudillos

Intención: [0014](intenciones/0014-puerta-y-carta.md). Estado: implementado y aprobado por el usuario.

En la puerta de la casita hay una carta pegada con celo. Al cogerla se lee el mensaje de quien vivía allí, y desde entonces se puede llamar a
la puerta.

### Decisiones

**D16. El mensaje pasa del buzón a una carta en la puerta, que se coge una sola vez.** Se ve pegada con celo y desaparece al cogerla. El
buzón se queda de adorno, sin destello.
- Porqué: lo pidió el usuario. Al ser un `Objeto` recogible, como la llave, destella en amarillo, se guarda en la mochila y no se repite.
- Descartado: dejar el mensaje en el buzón, donde se podía leer siempre.

**D17. La carta se lee en grande, con la escena de hallazgo de la llave**: ilustrada a tinta, con sus trozos de celo y el mensaje escrito a
mano en el papel. El cuadro de texto lo repite.
- Porqué: es el mismo lenguaje que la llave, y el mensaje se lee bien aunque la letra sea manuscrita.
- Descartado: garabatos en vez de letras; solo el cuadro de texto. Lo que se pierde: cambiar o traducir el mensaje obliga a rehacer la imagen.

**D18. Al usar el pomo suenan tres golpes rápidos y el personaje se queda quieto hasta que terminan**, menos de medio segundo. No sale texto.
- Porqué: lo pidió el usuario tras probarlo. Llamar se nota como un gesto, y es tan corto que no molesta repetirlo.
- Cómo: el pomo ocupa al jugador, como hacen los diálogos, y el final del sonido lo libera. Así tampoco se puede volver a llamar a medias.
  El audio acaba con el último golpe, sin cola, porque cualquier silencio al final sería espera.
- Descartado: poder andar mientras suenan, que fue la primera versión; el texto «No contesta nadie.».

**D19. Por ahora la llave no cambia nada en la puerta.** Se llama igual con ella y sin ella.
- Porqué: abrirla se diseña aparte, cuando se decida qué hay dentro.
- Descartado: un texto que diga que la llave encaja.

**D20. Un interactuable puede estar apagado.** Apagado ni destella ni se puede usar. El pomo empieza así, y coger la carta lo enciende con una
conexión en la escena. Ya encendido, su destello se ve desde unos metros, para que se note el cambio al cerrar la carta.
- Porqué: cualquier «esto solo después de aquello» se monta en la escena, sin código nuevo.
- Descartado: un script de la puerta que mire si la carta sigue puesta.

### Clases

```mermaid
classDiagram
    class Interactuable {
        <<Area3D>>
        +bool encendido
        +encender()
        usado()
    }
    class Carta {
        <<escena recogible>>
        hoja con celo en 3D
    }
    class Pomo {
        <<escena interactuable>>
        encendido = false
    }
    class Golpes {
        <<AudioStreamPlayer3D>>
        +play()
        finished()
    }
    Carta --|> Interactuable : instancia
    Pomo --|> Interactuable : instancia
    Carta *-- Recogible
    Recogible --> Objeto : la carta
    Pomo --> Golpes : usado
    Pomo --> Jugador : usado, lo ocupa
    Golpes --> Jugador : finished, lo libera
```

### De la carta a los golpes

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant C as Carta
    participant J as Jugador
    participant H as EscenaDeHallazgo
    participant M as Pomo
    participant G as Golpes
    Note over M: apagado, sin destello
    P->>C: Espacio
    C->>J: recogido(carta), a la mochila
    C->>H: recogido(carta), se lee en grande
    C->>M: encender()
    C->>C: desaparece de la puerta
    P->>H: Espacio, cierra la carta
    Note over M: destella en blanco
    P->>M: Espacio
    M->>J: ocupar()
    M->>G: pun, pun, pun
    G->>J: al terminar, liberar()
```

## Pestañeo

Intención: [0015](intenciones/0015-pestaneo.md). Estado: implementado y aprobado por el usuario.

### Decisiones

**D21. El personaje pestañea cada 2 a 5 segundos, al azar.** Cada pestañeo dura un cuarto de segundo, también al andar. Con los ojos cerrados
queda una rayita de brillo.
- Porqué: el usuario pidió que pestañee cada poco rato, y con una espera al azar no parece un mecanismo.

**D22. Lo anima un nodo aparte, `Pestaneo`, que solo conoce la cabeza.** Mueve el parámetro `abierto` del shader de la cara, que es propio de
cada personaje aunque compartan material. Los tiempos se ajustan en el nodo, como en `SonidoARatos`.
- Porqué: `Jugador` no tiene que saber de ojos, y otro personaje pestañea a su ritmo con solo añadirle el nodo.

## Patada y pelota de tela

Intención: [0017](intenciones/0017-golpear-cosas-y-enemigos.md). Estado: implementado y aprobado por el usuario.

En el claro hay una pelota de tela cosida a mano. Con la J se le da una patada y sale disparada con un castañazo. Es el primer golpe del juego
y la base de los que vengan, también contra los bichos.

### Decisiones

**D23. Las acciones nuevas van en J, K, L y Ñ. La patada es la J.** Se guardan por su sitio en el teclado, como WASD.
- Porqué: lo decidió el usuario. La mano izquierda mueve y la derecha actúa, y Espacio sigue para usar cosas y esprintar.
- Descartado: E; clic izquierdo; Espacio según lo que haya delante, que impediría esprintar cerca de un bicho.

**D24. La fuerza depende de lo rápido que se vaya.** Parado es un toque; esprintando, un castañazo enorme.
- Porqué: aprovecha el sprint y no hay nada nuevo que aprender.
- Sin esprintar, la pelota sale alta y corta: unos 2 m parado, 3 andando y 5 a la carrera; esprintando, más de 17. Lo pidió el usuario, y
  así vuelve menos contra el personaje al chutar cerca de una pared.
- Descartado: siempre la misma fuerza; cargarla manteniendo la tecla.

**D25. El golpe es exagerado.** Al acertar suena seco y fuerte, el juego se congela como mucho una décima de segundo, la cámara tiembla un
poco y la pelota se aplasta. Todo crece con la fuerza, así que un toque parado casi no se nota.
- Porqué: es el segundo pilar del [GDD](GDD.md): cada golpe da gusto.
- El sonido, elegido por el usuario: esprintando, un puñetazo de película, seco y grave. En las patadas más flojas no hay castañazo:
  suena la pelota, como al botar. La fuerza a partir de la que suena está en `AjustesPatada`.
- Descartado: el primer castañazo, que sonaba a hojalata; caja china; claqueta de cine, seca o con eco de iglesia o de catedral; un chasquido
  más bajo para las patadas flojas.
- Descartado: estilo de dibujos animados, con estrellitas o «¡PAM!»; realista, sin efectos.

**D26. La patada se da en marcha, sin frenar.** No corta la carrera ni el sprint.
- Porqué: perseguir la pelota tiene que ser ágil.
- Descartado: que frene un momento; quedarse quieto, como al llamar a la puerta.

**D27. La pelota sale en línea recta desde el personaje hacia ella**, un poco levantada del suelo.
- Porqué: lo eligió el usuario. Se apunta colocándose, como con una pelota de verdad.
- Descartado: hacia donde mira el personaje; una mezcla de las dos.

**D28. Andar contra la pelota la empuja suave**, sin castañazo, y se puede llevar con los pies.
- Descartado: que frene al personaje; que se atraviese.

**D29. Sin nada delante, la patada se da al aire**, con un silbido suave.
- Porqué: la tecla responde siempre.
- Descartado: que no haga nada.

**D30. La pelota la hizo la hermana.** Retales de colores de otoño con puntadas gruesas y torcidas. De momento es solo un detalle y ningún
texto lo cuenta.
- Porqué: habla de ella antes de saber qué le ha pasado.
- Descartado: retales sin relación con la historia; una sola tela.

**D31. Lo que se puede golpear lleva un nodo `Golpeable`.** La patada solo conoce ese nodo, y cada cosa decide cómo reacciona.
- Porqué: un bicho o una roca se podrán golpear añadiendo el nodo, sin tocar la patada. Es como `Recogible` con lo que se coge.
- Descartado: que la patada pregunte si es una pelota o un bicho; una clase base de la que hereden todos.

**D32. Se golpea en el momento en que el pie llega, no al pulsar.** Si hay varias cosas delante, a la más cercana. Hasta que la patada termina no
empieza otra, y con un diálogo abierto no hay patada.
- Porqué: el sonido coincide con lo que se ve.
- Descartado: golpear al pulsar, que se adelantaría a la animación.

**D33. La pelota no puede salir del claro.** Rebota en el borde, en las rocas y en la casita. Los choques invisibles del borde y de la casita suben hasta
16 m, más de lo que puede llegar la pelota.
- Porqué: no hay forma de perderla, así que no hace falta una regla para devolverla.
- Descartado: que reaparezca al perderse.

**D34. Los números van en `AjustesPatada`**: fuerza hacia delante y hacia arriba, parado y esprintando, duración, momento del golpe y
congelación, y la fuerza a partir de la que suena. El temblor va en `AjustesCamara` y el alcance es la forma de choque de la patada en la escena del personaje.
- Porqué: el castañazo se afina probando el juego.
- Descartado: añadirlos a `AjustesJugador`, que es solo del movimiento.

**D35. Si la pelota rebota y vuelve contra el personaje, se va hacia un lado** en vez de quedarse parada delante. Sale hacia el lado al que ya
iba; si viene justo de frente, a cualquiera. También si se queda encajada entre el personaje y una pared. Vale para todo lo que ande, también para los bichos que vengan.
- Porqué: lo pidió el usuario. Chutar de frente a una pared la dejaba quieta entre los dos.
- Descartado: que atraviese al personaje.

**D36. La pelota suena a hierba, con los mismos sonidos que los pasos**: al botar y cada cierto tramo rodado, más flojo cuanto más despacio va.
- Porqué: lo pidió el usuario.

### Clases

```mermaid
classDiagram
    class Jugador {
        <<CharacterBody3D>>
    }
    class Patada {
        <<Area3D>>
        +AjustesPatada ajustes
        +dar(fuerza)
        +dando() bool
        acertada(fuerza)
        fallada()
    }
    class AjustesPatada {
        <<Resource>>
        fuerza parado y esprintando
        cuánto levanta
        duración y momento del golpe
        congelación
    }
    class Golpeable {
        <<Area3D>>
        +golpear(impulso)
        golpeado(impulso)
    }
    class Pelota {
        <<RigidBody3D>>
        +recibir(impulso)
    }
    class Castanazo {
        <<AudioStreamPlayer3D>>
        +sonar(fuerza)
    }
    class CamaraSeguimiento {
        <<Camera3D>>
        +temblar(fuerza)
    }
    Jugador *-- Patada
    Patada --> AjustesPatada
    Patada ..> Golpeable : busca el más cercano
    Pelota *-- Golpeable : hijo
    Golpeable --> Pelota : golpeado
    Patada --> Castanazo : acertada
    Patada --> CamaraSeguimiento : acertada
```

- `fuerza` va de 0, parado, a 1, esprintando. `impulso` es el empujón, con su dirección.
- `Castanazo` suena si la patada es fuerte y congela el juego. `Pelota` se mueve, se aplasta, suena y esquiva a quien se le pone delante.

### Una patada

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant J as Jugador
    participant A as Patada
    participant G as Golpeable
    participant B as Pelota
    participant C as Castanazo
    participant V as CamaraSeguimiento
    P->>J: J
    J->>A: dar(fuerza)
    Note over J,A: empieza la animación, sin dejar de andar
    A->>A: espera a que el pie llegue
    alt algo delante
        A->>G: golpear(impulso)
        G->>B: golpeado(impulso)
        B->>B: sale disparada y se aplasta
        A->>C: acertada(fuerza)
        C->>C: congela el juego un instante y, si es fuerte, suena
        A->>V: acertada(fuerza)
        V->>V: tiembla
    else nada
        A->>A: silbido al aire
    end
```

### Lo que hizo falta al implementarlo

- **`Golpeable` es una zona, no un nodo suelto**, como `Interactuable`: así la patada encuentra lo que tiene delante igual que `Alcance`.
- **La pelota no frena al personaje.** Ella choca con él, pero él no con ella. Si no, se pararía en seco cada vez que la tocara.
- **Cada patada borra la velocidad que llevara la pelota**, para que la misma patada la mande siempre igual de lejos.
- **Topes invisibles:** los choques de los arbustos, el buzón y la jardinera acababan en plano a 1,5 o 2 m, y la pelota podía quedarse encima.
  Ahora suben hasta 16 m, como los de D33.
- **Detrás de la casita:** quedaba un pasillo de medio metro hasta el borde donde cabía la pelota, pero no el personaje. El choque de la casita
  llega ahora hasta más allá del borde. Revisados todos los sitios del claro, no queda ninguno donde no se pueda recuperar.
- La pelota sale de `fuentes/pelota/pelota.py` y los sonidos de `fuentes/sonidos/patada.py`.
