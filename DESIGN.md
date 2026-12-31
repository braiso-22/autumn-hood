# Diseño de Autumn Hood

Decisiones acordadas, numeradas, con su porqué y lo que se descartó.

## Zoom a la cara

Intención: [0012](intenciones/0012-zoom-a-la-cara.md). Estado: implementado y probado por el usuario.

La rueda del ratón o el trackpad acercan la cámara desde la vista de juego hasta la cabeza y los hombros del personaje. Se puede caminar
con zoom mientras se le vean los pies; más cerca es solo para mirar.

### Decisiones

**D1. El zoom es continuo.** Se queda donde se deje, también a medio camino. Al acercarse, la cámara baja: lejos mira desde arriba y
cerca queda a la altura de la cara.
- Porqué: permite elegir el encuadre, y la rueda y el trackpad ya son gestos graduales.
- Descartado: dos posiciones fijas; zoom libre que al soltar se va al extremo más cercano.

**D2. El zoom no gira a nadie.** La cámara sigue siempre al sur y el personaje se queda como esté. De espaldas se le ve la capucha.
- Porqué: el zoom solo mueve la cámara, y WASD no cambia de sentido.
- Descartado: que el personaje se vuelva hacia la cámara; que la cámara lo rodee, que además enseñaría la parte sur del claro, sin
  plantar porque nunca se ve.

**D3. Se camina con zoom hasta donde aún se ven los pies; más cerca, solo parado.** En marcha los gestos funcionan igual, con ese tope, y al
pararse el zoom se queda como está. Al echar a andar desde más cerca, la cámara se aleja suavemente solo hasta el tope.
- Porqué: lo pidió el usuario el 2026-12-24. Así no se pierde el zoom elegido por dar un paso, y el primer plano sigue siendo solo para mirar.
- El tope está al 45 % del recorrido, a unos 5,3 m del personaje (la vista de juego está a 12,3 m). Desde el 50 %, las puntas de los pies
  tocan el borde de la pantalla.
- Inconveniente aceptado: con el zoom en el tope, al caminar hacia la cámara se ve poco de lo que hay delante.
- Descartado: que solo hubiera zoom parado y al andar se volviera a la vista de juego, como al principio; caminar también en primer plano.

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
        tope del zoom en marcha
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
            Z->>Z: recorta lo pedido al tope y va hacia ello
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

## La llave

Intención: [0013](intenciones/0013-llave-entre-las-rocas.md). Estado: implementado y aprobado por el usuario.

Con el primer castañazo, de la pelota sale un brillo que se posa en el suelo. Al cogerlo, el juego se oscurece y aparece la imagen de una llave antigua, como en
los juegos clásicos de misterio.

### Decisiones

**D8. La llave está dentro de la pelota y sale con el primer castañazo.** Solo se ve su destello amarillo: salta de la pelota y se posa en el
suelo 1,3 m más allá, o menos si hay algo en medio, para que siempre se pueda coger. En el aire todavía no se tiene a mano.
- Porqué: lo pidió el usuario. Descubrir el castañazo tiene premio, y la pelota la hizo Norma (D30).
- Descartado, tras probarlo: entre las rocas del sureste, desde el principio.
- Descartado: que se vea caer el dibujo de la llave.

**D78. Al tocar el suelo suena un «clin clin» de metal**, cada bote más flojo, y el destello bota a la vez que el primero.
- Porqué: lo pidió el usuario. Sin ver la llave, el sonido dice qué ha caído. Sale de `fuentes/sonidos/llave.py`.

**D76. Lo esconde un nodo, `Escondido`, que cuelga del interactuable, como `Recogible`.** Mueve el sitio de su destello, así que no hay ningún
dibujo aparte.
- Porqué: cualquier cosa que se coja se podrá esconder dentro de otra sin código nuevo.

**D77. El destello de la llave gana a los demás.** Solo hay un destello en pantalla, y cerca de la puerta lo tapaba el de la carta o el del pomo.
Lo que se tiene a mano sigue yendo primero.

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
el cuadro de texto de siempre dice qué se ha encontrado. Suena una melodía de caja de música de 1,1 s.
- Porqué: encontrar algo tiene que sentirse como un premio.
- Descartado: una ficha de papel; una imagen mediana sobre el diálogo sin oscurecer; un tintineo; sin sonido; la misma
  melodía más lenta (3,4 y 1,7 s), que se hacía larga.

**D13. La llave se recuerda.** El destello desaparece y el juego sabe que se lleva. Para qué sirve se decidió después (D19), y el inventario en pantalla
llegó más tarde (D116).
- Porqué: así la puerta puede preguntar por ella.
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
        +bool destaca
        +Color color_del_destello
        usado()
    }
    class EscenaDeHallazgo {
        <<Control>>
        +mostrar(objeto)
    }
    Jugador *-- Mochila
    Mochila o-- Objeto
    class Escondido {
        <<Node>>
        +Node3D dentro_de
        +salir(impulso)
        toca_el_suelo()
    }
    Interactuable *-- Recogible : hijo
    Interactuable *-- Escondido : hijo
    Golpeable --> Escondido : castanazo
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
    P->>I: Espacio junto al destello
    I->>R: usado
    R->>J: recogido(llave)
    J->>J: la guarda en la mochila
    J->>H: encontrado(llave), porque aún no la llevaba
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

**D69. La carta va firmada por Norma**, en el papel, junto a la hoja de arce, y también en el cuadro de texto.
- Porqué: lo pidió el usuario el 2026-12-24. Es la primera vez que el juego la nombra.
- Descartado: dejarla sin firma, solo con la hoja.

**D75. La carta avisa también de no pasarse corriendo.** Dice: «He tenido que marcharme. Las llaves andarán por aquí. Puedes jugar con la
pelota mientras no vuelvo, pero no te pases corriendo.». El aviso va en un segundo párrafo del papel y en una segunda página del cuadro de texto. Al cerrarla sale el mensaje de correr (D72).
- Porqué: lo pidió el usuario. Norma habla del aguante antes de que se corra por primera vez, y el mensaje cuenta después cómo se corre.
  Nombrar la pelota lleva hasta ella, que es donde está la llave (D8).
- Descartado, tras probarlo: «Mientras no estoy, no te pases corriendo, ¡que te fatigas!», que no hablaba de la pelota.
- «He tenido que marcharme» deja caer que no se fue por gusto, sin contarlo.
- Descartado: «Me he marchado, tiene que haber unas llaves por aquí», que juntaba dos ideas y sonaba a desconocida.

**D18. Al usar el pomo suenan tres golpes rápidos y el personaje se queda quieto hasta que terminan**, menos de medio segundo. No sale texto.
- Porqué: lo pidió el usuario tras probarlo. Llamar se nota como un gesto, y es tan corto que no molesta repetirlo.
- Cómo: el pomo ocupa al jugador, como hacen los diálogos, y el final del sonido lo libera. Así tampoco se puede volver a llamar a medias.
  El audio acaba con el último golpe, sin cola, porque cualquier silencio al final sería espera.
- Descartado: poder andar mientras suenan, que fue la primera versión; el texto «No contesta nadie.».

**D19. Sin la llave, el pomo llama; con ella, abre.** Lo que pasa al abrir está en «Pasar de una zona a otra» (D89).
- Porqué: lo pidió el usuario el 2026-12-24. Hasta entonces la llave no cambiaba nada en la puerta.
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

## Cansancio

Intención: [0006](intenciones/0006-correr-y-dash.md). Estado: implementado y aprobado por el usuario.

**D84. Mientras está cansado por gastar todo el aguante, camina con la cabeza agachada** y los hombros algo caídos. Dura lo mismo que el círculo gris,
y al recuperarse la levanta poco a poco. Mientras, la cabeza le sube y le baja,
como jadeando. Si se para, sigue cabizbajo hasta que se le pasa.
- Porqué: lo pidió el usuario. El cansancio se ve en el personaje, no solo en el círculo.
- El jadeo y agacharla más los pidió tras probarlo.

**D85. Lo hace un nodo aparte, `Cabizbajo`, que inclina los huesos por encima de la animación que haya.** Mira si está cansado en `Aguante`.
- Porqué: vale igual andando, parado o pateando, entra y sale suave, y los pies no se enteran.
- Descartado: animaciones nuevas de andar y estar quieto cansado, que habría que repetir para cada cosa que haga y casar con el paso.

## Voz del personaje

Intención: [0023](intenciones/0023-voz-del-personaje.md). Estado: implementado y aprobado por el usuario.

**D86. La voz es la del usuario, grabada y más aguda.** Hay jadeos («ha», «uff») y soplidos de dormir, varios de cada. Suena uno al azar, con el tono y el
volumen un poco cambiados, como los pasos.
- Porqué: lo pidió el usuario. Con varios no se nota que se repiten.
- Los jadeos suben 6 semitonos y los soplidos, 7. Los eligió el usuario probando varias versiones.
- A los soplidos se les quita el siseo, por encima de 1 kHz. Con él, al usuario le sonaban a ruido de radio.
- Las grabaciones están en `fuentes/sonidos/voz/`, y `fuentes/sonidos/voz.py` las limpia, las recorta y las sube de tono. Con otra toma basta con
  volver a pasarlo.

**D87. Suenan al ritmo del cuerpo mientras dure el cansancio o el sueño.** Cansado, un jadeo cada vez que la cabeza empieza a bajar (D84); dormido, un
soplido leve en cada respiración, cada 2,7 s. Al recuperarse o despertar se acaban.
- Porqué: lo pidió el usuario, y así la voz y el movimiento son lo mismo.
- Descartado, tras probarlo: un soplido más fuerte cada 4 s. El usuario lo quiere leve y más frecuente.

**D88. `Cabizbajo` avisa de cada jadeo con una señal, y `Ronquido` mira la animación de dormir**, como `Pasos` con las pisadas.
- Porqué: quien duerma con esa animación roncará en cualquier escena, sin que `Siesta` sepa de sonidos.

## Empezar dormido

Intención: [0022](intenciones/0022-empezar-dormido-junto-a-las-rocas.md). Estado: implementado y aprobado por el usuario.

La partida empieza con el protagonista dormido al raso, sentado contra una roca. Mientras dormía, Norma se ha ido y ha dejado la carta en la puerta.

### Decisiones

**D79. Empieza dormido junto a la pareja de rocas del sureste, de cara a la cámara.** Está sentado con la espalda en la roca, la cabeza caída y los
ojos cerrados, y respira despacio.
- Porqué: lo pidió el usuario. Si estuviera despierto, habría visto a Norma marcharse o hablado con ella, y la carta no tendría sentido.
- Desde ahí asoman la casita y la carta en la puerta, así que al despertar ya se sabe adónde ir.
- Dormido no se le ven los ojos, ni siquiera la rayita del pestañeo (D21). Lo pidió el usuario.
- Descartado, tras probarlo: que la rayita se viera siempre; que asomara, más fina, con cada respiración o cada 2 a 5 segundos al azar.
- Se hunde un poco en la hierba, porque justo a ras de suelo parecía que flotaba. Lo pidió el usuario.
- Descartado: de cara a la casita, que solo enseña la capucha; junto a la roca suelta del este, desde donde no se ve la puerta.

**D80. La cámara empieza cerca de él y se aleja al despertar**, hasta la vista de juego.
- Porqué: primero se ve quién es y que duerme, y al alejarse aparecen la casita y la carta.
- Mientras duerme sale entero y centrado: como está sentado, la cámara mira más abajo que cuando está de pie. Lo pidió el usuario tras probarlo.
- El zoom funciona como siempre (D6).

**D81. Se despierta al pulsar cualquier tecla de moverse, usar o patear.** Abre los ojos, levanta la cabeza y se pone de pie en algo más de un segundo;
hasta entonces no se le puede mover. Esa pulsación solo lo despierta. Si no se pulsa nada, sigue dormido.
- Porqué: lo despierta quien juega, cuando ya está mirando.
- Descartado: que se despierte solo a los pocos segundos, porque es fácil perdérselo.

**D82. Si se tarda en despertarlo, sale a su lado la cruceta WASD.** Aparece a los 6 s y se va en cuanto empieza a despertarse.
- Porqué: lo pidió el usuario. Quien no sepa qué hacer aprende a moverse con las mismas teclas que lo despiertan, sin texto.

**D83. Solo pasa en el claro.** Lo hace una pieza de esa escena, `Siesta`, que marca dónde y hacia dónde duerme: para cambiarlo de sitio se mueve en el
editor. El camino del bosque sigue empezando de pie.
- Porqué: `Jugador` no sabe de sueños. Solo aprende a llevar una animación concreta mientras está ocupado, que servirá para otras escenas.
- Descartado: un estado «dormido» dentro de `Jugador`.

### Clases

```mermaid
classDiagram
    class Siesta {
        <<Marker3D>>
        zoom y tiempos
        despierta()
    }
    class Jugador {
        <<CharacterBody3D>>
        +colocar(donde)
        +actuar(animacion)
        +liberar()
        actuacion_acabada()
    }
    class CamaraSeguimiento {
        <<Camera3D>>
        +encuadrar(cuanto, bajada)
        +alejarse(segundos)
    }
    class Pestaneo {
        <<Node>>
        +dormir()
        +despertar(segundos)
    }
    class AvisoDeMoverse {
        <<Control>>
        espera
        +acabar()
    }
    Siesta --> Jugador
    Siesta --> CamaraSeguimiento
    Siesta --> Pestaneo
    Siesta --> AvisoDeMoverse : despierta
    AvisoDeMoverse --> Jugador : sale a su lado
```

- `actuar` es `ocupar` con una animación puesta; `liberar` acaba las dos cosas.

### El despertar

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant S as Siesta
    participant J as Jugador
    participant C as CamaraSeguimiento
    participant O as Pestaneo
    participant A as AvisoDeMoverse
    S->>J: colocar(aquí) y actuar(dormido)
    S->>C: encuadrar(cerca)
    S->>O: dormir()
    opt pasan 6 s
        A->>A: sale la cruceta
    end
    P->>S: W, A, S, D, Espacio, Mayús o J
    S->>A: despierta
    A->>A: se va
    S->>J: actuar(despertar)
    S->>O: despertar()
    S->>C: alejarse()
    J->>S: actuacion_acabada
    S->>J: liberar()
```

### Lo que hizo falta al implementarlo

- **`actuar` aplica la animación al momento.** Si no, en el primer fotograma se le veía de pie antes de aparecer sentado.
- `Siesta` coloca al personaje al empezar, así que da igual dónde esté en la escena. La cámara guarda antes su vista de juego.
- Las animaciones `dormido` y `despertar` salen de `fuentes/encapuchado/esqueleto.py`. `despertar` dura 1,4 s, y eso es lo que tarda en poder moverse.
- **Sentado, las piernas van abiertas.** Al principio giraban hacia dentro y un pie se metía en el otro, también al caer de culo.
- **Duerme con una pierna estirada y la otra doblada**, con el pie en el suelo, y al despertar la estira. Lo pidió el usuario. Para eso el esqueleto tiene
  rodillas, el hueso `espinilla`, que en las demás animaciones van rectas.

## Norma se va al atardecer

Intención: [0065](intenciones/0065-el-pueblo-y-un-principio-con-mas-intriga.md). Estado: implementado y aprobado por el usuario, menos la cara de Norma (D310).

Antes de empezar a jugar se ve a Norma marcharse al pueblo. Cuando el protagonista se despierta, ya es de noche y no ha vuelto.

### Decisiones

**D291. La luz que se aleja es el farol de Norma, al atardecer.** Se va a comprar al pueblo, y por el camino de detrás de la casa.
- Porqué: lo decidió el usuario. Cuenta la historia sin texto, da un sitio al que ir y se nota que lleva horas fuera.
- Descartado: que fuera de un desconocido y ya de noche, que obligaba a explicar quién era.

**D292. A Norma la ve quien juega, pero no el protagonista, que ya se está quedando dormido.**
- Porqué: lo decidió el usuario. Está de espaldas a la casa, así que la D79 sigue valiendo y la carta conserva su sentido.
- Descartado: que entreabriera los ojos y se la viera como la ve él.

**D293. La carta sigue diciendo lo mismo.** No da a entender que Norma tema algo.
- Porqué: lo decidió el usuario. Ella no sabe que la van a secuestrar.
- Descartado: una posdata que hablara de no haber vuelto al anochecer, y otra a medias (D305).

**D302. Norma pega la carta en la puerta, duda un momento mirándolo y entra en casa. Su farol sale por el camino de detrás y se aleja, aún de tarde. Se hace de noche
cuando ya se ha ido (D311).** Él sigue dormido hasta que se pulsa una tecla, como ahora (D81).
- Porqué: lo aprobó el usuario. Se ve que al bosque se llega cruzando la casa (D113).

**D303. Se puede saltar con cualquier tecla de las que lo despiertan.** Esa pulsación lleva a la noche; la siguiente lo despierta, pero no mientras
la pantalla siga a oscuras.
- Porqué: lo aprobó el usuario. Quien vuelva a empezar no tiene que verla otra vez.

**D304. A Norma se la ve de lejos y casi siempre de espaldas.** Lleva la capa roja, un cesto de mimbre a la espalda y el farolillo de mano.
- Porqué: lo aprobó el usuario. El cesto va a la espalda porque así se ve desde lejos.

**D305. La carta no lleva la línea «Voy al pueblo a por», que se quedaba a medias tras la firma.** Vuelve a ser la de antes.
- Porqué: la aprobó el usuario y, el 2026-12-30, pidió quitarla. Que Norma iba al pueblo se descubre al llegar allí (D327).

**D306. Se ve desde un poco a la derecha y más atrás que la cámara de dormir**, y al caer la noche la cámara se acerca hasta quedar como en la D80.
- Porqué: lo aprobó el usuario. Desde la cámara de dormir no se ve la puerta; desde esta caben él, la casa y el camino.

**D307. Norma va encendiendo los farolillos al pasar.**
- Porqué: lo aprobó el usuario. Así le deja el camino alumbrado. Lo de salir cuando ya casi era de noche lo cambió la D311.

**D308. La puerta de la casita se abre.** Es una pieza aparte, con el origen en la bisagra, y la carta va pegada a ella.
- Porqué: lo aprobó el usuario. También servirá para cuando entre él.

**D309. Dura 17 segundos**, y mientras la pantalla se aclara, algo menos de uno, no se puede saltar.
- Porqué: con menos no da tiempo a verlo todo; eran 15 hasta la D311. Lo de no saltarla al principio es para que no se la salte el mismo clic con el que se elige empezar.

**D310. Norma no lleva capucha: es pelirroja, con melena ondulada, ojos verdes, pecas y una sonrisa pequeña.** De horquilla, la hoja de arce con la que firma.
- Porqué: lo pidió el usuario, que quería el pelo a la vista y una cara más bonita. La hoja la relaciona con la carta.
- El cuerpo y la ropa son los del protagonista; la cabeza, la nariz y el pelo son suyos (`fuentes/norma/norma.py`). Todavía no pestañea: de lejos no se nota.
- Descartado: el mismo modelo con capucha y otra capa, que fue como se hizo primero.
- El pelo le gusta al usuario. La cara no, y habrá que rehacerla, pero de momento se queda así porque lo ha pedido.

**D311. No empieza a oscurecer hasta que Norma se ha perdido de vista.** Se va con luz de atardecer, y la noche cae en unos tres segundos sobre el camino vacío.
- Porqué: lo pidió el usuario. Así se entiende que ella se fue de tarde y que han pasado horas.
- Descartado: que oscureciera mientras se alejaba, que fue como se hizo primero y parecía que se iba de noche.

### Cómo se construye

- **La escena es una animación de `AnimationPlayer`, `despedida`**, en el claro: mueve a Norma, la puerta, la carta, la luz y los farolillos. Los tiempos se cambian en el
  editor, sin código. Saltarla es ir al último fotograma, así que se acaba siempre igual, se vea o no.
- **`Atardecer` mezcla dos ambientes con un solo número**, `cuanto`: 1 es el atardecer y 0, la noche de ahora. Cambia el cielo, la niebla, el sol y la luna. Trabaja sobre
  una copia, para no tocar `noche.tres`, que es de todas las zonas.
- **`Despedida` solo empieza, salta y avisa de que ha acabado.** El menú de inicio se sigue viendo de noche: empieza con la pantalla en negro, al elegir «Empezar».
- `Siesta` y `AvisoDeMoverse` esperan a que acabe. Entonces `Despedida` desaparece con todo lo suyo: Norma, el sol y la mezcla de luces.
- Los farolillos ganan `alumbra`, de 0 a 1, que apaga la luz y el cristal. Encendidos si nadie dice otra cosa.
- `Farolillo`, el que se lleva en la mano, ya no necesita un jugador: así lo usa también Norma.

```mermaid
classDiagram
    class Despedida {
        <<Node>>
        +empezar()
        +saltar()
        acabada()
    }
    class Atardecer {
        <<Node>>
        atardecer: Environment
        noche: Environment
        cuanto: 0 a 1
    }
    class FarolilloDelCamino {
        <<Node3D>>
        alumbra: 0 a 1
    }
    class Norma {
        <<escena>>
        modelo propio, cesto y farol
    }
    class Siesta {
        <<Marker3D>>
        +lo_despierta(evento)$ bool
        +dejar_despertar()
    }
    class AvisoDeMoverse {
        <<Control>>
        +empezar()
    }
    class CamaraSeguimiento {
        <<Camera3D>>
        +ver_desde(sitio, segundos)
        +volver(segundos)
    }
    Panoramica --> Despedida : acabada
    Despedida --> AnimationPlayer : despedida
    AnimationPlayer --> Atardecer : cuanto
    AnimationPlayer --> Norma : la mueve
    AnimationPlayer --> FarolilloDelCamino : alumbra
    Despedida --> CamaraSeguimiento
    Despedida --> Siesta : acabada
    Despedida --> AvisoDeMoverse : acabada
```

`Atardecer`, `FarolilloDelCamino` y `Despedida` son nuevas. `CamaraSeguimiento` no cambia.

### La escena, paso a paso

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant M as Panoramica
    participant D as Despedida
    participant A as AnimationPlayer
    participant C as Cámara
    participant S as Siesta
    P->>M: Empezar, y funde a negro
    M->>D: acabada
    D->>C: ver_desde(casa y camino)
    D->>A: despedida
    Note over A: 0 s, naranja. Norma está en la puerta y pega la carta
    Note over A: 2 s, se gira hacia él y duda
    Note over A: 5 s, abre, entra y cierra
    Note over A: 8 s, su farol sale al camino y va encendiendo los demás
    Note over A: 13 s, se pierde entre los árboles y empieza a anochecer. Se oyen los grillos y la cámara se acerca. A los 16 ya es de noche
    alt pulsa una tecla antes de que acabe
        P->>D: saltar
        D->>D: funde a negro
        D->>A: ir al final
        D->>C: volver, cerca de él
    end
    A->>D: ha terminado
    D->>S: dejar_despertar()
    P->>S: una tecla
    S->>S: se despierta, como hoy
```

### Qué tener en cuenta al cambiarla

- En la animación, los números van con decimales (`1.0`). Con enteros, Godot redondea lo que hay entre dos marcas y la luz salta de golpe.
- `Atardecer` lee la energía del sol y de la luna al empezar, porque en la web `LucesEnWeb` ya las ha bajado.
- El sol se apaga casi del todo antes de que salga la luna, para no dibujar dos sombras más de lo que dura el cambio.
- Comprobado en el juego el 2026-12-29: verla entera, saltarla, y que después la luz, los farolillos y la carta queden como antes; también con el renderizador
  de la web. A 1920 × 1080 va a 60 fotogramas por segundo, y la gráfica tarda como mucho 15 ms por fotograma, frente a 13,2 de noche.
- La D79 decía que, despierto, habría visto a Norma marcharse. Sigue valiendo.

## Patada y pelota de tela

Intención: [0017](intenciones/0017-golpear-cosas-y-enemigos.md). Estado: implementado y aprobado por el usuario.

En el claro hay una pelota de tela cosida a mano. Con la J se le da una patada y sale disparada con un castañazo. Es el primer golpe del juego
y la base de los que vengan, también contra los bichos.

### Decisiones

**D23. Las acciones nuevas van en J, K, L y Ñ. La patada es la J.** Se guardan por su sitio en el teclado, como WASD.
- Porqué: lo decidió el usuario. La mano izquierda mueve y la derecha actúa, y Espacio sigue para usar cosas y esprintar. Desde la D167 se corre con
  otra tecla, y todas se pueden cambiar (D164). Las de serie de ahora están en la D175.
- Descartado: E; clic izquierdo; Espacio según lo que haya delante, que impediría esprintar cerca de un bicho.

**D24. La fuerza depende de lo rápido que se vaya.** Parado es un toque; esprintando, un castañazo enorme.
- Porqué: aprovecha el sprint y no hay nada nuevo que aprender.
- Sin esprintar, la pelota sale alta y corta: unos 2 m parado, 3 andando y 5 a la carrera; esprintando, más de 17. Lo pidió el usuario, y
  así vuelve menos contra el personaje al chutar cerca de una pared.
- Descartado: siempre la misma fuerza; cargarla manteniendo la tecla de patear. Desde la D178 también se carga quieto, con la de correr.

**D25. El golpe es exagerado.** Al acertar suena seco y fuerte, el juego se congela como mucho una décima de segundo, la cámara tiembla un
poco y la pelota se aplasta. Todo crece con la fuerza, así que un toque parado casi no se nota.
- Porqué: es el segundo pilar del [GDD](GDD.md): cada golpe da gusto.
- El sonido, elegido por el usuario: esprintando, un puñetazo de película, seco y grave. En las patadas más flojas no hay castañazo:
  suena la pelota, como al botar. La fuerza a partir de la que suena está en `AjustesPatada`.
- Cada puñetazo cambia de tono al azar, entre el original y 5 semitonos más agudo, para que no suenen todos iguales. Lo pidió el usuario.
- Descartado, tras probarlo: que también sonara más grave que el original.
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

**D30. La pelota la hizo Norma, la hermana.** Retales de colores de otoño con puntadas gruesas y torcidas. De momento es solo un detalle y ningún
texto lo cuenta.
- Porqué: habla de ella antes de saber qué le ha pasado.
- Descartado: retales sin relación con la historia; una sola tela.

**D31. Lo que se puede golpear lleva un nodo `Golpeable`.** La patada solo conoce ese nodo, y cada cosa decide cómo reacciona.
- Porqué: un bicho o una roca se podrán golpear añadiendo el nodo, sin tocar la patada. Es como `Recogible` con lo que se coge.
- Descartado: que la patada pregunte si es una pelota o un bicho; una clase base de la que hereden todos.

**D32. Se golpea en el momento en que el pie llega, no al pulsar.** Si hay varias cosas delante, a la más cercana. Hasta que la patada termina no
empieza otra, salvo los castañazos (D236), y con un diálogo abierto no hay patada.
- Porqué: el sonido coincide con lo que se ve.
- Descartado: golpear al pulsar, que se adelantaría a la animación.

**D33. La pelota no puede salir del claro.** Rebota en el borde, en las rocas y en la casita. Los choques invisibles del borde y de la casita suben hasta
16 m, más de lo que puede llegar la pelota.
- Porqué: no hay forma de perderla, así que no hace falta una regla para devolverla.
- Descartado: que reaparezca al perderse.

**D34. Los números van en `AjustesPatada`**: fuerza hacia delante y hacia arriba, parado y esprintando, duración, momento del golpe y
congelación, la fuerza a partir de la que suena y cuánto varía su tono. El temblor va en `AjustesCamara` y el alcance es la forma
de choque de la patada en la escena del personaje.
- Porqué: el castañazo se afina probando el juego.
- Descartado: añadirlos a `AjustesJugador`, que es solo del movimiento.

**D35. Si la pelota rebota y vuelve contra el personaje, se va hacia un lado** en vez de quedarse parada delante. Sale hacia el lado al que ya
iba; si viene justo de frente, a cualquiera. También si se queda encajada entre el personaje y una pared. Vale para todo lo que ande, también para los bichos que vengan.
- Porqué: lo pidió el usuario. Chutar de frente a una pared la dejaba quieta entre los dos.
- Descartado: que atraviese al personaje.

**D36. La pelota suena a hierba, con los mismos sonidos que los pasos**: al botar y cada cierto tramo rodado, más flojo cuanto más despacio va.
- Porqué: lo pidió el usuario.

**D62. Se chuta con la pierna que va más atrás en ese momento.** Con los pies juntos, como al estar parado, se alternan. Después, el pie que ha
chutado es el que pisa delante, así que al chutar sin parar también se alternan.
- Porqué: lo pidió el usuario. Siempre con la derecha se hacía repetitivo.
- La pierna es solo cosa de la animación: la fuerza, el alcance y el momento del golpe son los mismos con las dos.
- La patada izquierda es la derecha en espejo. Las dos salen de `fuentes/encapuchado/esqueleto.py`.
- Descartado: siempre la derecha.

**D70. La primera vez que te acercas a la pelota sale al lado la tecla J, hasta que le das tres patadas.** Aparece a 2 m, la sigue por la
pantalla y se va si te alejas. Cuentan las patadas que dan a la pelota, no las del aire. Con un diálogo abierto se esconde.
- Porqué: lo pidió el usuario. Enseña la tecla sin texto, y contar las que aciertan enseña también a colocarse.
- No lleva destello, porque el destello es de lo que se usa o se coge con Espacio.
- Como aún no se guarda la partida, vuelve a salir cada vez que se abre el juego.
- Descartado: contar cada pulsación, que podría gastarlo sin haber dado ni una vez.

**D71. Lo pone una pieza aparte, `AvisoDePatada`, que solo está en el claro.** Escucha los golpes de la pelota y, cuando ya no hace falta, se borra.
- Porqué: ni la pelota ni la patada saben que existe, y puede señalar cualquier `Golpeable`.
- La tecla es una escena, `tecla_de_accion.tscn`, que dibuja la que tenga puesta la acción que se le diga (D169).
- Descartado: ampliar `AvisoDeAccion`, que enseña lo que se tiene a mano en cada momento y no se acaba nunca.

**D72. Dos mensajes misteriosos cuentan que se puede correr y combinarlo.** Intención:
[0021](intenciones/0021-mensaje-de-correr-y-combinar.md). Ninguno para el juego, salen una sola vez y nunca a la vez. Mientras se lee otra cosa se
esconden, y ese rato no cuenta. Si nada los quita antes, se van a los 12 s.

| Mensaje | Sale | Se va |
|---|---|---|
| «Mantén [Mayús] y el viento correrá contigo.» | tras leer la carta, 1 s después de apartarse de la puerta, si no se ha corrido todavía | al esprintar |
| «Mantén [Espacio] y patea, corriendo o quieto.» | 30 s después de que se haya ido la tecla J (D70) y se haya corrido alguna vez, en cualquier orden, si no se ha dado un castañazo a la pelota | al dar el castañazo |

- Porqué: lo pidió el usuario. El castañazo se descubre probando; si
  se tarda, la pista ya lo dice claro.
- El segundo espera a que ya se haya corrido: si no, a quien juega con la pelota antes de leer la carta le hablaba de correr sin saber que se puede.
  Lo pidió el usuario tras probarlo.
- El primero no sale si ya se ha corrido antes: contaría algo que ya se sabe. Lo pidió el usuario tras probarlo.
- El primero solo sale cuando no hay nada a mano que usar. Delante de la puerta, Espacio llamaba con los nudillos en vez de correr, y confundía.
  Con la D167 ya no pasa, salvo que se ponga la misma tecla para las dos cosas.
- Descartado, tras probarlo: las dos frases en un solo mensaje, al irse la tecla J o después de la carta.
- Descartado, tras probarlo: «Igual puedes probar a combinarlo a ver qué pasa» a los 20 s. Pasado tanto rato, ya no se sabía a qué se refería.
- Descartado, desde que se puede cargar quieto (D181): «Prueba a patear mientras corres.»
- Descartado: «Dicen que, con él a la espalda, un golpe de [J] despierta al bosque», que daba la tecla.

**D73. El mensaje va sobre una franja oscura con trama de cómic**: rayas a tinta que engordan hacia abajo hasta casi cerrarse. Es
semitransparente entera, también abajo, y deja ver al personaje y la pelota. Al salir, crecen las rayas y después asoma el texto.
- Porqué: el usuario no quería un cuadro de interfaz como el de la carta. La eligió entre tres pruebas y la pidió más transparente.
- Descartado: una franja de puntos; una mancha de puntos en el centro.

**D74. Los pone `Susurro`, una escena por mensaje, y no sabe por qué sale ni por qué se va.** Se lo dicen señales unidas en la escena del claro:
`recogido` de la carta, `esprinta` del jugador, `aprendido` del aviso de la J y `castanazo` de la pelota.
- Porqué: otro mensaje será otra escena con su frase y sus señales, sin código nuevo.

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
        +golpear(impulso, fuerte)
        golpeado(impulso, fuerte)
        castanazo(impulso)
    }
    class Pelota {
        <<RigidBody3D>>
        +recibir(impulso, fuerte)
    }
    class AvisoDePatada {
        <<Control>>
        distancia y veces
        aprendido()
    }
    class Susurro {
        <<Control>>
        +mostrar()
        +acabar()
    }
    class Castanazo {
        <<AudioStreamPlayer3D>>
        +sonar(fuerza)
    }
    class CamaraSeguimiento {
        <<Camera3D>>
        +temblar(fuerza, segundos)
    }
    Jugador *-- Patada
    Patada --> AjustesPatada
    Patada ..> Golpeable : busca el más cercano
    Pelota *-- Golpeable : hijo
    Golpeable --> Pelota : golpeado
    AvisoDePatada --> Golpeable : cuenta los golpes
    AvisoDePatada --> Jugador : mira si está cerca
    Recogible --> Susurro : recogido, el de la carta
    Jugador --> Susurro : esprinta
    AvisoDePatada --> Susurro : aprendido
    Golpeable --> Susurro : castanazo
    Patada --> Castanazo : acertada
    Patada --> CamaraSeguimiento : acertada
```

- `fuerza` va de 0, parado, a 1, esprintando. `impulso` es el empujón, con su dirección. `fuerte` dice si es un castañazo (D47).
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
        A->>G: golpear(impulso, fuerte)
        G->>B: golpeado(impulso, fuerte)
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
- **El muro del borde es macizo.** Era una lámina, y al apretar la pelota contra ella la atravesaba: rodaba por fuera de los arbustos sin
  poder recuperarla. Ahora tiene un metro de grosor hacia fuera, y cada trozo se ensancha para que nada se quede encajado entre dos. Por
  dentro el límite no se ha movido. Vale también para el camino del bosque, que usa el mismo `Borde`.
- **Detrás de la casita:** quedaba un pasillo de medio metro hasta el borde donde cabía la pelota, pero no el personaje. El choque de la casita
  llega ahora hasta más allá del borde. Revisados todos los sitios del claro, no queda ninguno donde no se pueda recuperar.
- La pelota sale de `fuentes/pelota/pelota.py` y los sonidos de `fuentes/sonidos/patada.py`.

## Patada cargada

Intención: [0039](intenciones/0039-patada-cargada.md). Estado: implementado y aprobado por el usuario.

Quieto y manteniendo la tecla de correr, el personaje echa una pierna atrás. Si se patea, sale un castañazo sin haber corrido, haya llegado atrás la
pierna o no.

### Decisiones

**D178. El castañazo también se da quieto: se mantiene la tecla de correr y se patea.** Amplía la D24.
- Porqué: lo pidió el usuario al ver jugar a su padre. Correr, apuntar y patear a la vez es difícil para quien no se maneja con WASD.
- La regla es una sola, quieto o en marcha: correr y patear es un castañazo. Patear sin más responde al instante, como hasta ahora.
- Son las teclas que haya puestas para esas dos acciones, sean las que sean (D164).
- Descartado: mantener la de patear y chutar al soltarla, porque retrasaría la patada floja.

**D179. Si se pulsa una dirección, baja la pierna y echa a andar o a correr**, y la carga se pierde.
- Porqué: nunca se queda clavado delante de un castañito que embiste.
- Descartado: girar en el sitio para apuntar.

**D254. Empujar de frente contra algo sin avanzar cuenta como estar quieto**, aunque se pulse una dirección: no gasta aguante, no coge carrera, y con la tecla de
correr se da el castañazo.
- Porqué: lo pidió el usuario. Corriendo contra una pared se gastaba el aguante sin moverse, y la patada salía floja.
- En diagonal sí se avanza, así que sigue siendo correr. El límite son 0,3 m/s durante 0,1 s: más alto, dentro de casa la diagonal del teclado contaba como
  estar quieto.
- El castañazo no espera esa décima: quien llega corriendo y patea nada más tocar la pared lo da entero. La décima es para el aguante y para la pierna, y así
  tropezar un instante no corta la carrera.
- Al apartarse vuelve a correr sin soltar la tecla, en 0,05 s. Ese poco evita que arrimarse del todo a la pared cuente como avanzar.

**D180. Una patada fuerte que no da a nada suena a viento rasposo y con más fuerza.** La floja sigue con su silbido suave (D29).
- También al fallar esprintando.
- Porqué: lo pidió el usuario. Se nota que era de las fuertes aunque no acierte.

**D181. Lo enseña el susurro que ya hay para combinar** (D72), con una frase que vale para las dos formas: «Mantén [Espacio] y patea, corriendo o
quieto.», con la tecla que haya puesta.
- Descartado: otro susurro aparte; ninguna pista.

**D182. Cada castañazo gasta 1/8 del aguante.** Quieto o esprintando, y aunque no dé a nada. Con lo que quede, aunque sea menos, aún sale uno; si el
círculo se vacía, se cansa como al esprintar, y con el círculo gris no se puede dar quieto.
- Porqué: lo pidió el usuario. Cuesta el golpe, no la espera: machacando al aire salen unos diez, porque entre uno y otro se recupera un poco.
- Mantener la pierna atrás no gasta, y mientras tanto el aguante se recupera. Esperar así ya no da ventaja, porque el castañazo sale igual de fuerte sin
  esperar.
- Contra un castañito o algo duro (D242) gasta el doble, 1/4. Lo pidió el usuario. La mitad se gasta al darlo y el resto cuando llega el pie, que es cuando se
  sabe a qué le ha dado. El castañito lleva `enemigo` en su `Golpeable`, y el número es `aguante_contra_lo_que_cansa`, en `AjustesPatada`.
- La pelota, los árboles, la mesa, la despensa, las bellotas y las bombas gastan lo normal. Las patadas flojas siguen sin gastar, den a lo que den.
- Descartado, tras probarlo: que gastara cargar, al mismo ritmo que esprintar.
- Descartado: que cargar y el castañazo fueran gratis.

**D183. El castañazo quieto no espera a la pierna: sale en cuanto se patea, con la misma fuerza que esprintando.** Vale para todo lo que pide un
castañazo, también contra el gigante (D138). La pierna solo va atrás del todo, en 0,4 s, si se mantiene la tecla de correr sin patear.
- Porqué: lo pidió el usuario. Esperar a la animación cortaba el ritmo.
- Empieza siempre con la pierna ya atrás, esté donde esté: el pie llega en 0,06 s.
- Si lo derriban, baja la pierna, pero la tecla de correr sigue contando: si al levantarse aún se mantiene, vuelve a cargar y ya puede dar el castañazo. También
  vale pulsarla estando en el suelo. Patear en el suelo sigue sin hacer nada. Lo pidió el usuario.
- Descartado, tras probarlo: que hubiera que soltarla y volver a pulsar.
- Cuando la pierna está atrás del todo, tiembla un poco.
- Descartado, tras probarlo: que la patada esperase a que la pierna llegara atrás.

**D236. Los castañazos se encadenan: en cuanto el pie llega, ya se puede dar otro**, sin esperar a que baje la pierna. Cada uno, con la contraria.
- Porqué: lo pidió el usuario, para darlos tan rápido como se pulse. El límite lo pone el aguante, no la animación.
- Las flojas siguen esperando a que acabe la patada (D32).

### Cómo va la carga

```mermaid
stateDiagram-v2
    [*] --> Normal
    Normal --> Cargando : quieto y manteniendo correr
    Cargando --> Lista : la pierna llega atrás
    Cargando --> Normal : suelta correr, se mueve o lo derriban
    Lista --> Normal : suelta correr, se mueve o lo derriban
    Cargando --> Pateando : patear
    Lista --> Pateando : patear
    Pateando --> Pateando : otro castañazo, si el pie ya ha llegado
    Pateando --> Normal : acaba la patada
```

### Clases

```mermaid
classDiagram
    class Jugador {
        <<CharacterBody3D>>
        decide si puede cargar
    }
    class Patada {
        <<Area3D>>
        +cargar(delta)
        +descargar()
        +cargando() bool
        +cargada() bool
        +puede_dar(fuerza) bool
        +dar(fuerza, con_la_pierna_atras)
        acertada(fuerza)
        fallada(fuerza)
    }
    class AjustesPatada {
        <<Resource>>
        tiempo de carga
        aguante por castañazo
    }
    class Aguante {
        <<RefCounted>>
        +avanzar(delta, esprintar)
        +gastar(cuanto)
    }
    class Silbido {
        <<AudioStreamPlayer3D>>
        +sonar(fuerza)
    }
    Jugador *-- Patada
    Patada --> AjustesPatada
    Patada --> Silbido : fallada
    Jugador *-- Aguante
```

- `Jugador` sabe si está quieto y qué teclas se pulsan, y cobra el aguante; `Patada`, cuánto lleva cargado y si ya puede salir otra. Lo golpeable no se entera de nada: le llega un castañazo como los demás.
- `fallada` pasa a decir la fuerza, como `acertada`, y `Silbido` elige el sonido.
- Animación nueva para cada pierna, en `fuentes/encapuchado/esqueleto.py`. La patada sigue desde la pierna ya atrás, sin volver a coger impulso.
- El viento rasposo sale de `fuentes/sonidos/patada.py`, como el silbido.

### Lo que hizo falta al implementarlo

- **La capa tapaba la pierna.** Al cargar, el faldón de atrás se recoge hacia el lado de la pierna de apoyo, y el pie se ve desde la cámara del juego.

## Mirar a lo que se puede golpear

Intención: [0050](intenciones/0050-mirar-a-lo-que-se-puede-golpear.md). Estado: implementado y aprobado por el usuario.

**D237. Muy cerca de algo que se pueda golpear, el personaje se gira a mirarlo.** Quieto, aunque esté al lado o a la espalda. Vale para la pelota, las bellotas,
las bombas y los castañitos. Si hay varios, al más cercano, y si se mueve, lo sigue con la mirada.
- Porqué: lo pidió el usuario. Parado junto a la pelota pero sin mirarla, la patada iba al aire.
- Muy cerca es hasta 1,3 m más o menos, un poco menos de lo que alcanza la patada: lo que mira, le da. Empezó en 1,1 m, y el usuario pidió un poco más
  tras probarlo.
- La pelota sale igual que antes, en línea recta desde el personaje (D27): se sigue apuntando colocándose.
- Los árboles, que son de fondo (D225), no cuentan: en el bosque estaría siempre girándose hacia alguno.
- Descartado: girarse solo al patear, porque el castañazo quieto llega antes de que dé tiempo a girar.

**D239. Andando, corriendo y esprintando también lo mira, mientras lo tenga delante**, hasta a 60° de hacia donde va. Al patear se gira esté donde esté, y en
cuanto llega el pie vuelve a mirar hacia donde va.
- Porqué: lo pidió el usuario, para tener mejor puntería en marcha. Con la pelota en 24 sitios alrededor, andando y corriendo se pasa de acertar 11 a 22, y
  esprintando, de 7 a 17. Casi todo lo que falla ya se ha quedado fuera de alcance.
- No cambia por dónde va ni lo rápido que va, solo hacia dónde mira.
- La patada apunta en el acto, y el cuerpo se gira detrás: esperándolo, esprintando se pasaba de largo.
- Los 60° son `giro_en_marcha`, en `AjustesJugador`.
- Descartado: mirarlo siempre también en marcha, porque al alejarse correría de espaldas.

**D238. Lo que tiene cerca lo dice una zona nueva del personaje, `Cerca`, y cuál es el más cercano lo decide `Golpeable`.** Es la misma regla con la que
elige la patada, así que siempre mira a lo que va a golpear.
- Descartado: agrandar la zona de la patada, que golpearía también lo que tiene detrás.

```mermaid
classDiagram
    class Jugador {
        <<CharacterBody3D>>
        mira a lo cercano
    }
    class Patada {
        <<Area3D>>
        lo que tiene delante
        +por_llegar() bool
    }
    class Cerca {
        <<Area3D>>
        lo que tiene alrededor
    }
    class Golpeable {
        <<Area3D>>
        +bool de_fondo
        +mas_cercano(zona) Golpeable$
    }
    Jugador *-- Patada
    Jugador *-- Cerca
    Jugador ..> Golpeable : lo mira
    Patada ..> Golpeable : lo golpea
```

## Gol entre las piedras

Intenciones: [0040](intenciones/0040-gol-entre-las-piedras.md), aprobada por el usuario, y [0053](intenciones/0053-cuernitos-al-patear-la-porteria.md), a falta de que la
apruebe. Estado: implementado.

Un secreto del claro: si la pelota pasa entre dos piedras juntas, suena un «siuu» y un bicho rojo sale a bailar encima.

### Decisiones

**D184. Es gol cuando la pelota cruza de un lado al otro entre las dos piedras de una pareja.** En el claro hay dos parejas, una a cada lado, y valen las
dos.
- Porqué: lo pidió el usuario.
- Si asoma y vuelve por donde ha venido, no cuenta. Si pasa por encima, tampoco.
- Vale cualquier patada, y también empujarla andando.
- Se repite con cada gol, pero si se marca otro mientras baila no pasa nada.

**D185. Las piedras se quedan donde están.** Los huecos son de 63 y 72 cm, y la pelota mide 40.
- Porqué: lo decidió el usuario. Es un secreto, y nada delata que sean porterías.
- Descartado: separarlas a 1 m para que fuera más fácil.

**D186. El bicho es el del dibujo que dio el usuario, en 3D**: rojo, con dos pinzas dentadas en la cabeza, ojos y caparazón morados, cuatro patas y dos brazos
en alto. Lleva un contorno negro fino, como de tinta.
- Porqué: lo decidió el usuario. Si no le convence, dará el GIF del que sale.
- Descartado: adaptarlo al estilo de los castañitos; un recorte plano de papel.

**D187. Después del «siuu» baila con música electrónica marchosa**, house a unos 128 golpes por minuto, durante cuatro compases: 7,5 segundos. Al acabar se
esconde detrás de las piedras.
- Manda un bajo machacón en 3-3-2, siempre en la misma nota, que se va abriendo y ensuciando. Solo cambia de nota al final, para rematar. El bombo va a
  negras, que es lo que sigue el baile. No hay melodía, solo un acorde seco cada dos compases.
- Con cada golpe menea el culo hacia un lado y barre con los dos brazos hacia el mismo, uno estirado y el otro doblado por el codo. En la segunda mitad menea el
  culo al doble de velocidad.
- Porqué: lo pidió el usuario.
- Descartado, tras probarlo: una musiquilla de maracas, palmas y marimba, que sonaba a niños; la primera electrónica, con más melodía y
  un bajo que cambiaba de nota en cada compás. Que bailara en silencio.

**D188. El «siuu» es propio, hecho por ordenador**, con la forma del meme: la ese, un tono que sube de golpe y una u larga que cae, con un coro detrás.
- Porqué: el juego y sus releases son públicos.
- Descartado: sacar de YouTube el de Cristiano Ronaldo, que era lo que quería el usuario. Es una grabación ajena con la voz de una persona real.
- Se puede cambiar por uno que grabe el usuario, poniéndolo en `assets/sonidos/siu.wav`.

**D189. Sale de un salto desde detrás de la piedra más alta, gira en el aire y cae encima con los brazos abiertos**, justo con el «siuu».
- Porqué: el guiño a la celebración se entiende por el gesto.
- No se le puede patear, y ningún aviso cuenta que existe hasta que sale.

**D190. Al caer sale el susurro «¡¡Ostras!! ¡Un bicho que baila!»**, y se va cuando el bicho se esconde. Sale con cada gol, como el baile.
- Porqué: lo pidió el usuario.
- Si hay otro susurro en pantalla, espera a que se vaya, como todos (D74). Por eso se repite: si no, el primero se podría perder.

**D191. Mientras suena la música, el personaje mueve la cabeza al ritmo**: la baja en cada golpe del bombo y acompaña un poco con los hombros.
- Porqué: lo pidió el usuario.
- Lo hace `Cabeceo`, un nodo en el esqueleto como `Cabizbajo` (D85), por encima de la animación que haya. Así cabecea igual andando, chutando o cansado.
- No sabe nada del bicho: empieza y para con señales. Si suenan las dos parejas a la vez, sigue hasta que acaba la última.

**D247. Al patear la piedra en la que baila, el bicho asoma solo las pinzas** por detrás, mira a un lado y a otro como cotilleando y se esconde. Dura un segundo
y medio, y da igual que la patada sea floja o fuerte.
- Porqué: lo pidió el usuario.
- No hace ningún ruido ni saca susurro. El golpe de la piedra y el «¡au!» se oyen como en cualquier otra (D240).
- Solo pasa con la piedra en la que se sube, no con la otra de la pareja. Lo decidió el usuario.
- Bailando no le afecta, y si se marca gol mientras asoma, sale a bailar como siempre.

### Clases

```mermaid
classDiagram
    class Porteria {
        <<Area3D>>
        gol()
    }
    class Bailarin {
        <<Node3D>>
        +salir()
        +asomarse()
        aparece()
        baila()
        se_va()
    }
    class Pelota {
        <<RigidBody3D>>
    }
    Porteria ..> Pelota : por qué lado entra y por cuál sale
    Porteria --> Bailarin : gol
    Golpeable --> Bailarin : golpeado, el de su piedra
    Bailarin --> Susurro : aparece, se_va
    Bailarin --> Cabeceo : baila, se_va
```

- `Porteria` es una zona en el hueco de cada pareja. Solo sabe si la pelota ha cruzado, no lo que pasa después.
- `Bailarin` es una escena con el modelo, sus animaciones, el «siuu» y la música. Hay uno por pareja, escondido hasta que lo llaman.

### Un gol

```mermaid
sequenceDiagram
    participant B as Pelota
    participant P as Porteria
    participant D as Bailarin
    participant S as Susurro
    participant C as Cabeceo
    B->>P: entra por un lado
    B->>P: sale por el otro
    P->>D: gol
    D->>D: salta a la piedra, «siuu»
    D->>S: aparece
    D->>C: baila
    D->>D: baila 7,5 s con la música
    D->>S: se va
    D->>C: se va
    D->>D: se esconde
```

### Lo que hizo falta al implementarlo

- **El lado de entrada se mira por la dirección de la pelota, no por su sitio.** De un castañazo, cuando llega el aviso de que ha entrado ya ha pasado del medio,
  y el gol no contaba.
- La zona de cada portería no llega más arriba que la piedra más baja de la pareja.
- El modelo sale de `fuentes/bailarin/bailarin.py` y los sonidos, de `fuentes/sonidos/gol.py`. Un golpe de la música son 14 fotogramas del baile.
- El contorno de tinta es una segunda pasada del material, `materiales/bailarin/tinta.tres`.
- En la animación `asomar`, las pinzas van algo separadas de la cabeza, los brazos y las patas se encogen y el culo se gira hacia dentro de la piedra. Si no, asomaba
  algo por los lados.

## Tramo de goles con bellotas

Intención: [0066](intenciones/0066-tramo-de-goles-con-bellotas.md). Estado: implementado y aprobado por el usuario el 2026-12-30.

Un camino en horizontal, antes del camino del bosque, en el que se marcan goles con bellotas y los castañitos lo celebran.

### Decisiones

**D294. Va entre la casita y el camino del bosque, y el camino va de lado.** Menos al principio (D323) y al final (D340).
- Porqué: lo pidió el usuario. Se conoce a los castañitos de buenas antes de pelear, y dan menos ganas de matarlos. Además, enseña a apuntar con
  bellotas, que es como se gana al gigante (D137).

**D295. Con cada gol hay castañitos que lo celebran y luego se marchan (D324).** Son parte de la animación del gol: no se quedan en la zona ni se puede pelear con ellos.
- Porqué: lo decidió el usuario.
- Descartado: que se les pudiera matar y contara como maldad.

**D296. Solo hay portero en el último campo: un castañito que se mueve de lado a lado en una portería ancha.** No se le puede matar.
- Porqué: lo decidió el usuario el 2026-12-29. Primero dijo que el portero se quedaba, luego que no le veía sentido y, con los campos de entrenamiento, que sí en el
  último.
- Si se le da con la bellota, se enfada, pero no suma maldad (D128).
- Descartado: una tercera portería lejos y estrecha, sin portero.

**D312. Son campos de entrenamiento: se chuta desde lejos y no se puede uno acercar a la portería.** El suelo lo dice: tierra desde donde se puede chutar, y césped
normal en el resto, hasta la portería.
- Porqué: lo pidió el usuario. Así hay que apuntar, y no vale llevar la bellota con los pies hasta dentro (D28).

**D313. Los campos se pueden saltar.** Nada cierra el paso: se puede ir derecho al bosque sin marcar.
- Porqué: lo decidió el usuario. Marcar es una elección, y tiene consecuencias (D314).
- Descartado: un tronco entre campo y campo, que los castañitos apartaban con cada gol.

**D314. Quien marca en los tres campos no recibe ataques en el camino del bosque, salvo que pegue él primero.** Entonces se enfadan y atacan como siempre. A quien no ha
marcado en los tres le atacan como hasta ahora (D42).
- Porqué: lo decidió el usuario. Los goles se notan después, y pegar a quien te ha felicitado pesa más.

**D315. Con el primer gol en cada portería, los castañitos lanzan una resina a la tierra. Solo una por portería.**
- Porqué: lo decidió el usuario. Si no atacan, no hay de dónde sacarla sin pegarles, y para volver a casa hacen falta tres (D200).
- Los demás goles en la misma portería se celebran igual, pero sin resina.
- Descartado: una con cada gol, también con los repetidos, que daría resina sin fin.

**D316. Si se pega a uno, se enfada solo ese. Si se mata a uno, se enfadan todos y ya no se les pasa.**
- Porqué: lo aprobó el usuario. Así una patada sin querer no lo estropea todo.

**D317. Mientras el portero está enfadado se queda quieto, protestando unos segundos.**
- Porqué: lo aprobó el usuario. Es el momento de marcar: darle también sirve.
- El enfado dura 2,5 s. La bellota siguiente (D321) está en el suelo a los 1,3 s, así que queda algo más de un segundo para chutarla.
- Descartado: 5 s, porque al usuario le pareció demasiado rato.
- Darle otra vez mientras protesta no lo alarga.

**D318. Las tres resinas (D200) se piden en la puerta de la casa, y no al salir del bosque.**
- Porqué: lo aprobó el usuario. Desde el bosque se puede volver a los campos y conseguirlas marcando.

**D319. Cómo son los campos:**

- El primer campo, de frente; el segundo, con una roca en medio; y el tercero, el del portero. La portería de este mide 5,7 m, y las otras, 3,4.
- Las porterías, a más de 5 m de la tierra: una patada floja no llega (D24) y hace falta un castañazo, como con el gigante (D138).
- El personaje se para en el borde del césped, en una hilera de piedras bajas. La bellota pasa por encima.
- La bellota cae de un roble, con la sombra que ya tiene. Si se falla, cae otra, sin límite.
- Sin troncos que abrir, la vuelta a casa es un paseo corto y no hace falta atajo.
- La bellota que nadie toca no caduca. Si se la empuja al césped, donde ya no se llega, cuenta como fallada (D321).

**D320. Los farolillos del tramo no dan sombra.** La de la luna sí.
- Porqué: en el modo de la versión web, cada sombra de farolillo costaba casi tanto como el resto de la zona: unos 33 ms por fotograma con todas y unos 13 sin
  ellas, menos que el camino del bosque (16). Apenas se nota la diferencia.
- Descartado: que solo la dieran los que están cerca, porque en la web se calculan igual; y las sombras en dos direcciones en vez de seis, que allí apagan la luz.

**D321. La bellota siguiente empieza a caer en cuanto se ve que el tiro no va a ser gol.** Entre 1,2 y 2,2 s después de chutar ya hay otra lista.
- Porqué: lo pidió el usuario. Antes la fallada se quedaba 4 s en la hierba y había que esperar unos 6.
- Se sabe que no entra si va hacia fuera de los palos, si se ha pasado de largo o si, ya en el césped, vuelve hacia atrás o se está parando.
- Cae desde 6 m y no desde 8,5, como las del gigante, para tardar menos.

**D322. Las bellotas chutadas se quedan 8 s por el campo, así que puede haber varias a la vez.** No retrasan a la siguiente (D321).
- Porqué: lo pidió el usuario. Es más interesante, y desaparecer tan pronto no le gustaba.
- Chocan entre ellas. Si una empuja a otra y la mete, también es gol.
- La que marca también se queda. Solo cuenta entrar de frente, para que no marque otra vez al rodar hacia fuera.
- El portero solo se enfada con un castañazo, no con una que le llegue rodando o que él mismo empuje.
- Descartado: que la fallada desapareciera al chocar con algo.

**D323. El camino empieza subiendo desde la casa y luego gira hacia los campos, en L con la curva redondeada.**
- Porqué: lo pidió el usuario. De la casa se sale hacia arriba por la puerta de atrás (D113), y aparecer ya de lado no cuadraba.
- La puerta de las tres resinas (D318) queda al pie de esa subida.
- Descartado: en diagonal, porque los campos están en línea y la curva lleva mejor hasta el primero.

**D324. Los castañitos celebran el gol saltando desde los arbustos, y uno salta a una piedra de la portería, baila y se va de otro salto fuera de la pantalla.**
- Porqué: lo pidió el usuario. Que salieran hasta delante del personaje a darle la resina era demasiado lento.
- Dura 3 s y no interrumpe: la bellota siguiente cae mientras celebran. Si se marca otro gol entretanto, suena el tanto y siguen a lo suyo.
- La resina (D315) la lanza uno desde su arbusto, y cae en la tierra, al lado del personaje.
- Llevan luz propia, como el bicho del claro, porque a oscuras apenas se les veía.
- Descartado: usar el bicho rojo que baila en el claro, porque es otro personaje y su baile dura más de 7 s.

**D340. Al final también gira, hacia arriba, y así se entra en el camino del bosque.** Es la misma curva que al principio.
- Porqué: está en el mapa del usuario (D333), que aprobó hacerla. Se salía andando hacia la derecha y se aparecía andando hacia arriba.

### Cómo se construye

- **`CampoDeTiro` es una sola escena para los tres campos.** Cambia lo que se le pone dentro: una roca, un portero o nada. Pide una bellota al empezar y otra cada vez que se
  falla o se marca.
- **La bellota es la del gigante**, `Proyectil`, y la portería, la del claro, `Porteria`, que ahora reconoce las dos.
- **`Sendero` es la tierra de un camino que no va recto**: hace la cinta a lo largo de un `Path3D`, con el mismo material de siempre. Servirá para el pueblo.
- **El borde del césped es una capa física nueva**, `vallas`, con la que solo choca el personaje.
- **`Festejo` es una animación**, como la despedida de Norma: los castañitos saltan en los arbustos, uno baila en la portería y otro lanza la resina con `Escondido`. No son `Bicho`, así que no se les
  puede pegar.
- **`Portero` va aparte de `Bicho`.** Solo sabe ir de lado a lado y enfadarse. Como no tiene `Golpeable` ni guarida, no se le puede matar ni suma maldad.
- **`Entrenamiento` sabe en qué campos se ha marcado.** Con los tres, lo apunta en la `Memoria` del personaje, que ya va de una zona a otra.
- **`Jugador` dice si es amigo de los castañitos**: marcó en los tres y no ha matado a ninguno. `Bicho` lo mira antes de avisar, e `Instinto` recuerda si a él le han pegado.

```mermaid
flowchart LR
    C[Claro] <--> I[Casa por dentro]
    I <-- "salir pide tres resinas" --> T[Tramo de goles]
    T <--> B[Camino del bosque]
```

```mermaid
classDiagram
    class Entrenamiento {
        <<Node>>
        campos
        completado()
    }
    class CampoDeTiro {
        <<Node3D>>
        +PackedScene bellota
        +float dura_chutada
        gol()
    }
    class Porteria {
        <<Area3D>>
        gol()
    }
    class Proyectil {
        <<RigidBody3D>>
        +caer_en(sitio)
        +durar(segundos)
    }
    class Portero {
        <<AnimatableBody3D>>
        recorrido y rapidez
        lo que le dura el enfado
        +enfadarse()
    }
    class Cara {
        <<Node>>
        gesto: contento, enfadado o furioso
    }
    class Festejo {
        <<Node3D>>
        +PackedScene regalo
        +celebrar(con_regalo)
    }
    class Jugador {
        <<CharacterBody3D>>
        +amigo_de_los_castanitos() bool
    }
    class Memoria {
        <<RefCounted>>
        ENTRENADO
    }
    class Bicho {
        <<CharacterBody3D>>
    }
    class Instinto {
        <<RefCounted>>
        +enfadado() bool
    }
    Entrenamiento o-- "3" CampoDeTiro : gol
    Entrenamiento --> Memoria : apunta ENTRENADO
    CampoDeTiro *-- Porteria
    CampoDeTiro *-- Festejo
    CampoDeTiro o-- "0..1" Portero
    Portero --> Cara
    Bicho *-- Cara
    CampoDeTiro --> Proyectil : deja caer otra
    Jugador *-- Memoria
    Jugador *-- Maldad
    Bicho *-- Instinto
    Bicho --> Jugador : le pregunta si es amigo
```

`Entrenamiento`, `CampoDeTiro`, `Portero` y `Festejo` son nuevas. `Sendero` también, pero es decorado.

### Un tiro, paso a paso

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant B as Bellota
    participant K as Portero
    participant C as CampoDeTiro
    participant F as Festejo
    participant E as Entrenamiento
    C->>B: caer_en(la tierra)
    P->>B: castañazo desde la tierra
    alt da en el portero
        B->>K: enfadarse()
        K->>K: se para y protesta
    else falla
        B->>B: se va fuera, rebota o se para
    else entra
        B->>C: gol
        C->>E: gol
        C->>F: celebrar(es el primero)
        F-->>P: celebran desde los arbustos y, si es el primero, lanzan una resina
        opt ya van los tres campos
            E->>E: apunta ENTRENADO en la Memoria
        end
    end
    C->>B: durar(8 s), en cuanto se ve en qué acaba
    C->>B: cae otra bellota
```

### Un castañito del bosque

```mermaid
stateDiagram-v2
    [*] --> Mira : te acercas
    state amigo <<choice>>
    Mira --> amigo
    amigo --> Tranquilo : marcaste en los tres y no has matado a ninguno
    amigo --> Ataca : si no
    Tranquilo --> Ataca : le pegas a él
    Tranquilo --> Ataca : matas a uno
```

## Patear árboles

Intención: [0048](intenciones/0048-patear-arboles-y-mas-objetos.md). Estado: implementado y aprobado por el usuario.

Al patear un árbol se mueve la copa, caen unas hojas y suena.

### Decisiones

**D224. Un árbol pateado menea la copa, suelta hojas y suena a madera y a hojas.** Todo depende de si es una patada floja o un castañazo.

| | Patada floja | Castañazo |
|---|---|---|
| Copa | un meneo corto | se inclina hacia donde va la patada y tarda más en pararse |
| Hojas | 3 o 4 | un buen puñado |
| Sonido | un «toc» flojito y un roce | el puñetazo de siempre, un «toc» más grave y más roce |

- Porqué: lo pidió el usuario, tras ver que quien probaba el juego esperaba poder tocar más cosas.
- El tronco no se mueve, no da ningún objeto y se puede repetir todas las veces que se quiera.

**D225. El árbol solo recibe la patada si no hay otra cosa al alcance.** Lo dice `de_fondo`, en su `Golpeable`.
- Porqué: en plena pelea, un tronco más cercano le robaría el golpe al castañito, y en el claro, a la pelota.
- Descartado: a lo más cercano, sin distinguir, como con lo demás (D32).

**D226. También valen los árboles que asoman tras los arbustos, si llega el pie.** La zona que se golpea sobresale 35 cm del tronco. En el claro se llega así
a 6 árboles.
- Porqué: en el claro, el único árbol dentro de la zona por la que se anda es el que está pegado a la casita. Sin esto no se podría patear ningún otro.

**D227. De momento, solo árboles.** Los arbustos y el farol del camino se verán después.

**D228. Las hojas y los sonidos se crean con cada patada y se borran al acabar.** Hasta que se le patea, un árbol solo lleva la zona y la `Sacudida`, parada.
- Porqué: solo en el camino hay más de 300 árboles.
- Descartado: que cada árbol lleve los suyos.

**D229. Los números van en `AjustesSacudida`**, el mismo recurso para todos los árboles.

### Clases

```mermaid
classDiagram
    class Patada {
        <<Area3D>>
    }
    class Golpeable {
        <<Area3D>>
        +bool de_fondo
        +golpear(impulso, fuerte)
        golpeado(impulso, fuerte)
    }
    class Sacudida {
        <<Node3D>>
        +sacudir(impulso, fuerte)
    }
    class AjustesSacudida {
        <<Resource>>
        inclinación, hojas y tono, floja y fuerte
        rapidez y calma del meneo
    }
    class EstallidoDeHojas {
        <<CPUParticles3D>>
        +soltar(velocidad)
        acabado()
    }
    Patada ..> Golpeable : lo de fondo, solo si no hay nada más
    Golpeable --> Sacudida : golpeado
    Sacudida --> AjustesSacudida
    Sacudida ..> EstallidoDeHojas : crea uno por patada
```

- `Sacudida` es la misma pieza en los cinco tipos de árbol: se le dice qué mallas son la copa.
- Las hojas son un `EstallidoDeHojas`, como el de los castañitos al deshacerse, en la escena `hojas_de_arbol.tscn`.

### Una patada a un árbol

```mermaid
sequenceDiagram
    participant A as Patada
    participant G as Golpeable
    participant S as Sacudida
    participant H as EstallidoDeHojas
    A->>A: no hay nada más al alcance
    A->>G: golpear(impulso, fuerte)
    G->>S: golpeado(impulso, fuerte)
    S->>S: empuja la copa, que se menea hasta calmarse
    S->>H: lo crea debajo de la copa y lo suelta
    H-->>S: acabado, y se borra
```

### Lo que hizo falta al implementarlo

- La copa se mueve como un muelle, y cada patada suma empuje al que ya llevara. Así, patear muy seguido no da tirones.
- Las hojas salen de la parte baja de la copa y tardan en deshacerse lo que tardan en llegar al suelo, según lo alto que sea el árbol.
- Los dos sonidos salen de `fuentes/sonidos/arbol.py`.
- El árbol pegado a la casita es parte de su modelo y al principio se quedó fuera: no se podía patear. Ahora lleva su zona y su `Sacudida` en `casita.tscn`, puesta
  donde sale el tronco, que es sobre lo que se menea la copa.
- El árbol que se desploma en la pelea del gigante no se puede patear: usa el modelo suelto, no la escena del árbol.

## Patear muebles y piedras

Intenciones: [0051](intenciones/0051-patear-los-muebles-de-la-casa.md) y [0052](intenciones/0052-patear-piedras.md). Estado: implementado, a falta de que el usuario lo apruebe.

Dentro de casa se pueden patear la cocina, la mesa y la despensa, y fuera, las piedras. Cada cosa suena a lo que es, y lo duro duele.

### Decisiones

**D240. Cada cosa reacciona según de qué está hecha.**

| | Patada floja | Castañazo | Qué tiembla con el castañazo |
|---|---|---|---|
| Cocina, de hierro | «clonc» de cacerola, y vibra un poco | «pooong» grave y largo, y «¡au!» | la casa entera, y los otros muebles traquetean |
| Despensa, de madera hueca | «toc» hueco | golpe hueco, y las puertas traquetean | la casa, bastante menos |
| Mesa, ligera | «toc» | da un saltito, y las patas dan contra el suelo | solo ella |
| Piedra | una piedrita que salta y rueda | golpe seco con gravilla, y «¡au!» | nada |

- Porqué: lo pidió el usuario.
- Descartado, tras probarlo: que tintinearan los tazones de la mesa, que al usuario le sonaba a estrellitas; piedras hechas con unos pocos tonos, que le sonaban
  a bambú.

**D241. El personaje dice «¡au!» al dar un castañazo a algo duro**, que son la cocina y las piedras. Es solo voz: ni daño, ni gesto, ni se pierde el control.
- Porqué: lo pidió el usuario. Los árboles, la mesa y la despensa no duelen, y así tiene más gracia.
- La voz es provisional, hecha por ordenador, hasta que el usuario grabe la suya (D86).
- Descartado, por ahora: que salte a la pata coja, que pide una animación nueva.

**D242. Lo duro se marca con `duro` en `Golpeable`.** Al dar un castañazo a algo duro, `Patada` avisa y suena el quejido, dentro de la escena del personaje.
- Porqué: hay más de veinte piedras, y así no hay que conectar cada una con el personaje.

**D243. Muebles y piedras son de fondo, como los árboles (D225).** La pelota y los castañitos van antes, y el personaje no se gira solo hacia ellos (D237).
- Porqué: en plena pelea una piedra robaría el golpe, y la casa es tan pequeña que estaría siempre girándose.

**D244. Solo se mueve lo que se ve, y siempre vuelve a su sitio.** Nada se rompe ni cambia de sitio, y la despensa no se abre a patadas.
- Porqué: si se abriera, se saltaría lo de recordar el farolillo (D114).

**D245. Lo que hace cada cosa es una `Reaccion` con su `AjustesReaccion`.** Una piedra es la misma pieza que un mueble, con el movimiento a cero y sus sonidos.
- Porqué: otro mueble será otro recurso, sin código nuevo.
- Descartado: reutilizar la `Sacudida` de los árboles, que está hecha para copas y hojas.

**D246. `Retumbo` reparte el temblor por la casa.** Recibe lo que retumba un mueble y hace temblar la cámara y los demás muebles.
- Porqué: así ningún mueble conoce a los otros ni a la cámara.

### Clases

```mermaid
classDiagram
    class Patada {
        <<Area3D>>
        contra_algo_duro()
        contra_algo_que_cansa()
    }
    class Golpeable {
        <<Area3D>>
        +bool de_fondo
        +bool duro
        +bool enemigo
        +cansa_mas() bool
        golpeado(impulso, fuerte)
    }
    class Reaccion {
        <<Node3D>>
        +reaccionar(impulso, fuerte)
        +temblar(fuerza)
        retumba(fuerza, segundos)
    }
    class AjustesReaccion {
        <<Resource>>
        sonidos, movimiento
        y cuánto retumba
    }
    class Retumbo {
        <<Node>>
        +retumbar(fuerza, segundos)
    }
    class CamaraSeguimiento {
        +temblar(fuerza, segundos)
    }
    Patada ..> Golpeable : golpea
    Patada --> Quejido : contra_algo_duro
    Patada --> Jugador : contra_algo_que_cansa, gasta aguante
    Golpeable --> Reaccion : golpeado
    Reaccion --> AjustesReaccion
    Reaccion --> Retumbo : retumba, solo en casa
    Retumbo --> CamaraSeguimiento
    Retumbo --> Reaccion : los demás muebles
```

### Un castañazo a la cocina

```mermaid
sequenceDiagram
    participant A as Patada
    participant G as Golpeable
    participant R as Reaccion de la cocina
    participant T as Retumbo
    participant Q as Quejido
    A->>G: golpear(impulso, fuerte)
    G->>R: golpeado(impulso, fuerte)
    R->>R: «pooong» y vibra
    R->>T: retumba(fuerza, segundos)
    T->>T: tiemblan la cámara, la mesa y la despensa
    A->>Q: contra_algo_duro, «¡au!»
```

### Lo que hizo falta al implementarlo

- Los sonidos salen de `fuentes/sonidos/muebles.py`, `piedra.py` y `quejido.py`. Hay tres «¡au!» y suena uno al azar. Llevan un silencio al principio, para que
  se oigan después del golpe.
- Los números de cada cosa están en `configuracion/reacciones/`.
- La zona que se golpea queda por dentro de lo que choca, para que no duela una piedra a la que no se llega. A las de detrás del borde no siempre llega el pie.
- Las puertas de la despensa traquetean también abiertas: el movimiento se suma a donde estén.
- Los taburetes saltan con la mesa, porque son el mismo modelo.
- Si la cámara recibe dos temblores en el mismo paso, el del castañazo y el del retumbo, se queda con lo más fuerte y lo más largo.

## El buzón y los farolillos se doblan

Intención: [0048](intenciones/0048-patear-arboles-y-mas-objetos.md). Estado: implementado y aprobado por el usuario.

Al patear el buzón o el farolillo del bosque, el mástil se curva como una vara. Con un castañazo se queda algo torcido.

### Decisiones

**D249. El mástil se curva desde abajo y se balancea hasta pararse**: poco con la patada floja y bastante más con el castañazo. La caja o el farol que lleva encima
van con él, y la luz también, así que las sombras de alrededor se mueven.
- Porqué: lo pidió el usuario.
- Vale para el farolillo del bosque. Los cinco de detrás de la casa son la misma escena, pero hasta allí no se llega (D127).

**D250. El castañazo lo deja algo torcido hacia donde se le dio, hasta un tope. Pateándolo desde el otro lado se endereza**, y solo cuando está recto se dobla hacia
allí.
- Porqué: lo eligió el usuario, por la gracia que tiene.
- La patada floja solo lo balancea.
- Al salir de la zona y volver está recto otra vez.
- Descartado: que volviera siempre a quedar recto, como los árboles y los muebles.

**D251. No duele ni gasta el doble (D182, D242), y es de fondo (D243).** Se patea un palo de madera, como en los árboles.

**D252. El buzón suena a caja de chapa hueca, y el farolillo, a madera con un traqueteo sordo de metal.** Con el castañazo, además, cruje el palo.
- Sin tintineos agudos, que al usuario le sonaban a estrellitas (D240).

**D253. `Mastil` dobla y `Reaccion` suena.** Son dos piezas sueltas que oyen el mismo golpe. `Mastil` reparte el doblez entre los huesos del modelo, así que sirve para
cualquier cosa clavada en el suelo.
- Descartado: meter el doblez en `Reaccion`, que inclina las cosas enteras y siempre las devuelve a su sitio.
- Descartado: doblarlo con el material, que habría que copiar para cada farolillo.

### Clases

```mermaid
classDiagram
    class Golpeable {
        <<Area3D>>
        golpeado(impulso, fuerte)
    }
    class Mastil {
        <<Node>>
        +doblar(impulso, fuerte)
    }
    class AjustesMastil {
        <<Resource>>
        cuánto se dobla, cuánto queda
        torcido y el tope
    }
    class Reaccion {
        <<Node3D>>
        +reaccionar(impulso, fuerte)
    }
    Golpeable --> Mastil : golpeado
    Golpeable --> Reaccion : golpeado
    Mastil --> AjustesMastil
    Mastil --> Skeleton3D : gira cada hueso una parte
    Skeleton3D --> OmniLight3D : la luz va en la punta
```

### Un castañazo

```mermaid
flowchart TD
    A[Castañazo] --> B{¿Está torcido hacia quien patea?}
    B -- sí --> C[Se endereza un poco]
    B -- no --> D[Se tuerce un poco más, hasta el tope]
    C --> E[Se balancea hasta quedar así]
    D --> E
```

### Lo que hizo falta al implementarlo

- El buzón era parte de la malla de la casita. Ahora es un modelo aparte, `buzon.glb`, con su escena, y sale del mismo `casita.py`. El resto de la casita no cambia.
- Los dos llevan cinco huesos en fila, que pone `fuentes/mastil.py`, y el palo está partido en más trozos para que la curva salga suave.
- La luz del farolillo va en un `BoneAttachment3D`, en el último hueso.
- Los números están en `configuracion/ajustes_mastil.tres`, y los sonidos salen de `fuentes/sonidos/mastiles.py`.
- Lo que choca no se mueve: el personaje se para en el pie del palo, aunque esté torcido.

## Bichos del bosque: el castañito

Intención: [0017](intenciones/0017-golpear-cosas-y-enemigos.md). Estado: implementado y aprobado por el usuario.

El primer bicho es el castañito, un escarabajo gordo y gruñón que cuida su trozo de bosque. Si te acercas, avisa y embiste. Se le gana a la
carrera, a castañazos, y si se estampa queda a tiro.

### Decisiones

**D37. El primer bicho es un escarabajo gordito y gruñón.** Redondo, patas cortas, cuerno romo y ojitos que brillan de noche.
- Porqué: impone un poco, pero hace gracia, y pega con el encapuchado.
- Descartado: erizo de castaña; seta con patas; bola de hojas; casi una silueta negra; un escarabajo realista.
- El aspecto concreto se decidió después, en D61.

**D61. Es un rinoceronte redondo con máscara.** El cuerpo es una esfera oscura. Las alas son un caparazón a gajos con reborde que lo cubre por
detrás y no tapa la cara. La cara es una máscara abombada, un pentágono con la punta hacia abajo, con los ojos recortados y el cuerno. Las
patas son curvas lisas con un piececito redondo. El dibujo de referencia es `fuentes/escarabajo/referencia.png`.
- Porqué: lo dirigió el usuario boceto a boceto. Es redondo y simpático, y la máscara y el cuerno se reconocen de lejos y de noche.
- Descartado: el primer modelo, naranja y con la cabeza aparte; la máscara plana o redonda; las alas como un manto hasta el suelo; los pelillos;
  las patas con rodillas, dedos y uñas, porque daban miedo.

**D38. Avisa y embiste.** Te ve, se para un momento temblando y se lanza en línea recta.
- Porqué: da tiempo a apartarse o a esperarlo con una patada.
- Descartado: perseguir y empujar al tocar; atacar a saltos.

**D39. Si se estampa contra un árbol o una roca, se queda panza arriba** unos segundos, moviendo las patas. Cada patada que recibe así vuelve a
empezar la cuenta, y mientras se le den no se levanta.
- Porqué: el escenario sirve para pelear, y fallar le cuesta. Lo de alargarlo a patadas lo pidió el usuario el 2026-12-24.
- Descartado: que frene y repita; que se canse siempre, choque o no.

**D40. Aguanta dos castañazos, y solo lo remata un castañazo.** Dos patadas normales lo debilitan tanto como uno, pero por muchas que se le den no
lo matan, ni panza arriba. Cada golpe lo lanza y lo aturde. Panza arriba basta un castañazo, aunque no haya recibido ningún golpe y se haya
volcado él solo al estamparse.
- Porqué: lo decidió el usuario tras probarlo. Volcarlo no lo mata, pero da tiempo a coger carrera para rematarlo. Lo de panza arriba lo
  pidió el 2026-12-24.
- Descartado, tras probarlo: que muriera siempre de un castañazo, de tres patadas normales o de cualquiera panza arriba.
- Descartado: que muera siempre de una; siempre de tres.

**D41. El parry, una patada en plena embestida, lo despide panza arriba**, más lejos que una normal, y debilita como un castañazo aunque sea
floja: de los dos golpes que hacen falta es uno. Pero no lo remata: el último tiene que ser fuerte, también si es un parry.
- Porqué: premia esperar y acertar. Que cuente como uno de los golpes lo pidió el usuario el 2026-12-24.
- Descartado, tras probarlo: que un parry flojo también lo rematara. Con dos seguidos moría sin ningún golpe fuerte, y al usuario no le gustó.
- Descartado: que cuente como cualquier otra; que de frente gane él.

**D42. Tiene su zona.** Pasea por ella, ataca si te acercas y, si te alejas, lo deja y vuelve.
- Porqué: va con la calma del juego. Pelear se elige.
- Descartado: que persiga mucho rato; que solo ataque si se le provoca.

**D43. Si te da, sales despedido y caes de culo.** Te levantas en menos de un segundo. Si otro te da mientras tanto o nada más
levantarte, vuelves a caer.
- Porqué: se nota y hace gracia, sin quitar nada.
- Uno solo no puede tenerte siempre en el suelo: después de embestir descansa 1 s y avisa otra vez, y tú tardas 0,8 s en levantarte.
- Descartado, tras probarlo: 1,5 s de protección al levantarse. El usuario vio que lo golpeaban y no pasaba nada.
- Descartado: quedarse de pie mareado; solo el empujón.

**D44. Al morir se deshace en hojas y no suelta nada.** A los pocos segundos sale otro andando de su guarida, un agujero entre raíces, aunque el
personaje esté al lado.
- Porqué: el bosque no se queda vacío y siempre hay con quién pelear. Se pelea por gusto, no para conseguir materiales.
- Descartado, tras probarlo: que esperase 30 s y a que el personaje estuviera lejos y sin mirar.
- Descartado: que solo vuelva al irse de la zona.
- Cambia con la D99: el usuario pidió el 2026-12-24 que suelten resina.

**D66. Entre las hojas saltan trocitos del castañito**: cuernos, patas y alas en miniatura, de uno a tres de cada, al azar. Las hojas son
de tonos marrones, como él, y no de los colores del suelo.
- Porqué: lo pidió el usuario el 2026-12-24. Son solo un adorno: desaparecen con las hojas y no se recogen.
- Las formas son una lista en la escena del castañito, así que otro bicho puede soltar las suyas sin código nuevo.

**D67. El golpe final lo deshace en el sitio, y el personaje lo atraviesa sin frenarse.**
- Porqué: lo pidió el usuario el 2026-12-24. Rematarlo a la carrera no corta la carrera.
- Descartado, tras probarlo: que saliera despedido 0,2 s y se deshiciera en el aire.

**D68. Se llaman castañitos.** Es su nombre en el juego y en los documentos. Los archivos, las carpetas y los nodos siguen llamándose
`escarabajo`.
- Porqué: lo pidió el usuario el 2026-12-24. El nombre de los archivos no se ve al jugar, y así se evitan eñes en las rutas.

**D349. Tienen dos caras: contentos, con los ojos en arco hacia abajo (`∩ ∩`), y enfadados, como hasta ahora.** Los dos en el mismo amarillo.
Intención: [0069](intenciones/0069-castanitos-con-ojos-contentos.md).

| Quién | Contento | Enfadado |
|---|---|---|
| Los que celebran los goles (D295) | siempre | nunca |
| El portero (D296) | siempre que no proteste | mientras protesta (D317), con los ojos rojos |
| Los del camino del bosque | si es amigo (D314) y no se le ha pegado | si no; al matar a uno, todos (D316) |
| El gigante (D139) | en el camino pacífico, toda la pelea | en el neutro y en el malvado |

- Porqué: lo pidió el usuario. En el bosque, la cara sigue la misma regla que decide si atacan, así que nunca engaña.
- Los que se van volando (D220) siguen enfadados: solo salen si se ha matado al gigante.

**D350. Al embestir se les ponen los ojos rojos: desde la última sacudida (D65) hasta que acaba la embestida.** Son 0,2 s de aviso y lo que dure la
carrera. Da igual cómo acabe: si frena, si se estampa o si le dan, vuelven al amarillo.
- Porqué: lo pidió el usuario.

**D351. La cara es `Cara`, un nodo con tres gestos: contento, enfadado y furioso, que es enfadado con los ojos rojos.** La usan el castañito, los de adorno,
el portero y el gigante. Los ojos son huecos de la máscara, así que el modelo trae dos máscaras y se enseña una.
- Porqué: con un solo gesto no se puede estar contento y con los ojos rojos a la vez.
- Descartado: tapar parte del hueco de siempre desde el shader, porque alrededor del arco se vería el hueco viejo.

### Cómo se porta

```mermaid
stateDiagram-v2
    [*] --> Paseando : sale de la guarida
    Paseando --> Avisando : te ve cerca
    Avisando --> Embistiendo : acaba el aviso
    Avisando --> Paseando : te alejas
    Embistiendo --> Paseando : frena sin chocar o te da
    Embistiendo --> Volcado : se estampa o recibe una patada
    Paseando --> Lanzado : patada normal
    Avisando --> Lanzado : patada normal
    Lanzado --> Paseando : se recupera
    Volcado --> Paseando : se da la vuelta
    Lanzado --> Muerto : castañazo final
    Volcado --> Muerto : castañazo final
    Embistiendo --> Muerto : parry final, si es fuerte
    Muerto --> [*] : hojas
```

El castañazo final lo mata en cualquier momento, también paseando o avisando.

### Cómo se construye

**D45. `Bicho` es un solo tipo, y el castañito es una escena con sus números en `AjustesBicho`.** Otro bicho que embista será otra escena y
otros ajustes.
- Porqué: se añaden bichos sin código nuevo.
- Descartado: una clase por bicho.

**D46. La regla va aparte, en `Instinto`**, como `Aguante` y `Zoom`. Decide en qué estado está el bicho y cuántas patadas aguanta, sin saber de
nodos, física ni animaciones. `Bicho` le cuenta lo que pasa y hace lo que toque.

**D47. La patada dice si es un castañazo.** `Golpeable` pasa a dar el impulso y si el golpe es fuerte. Así, el
golpe que remata al castañito es siempre uno de los que suenan a puñetazo: es el mismo dato. La pelota deja de necesitar su propio límite para saber cuándo suena.

**D48. `Guarida` cuida de un solo bicho**: lo saca, marca el centro de su zona y, cuando muere, espera para sacar otro.

**D49. El culetazo es una regla del personaje, `Derribo`**, que sabe si está en el suelo.

```mermaid
classDiagram
    class Guarida {
        <<Node3D>>
        +PackedScene bicho
        radio de la zona
        espera para sacar otro
    }
    class Bicho {
        <<CharacterBody3D>>
        +AjustesBicho ajustes
        +salir_de(agujero)
        +recibir(impulso, fuerte)
        muerto()
    }
    class Instinto {
        <<RefCounted>>
        +estado() Estado
        +avanzar(delta, ve_al_jugador)
        +chocar()
        +parar()
        +recibir_patada(fuerte)
    }
    class AjustesBicho {
        <<Resource>>
        a cuánto ve y cuánto avisa
        velocidad y largo de la embestida
        castañazos que aguanta
        patadas que valen por uno
        tiempo lanzado y volcado
        empujón al personaje
    }
    class Golpeable {
        <<Area3D>>
        +golpear(impulso, fuerte)
        golpeado(impulso, fuerte)
    }
    class Jugador {
        <<CharacterBody3D>>
        +derribar(impulso)
        +atravesar()
    }
    class Derribo {
        <<RefCounted>>
        +en_el_suelo() bool
        +avanzar(delta)
    }
    Guarida --> Bicho : saca uno
    Bicho *-- Instinto
    Bicho --> AjustesBicho
    Instinto --> AjustesBicho
    Bicho *-- Golpeable : hijo
    Golpeable --> Bicho : golpeado
    Bicho --> Jugador : derribar, atravesar
    Jugador *-- Derribo
```

Números para empezar, que se afinan probando:

| Qué | Valor |
|---|---|
| Tamaño | 0,45 m de alto, un poquito más que la pelota, que mide 0,4. Lo decidió el usuario |
| Te ve a | 5 m |
| Aviso | 0,8 s |
| Embestida | 7 m/s, hasta 6 m. Andando se va a 2,5 y esprintando a 9 |
| Panza arriba | 3 s; otra patada vuelve a empezar la cuenta |
| Aguanta | 2 castañazos, o uno panza arriba; un parry flojo o 2 patadas normales debilitan como uno, pero no lo rematan |
| Lanzado por una patada normal | 1 s |
| Empujón al personaje | 2 m |
| En el suelo | 0,8 s; otro golpe vuelve a empezar la cuenta |
| Zona | 6 m alrededor de la guarida |
| Sale otro | A los 4 s, esté donde esté el personaje |
| Descanso | 1 s, después de embestir, de una patada o de estar volcado |

### Lo que hizo falta al implementarlo

- **Descansa 1 s antes de volver a avisar.** Sin eso encadenaba embestidas y no daba tiempo a darle una patada.
- **Una vez que avisa, hay que alejarse 1 m más** para que lo deje, para que no dude justo en el límite.
- **Se estampa contra cualquier cosa sólida**, también contra los arbustos que cierran el bosque.
- Solo hace caso a quien entra en su zona, y frena antes de salirse de ella.
- De momento suena como el bote de la pelota al recibir una patada y al estamparse. No tiene sonidos propios.
- El centro de su zona es la salida de su guarida.
- **Sale del fondo del agujero andando**, y hasta que no está fuera no ve, no choca ni se le puede golpear. Así no se le ve aparecer de la nada.
- **Una patada no lo manda a más de 5 m.** Con la fuerza de la pelota, el primer castañazo lo dejaba hasta a 19 m, muy fuera de su zona.
- **Muere en el sitio:** con la última patada se deshace donde está, y el personaje pasa a través (D67). Si se había parado contra él
  antes de que llegara el pie, recupera la velocidad que traía.
- `EstallidoDeHojas` suelta las mismas hojas que `Hojarasca`, y un estallido más por cada forma de trozo. El giro lo pone el shader
  (`volteo.gdshaderinc`), porque las partículas no lo hacen solas.
- Los trozos salen del propio modelo: `escarabajo.py` los exporta aparte, en `trozos.glb`, y Godot guarda cada uno como una malla suelta.
- **Al caer, el personaje mira a quien le ha dado** y se le corta la patada que estuviera dando. Leyendo una carta no se le puede derribar.
- Los números del culetazo están en `AjustesJugador`; el empujón, en `AjustesBicho`, porque depende de quién lo dé.
- El culetazo suena como el bote de la pelota, más grave. El sonido de las hojas sale de `fuentes/sonidos/hojas.py`.
- La guarida sale de `fuentes/guarida/guarida.py`, y la animación `derribo`, de `fuentes/encapuchado/esqueleto.py`.
- **La cabeza gira sobre el centro de la esfera**, así la máscara resbala por el cuerpo sin separarse de él.
- **Cada pie calcula su sitio en el suelo** en todas las animaciones, y al andar retrocede lo mismo que avanza el cuerpo. Al cambiar el paso en
  `escarabajo.py` hay que cambiar también `velocidad_de_la_animacion` en `configuracion/ajustes_escarabajo.tres`.
- El modelo sale de `fuentes/escarabajo/escarabajo.py`.

## Escena de pruebas: el camino del bosque

Intención: [0019](intenciones/0019-escena-de-pruebas.md). Estado: implementado y aprobado por el usuario.

Un trozo de bosque de noche con un camino recto hacia arriba, para probar la pelea con los castañitos.

### Decisiones

**D50. Es un trozo de bosque de verdad**, de noche, con los árboles, las rocas y la hierba del claro. Un camino recto sube por el medio y hay
bosque a los dos lados.
- Porqué: se prueba con la sensación del juego, y puede acabar siendo una zona suya.
- Descartado: un terreno liso con bloques.

**D51. Se puede salir un poco del camino.** A cada lado hay una franja con árboles y rocas sueltos, y detrás el bosque cerrado.
- Porqué: hay sitio para esquivar y contra qué estampar al castañito.
- Descartado: un pasillo cerrado; un bosque ancho por el que andar del todo.

**D52. Hay cuatro guaridas, repartidas por los lados.** Primero un castañito solo, para aprender; pasada la piedra, otro escondido detrás de un
árbol, a la derecha; más arriba, dos cerca uno del otro.
- La cuarta la pidió el usuario después, detrás de ese árbol. En la escena es `Guarida4`, aunque sea la segunda que se encuentra.
- Descartado: una sola; cinco o seis.

**D53. Se empieza en un sitio seguro**, a la entrada, con un farolillo. Los castañitos no llegan hasta allí.
- Porqué: prueba el primer pilar del [GDD](GDD.md), el refugio frente al bosque.

**D54. El camino acaba cortado por un montón de rocas**, como si continuara detrás. Sustituida por D95.
- Porqué: deja intriga y no hay que inventar todavía qué hay más allá.
- Descartado: un claro con el encuentro grande; un árbol enorme.

**D55. El camino es de tierra con hojas secas y suena a tierra**, con los pasos de arena que ya había elegido el usuario. Fuera, a hierba.
- Descartado: que suene todo a hierba; una franja de hierba pisada.

**D56. De momento solo hay castañitos.** Queda sitio para recolectar y fabricar la luz, que se diseñan después.
- Porqué: primero, que pelear dé gusto.
- Descartado: meter la pelota; esperar a tenerlo todo.

**D63. Una piedra grande corta el camino a la altura de la primera guarida.** Hay que rodearla: por la izquierda se pasa pegado a la guarida; por la
derecha hay un hueco estrecho, más lejos del castañito.
- Porqué: lo pidió el usuario. Sin ella se podía correr todo recto y pasar de largo.
- También sirve para que el castañito se estampe. Justo detrás de ella, al personaje se le sigue viendo de cintura para arriba.

### Plano

```text
        bosque cerrado
  ♠♠♠♠♠♠♠ : : ♠♠♠♠♠♠♠   54 m   hasta aquí se atreve a llegar sin luz
  ♠♠♠♠♠♠♠ : : ♠♠♠♠♠♠♠   47 m   el bosque se cierra y se queda a oscuras
  ♠♠  ●   : :   ♠  ♠♠
  ♠♠ (3)  : :  ●   ♠♠   37 m   guarida 3, a la izquierda
  ♠♠   ♠  : :      ♠♠
  ♠♠ ●    : :  (2) ♠♠   32 m   guarida 2, a la derecha
  ♠♠      : :   ♠  ♠♠
  ♠♠  ♠   : : ●(4) ♠♠   25 m   guarida 4, a la derecha, detrás del árbol
  ♠♠      : :   ♠  ♠♠
  ♠♠ (1)  ●●●  ●   ♠♠   17 m   guarida 1, a la izquierda, y la piedra que corta el camino
  ♠♠  ●   : :  ♠   ♠♠
  ♠♠      : :      ♠♠    9 m   hasta aquí es seguro
  ♠♠   *  : :      ♠♠    3 m   farolillo
  ♠♠♠♠♠♠  : :  ♠♠♠♠♠♠    0 m   entrada

  : :  camino, 3 m     ♠ árbol     ● roca     franjas de 6 m a cada lado
```

La zona de cada castañito llega a 6 m de su guarida y la embestida se frena en ese límite, así que el primero nunca pasa de los 11 m.

### Cómo se construye

**D57. Lo común a los exteriores de noche pasa a una escena, `exterior_de_noche.tscn`**: cielo, luna, personaje, cámara, sonido de ambiente e
interfaz. El claro y el camino la usan, y cada uno pone su terreno.
- Porqué: un cambio en la cámara o en la luz vale para los dos.
- Descartado: copiarlo todo en cada escena, que haría que se fueran separando.
- Coste: hay que tocar la escena del claro, y comprobar que sigue igual.

**D58. El suelo dice cómo suena, no el personaje.** Un nodo `Terreno` marca una zona con sus pasos. `Pasos` y la pelota usan el del terreno en el
que están y, fuera de todos, hierba.
- Porqué: más adelante las losas del claro solo necesitan su `Terreno`.

**D64. Los castañitos suenan al andar con los mismos pasos que el personaje**, a hierba o a tierra según dónde pisen, un poco más agudos y flojos.
- Porqué: lo pidió el usuario. Además, se les oye venir.
- Usan el mismo nodo `Pasos`, que ahora recibe en qué animaciones se pisa y cada cuánto puede sonar como mucho: con seis patas tan rápidas, sonar en
  cada pisada sería un redoble.
- Descartado: un guion de pasos aparte para los bichos.

**D65. Cuando se sacude para avisar, suena una maraca.** Cada golpe de semillas va con un vaivén del cuerpo. La última
sacudida, un instante antes de salir corriendo, suena mucho más fuerte, y con ella el castañito da un pasito atrás para coger impulso.
- Porqué: lo pidió el usuario. Además, se sabe que va a embestir aunque no se le esté mirando, y el golpe final marca cuándo esquivar.
- El pasito es de verdad: retrocede 17 cm en 0,2 s, dentro de los 0,8 s que ya duraba el aviso. Si en ese momento se le da una patada, sale lanzado
  como siempre.
- Sale de `fuentes/sonidos/sonajero.py`. La maraca va en bucle, así que vale para cualquier duración del aviso.

**D59. Los pasos de tierra se igualan con los de hierba** en duración, volumen y eco de sitio abierto, para que no choquen al cambiar de suelo.

**D60. El juego sigue empezando en el claro.** Al camino se llega por la puerta de la casita (D89); para probarlo, la escena también se puede abrir
aparte.

```mermaid
flowchart TD
    E[exterior_de_noche.tscn<br/>cielo, luna, personaje, cámara, ambiente, interfaz]
    C[claro.tscn<br/>casita, pelota, llave, rocas, bosque] --> E
    B[camino_del_bosque.tscn<br/>camino, farolillo, árboles, rocas] --> E
    B --> T[Terreno<br/>suena a tierra]
    B --> G[Guarida x4]
    G --> S[escarabajo.tscn]
```

### Lo que hizo falta al implementarlo

- **La boca de cada guarida mira un poco hacia la cámara**, para que se vea el agujero.
- **Los troncos ahora chocan**, en la escena de cada árbol. En el claro no se nota, porque quedan por fuera del borde.
- **`Terreno` es un `Area3D`** en una capa de física propia, `terrenos`, y su forma marca hasta dónde llega. La hierba no lleva ninguno: es lo que
  suena fuera de todos.
- **La entrada la cierran los mismos arbustos que los lados.** Se ve poco, porque la cámara mira hacia arriba.
- `Sotobosque` tiene una lista de rectángulos despejados, para que el camino siga limpio donde se cierra el bosque.
- Las hojas secas las reparte `Hojarasca`. Son un dibujo, no se mueven al pisarlas.
- Los árboles y las rocas están sueltos en la escena, para poder moverlos en el editor.

## El final del camino, a oscuras

Intención: [0025](intenciones/0025-final-del-bosque-oscuro.md). Estado: implementado y aprobado por el usuario.

Al final del camino el bosque se cierra y se queda a oscuras. Parece que se puede pasar, pero sin luz el personaje no se atreve.

### Decisiones

**D95. En vez de rocas, los árboles se juntan a los lados y el camino sigue entre ellos hasta perderse en lo negro.**
- Porqué: lo pidió el usuario. Tiene que parecer que se puede pasar, y da un motivo para fabricar la luz (0018).
- Sustituye al montón de rocas (D54).

**D96. Se para él solo.** Entra unos pasos, cada vez más despacio, hasta que no se atreve a seguir. De lado y hacia atrás se mueve como siempre. Si
entra esprintando, el sprint se corta en cuanto ya no le dejan ni correr.
- Porqué: se entiende que es él quien no quiere seguir.
- Descartado: un tope invisible, que se nota como una pared; que todo se ponga negro y aparezca de nuevo a la entrada.

**D97. Al pararse sale el susurro «Necesito algo de luz para avanzar.»**, que ahora cambia según lo que se lleve (D122), cada vez que lo intenta. Se va al echarse atrás, o a los 12 s como los demás.
- Porqué: la frase es del usuario. Repitiéndolo siempre se entiende por qué no se pasa.
- Descartado: que saliera solo la primera vez.

**D98. Lo hace `Reparo`, un nodo que marca dónde empieza y hasta dónde se atreve.** Le pone un tope de velocidad al personaje hacia ese lado y avisa
de cuándo duda y cuándo desiste. No sabe nada de la luz ni del susurro: se unen con señales en la escena.
- Porqué: sirve para otros sitios que den reparo, y cuando exista la luz bastará con quitarlo.
- `Susurro` gana la opción `repetible`; los del claro siguen saliendo una sola vez.

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant R as Reparo
    participant J as Jugador
    participant S as Susurro
    P->>J: anda hacia lo oscuro
    loop mientras está dentro
        R->>J: frenar_hacia(dirección, tope), cada vez menor
    end
    R->>S: duda
    S->>S: «Necesito algo de luz para avanzar.»
    P->>J: se da la vuelta
    Note over J: hacia atrás no lo frena nada
    R->>S: desiste
    S->>S: se va, y queda listo para la próxima
```

### Lo que hizo falta al implementarlo

- La oscuridad son dos luces negativas, como la del principio del camino: `Oscuridad` y `OscuridadDelFondo`, en `BosqueCerrado`.
- Donde ya no se llega, los árboles tapan también el camino. Sin ellos se veía el cielo al fondo.

## Resina para la luz

Intención: [0026](intenciones/0026-resina-para-alimentar-la-luz.md). Estado: soltar y coger la resina, implementado y aprobado por el
usuario. Falta alimentar la luz, que se diseñará aparte.

Los castañitos sueltan gotas de resina al pelear con ellos. Con ella se alimenta la luz que hará falta para entrar en lo oscuro, que se diseñará
con la intención [0018](intenciones/0018-recolectar-y-fabricar.md).

### Decisiones

**D99. Los castañitos sueltan resina**, en gotas de ámbar que brillan un poco en el suelo.
- Porqué: el usuario pidió algo con lo que alimentar la luz. La resina arde, es del bosque y se ve bien de noche.
- Cambia la D44, que decía que no soltaban nada.
- Descartado: aceite de castaña, que en el suelo se ve peor; cera.

**D100. Sueltan una gota por cada parry, otra cada vez que se estampan y otra al morir, y se suman.** Rematarlo con un parry fuerte da dos. Estamparse
es lo mismo que en la D39: embistiendo, contra un árbol, una roca o cualquier cosa sólida.
- Porqué: lo pidió el usuario. Premia esperar la embestida, tanto si se acierta la patada como si se esquiva.
- Descartado: que el parry que lo remata dé solo una; que al morir suelte más.

**D101. Se coge con Espacio**, como la llave.
- Porqué: lo decidió el usuario. Usa lo que ya hay, `Interactuable` y `Recogible`.
- Descartado: cogerla al pasar por encima; que vaya directa al personaje.

**D102. La luz solo se gasta en lo oscuro**, como el final del camino, y la resina la rellena.
- Porqué: en el resto del bosque no hay prisa, y va con la calma del juego.
- Descartado: que se gaste siempre; que no se gaste y crezca con la resina.

**D103. De cada castañito solo da resina el primer choque.** Los parrys y la muerte cuentan siempre.
- Porqué: los choques no lo debilitan, y esquivándolo una y otra vez se sacaría resina sin fin y sin pelear.
- Descartado: que cada choque dé una.

**D104. La escena de hallazgo sale la primera vez que se coge algo, y a partir de ahí solo suena.** Lo decide `Jugador`, que avisa con `encontrado`
cuando guarda algo que aún no llevaba. Vale para todo lo que se coge, también la llave y la carta.
- Porqué: la primera gota se explica, y las demás no cortan la pelea.
- Descartado: que cada recogible se conecte con la escena de hallazgo, porque las gotas no existen hasta que un bicho las suelta.

**D105. Las gotas no desaparecen y no hay tope de las que se llevan.** Se quedan donde cayeron, también al volver de otra zona.
- Porqué: no hay prisa por cogerlas en plena pelea. El tope se pensará con la luz.

**D106. `Instinto` decide cuándo toca soltar gotas y cuántas, y `Bicho` las deja caer.** La gota es un `Recogible` escondido dentro del bicho,
como la llave en la pelota (D76), pero con su propio dibujo, que `Escondido` mueve con el destello.
- Porqué: es una regla de la pelea, como cuántos golpes aguanta. Solo hay un destello en pantalla (D77), y con varias gotas en el suelo no se
  distinguirían.
- Qué gota suelta va en la escena del bicho. Otro bicho puede soltar otra cosa, o nada.

**D107. Es un trozo de ámbar con la máscara de un castañito dentro, pequeñita.** Es redondo y achatado por los polos, con unas caras rotas por arriba y
tres bultos suaves a los lados. Brilla como si estuviera mojado, con remolinos como de miel. La imagen sale de un modelo 3D con el acabado a tinta de la
llave (D11). El contorno oscuro es solo de la resina; la máscara no lleva. En el suelo se ve la misma forma en pequeño.
- Porqué: lo dirigió el usuario, que pensaba en un fósil en ámbar. La máscara dice de quién sale.
- Descartado, tras verlo en propuestas: la gota de la primera versión; el canto liso, el racimo y el trozo con corteza; los goterones y los chorreones,
  que daban asco; más bultos; una hoja de arce dentro, como la de la llave.

### Clases

```mermaid
classDiagram
    class Instinto {
        <<RefCounted>>
        +chocar()
        +recibir_patada(fuerte)
        suelta(gotas)
    }
    class Bicho {
        <<CharacterBody3D>>
        +PackedScene gota
    }
    class Escondido {
        <<Node>>
        +Node3D dentro_de
        +Node3D dibujo
        +salir(impulso)
    }
    class Recogible {
        <<Node>>
        +Objeto objeto
        recogido(objeto)
    }
    class Jugador {
        <<CharacterBody3D>>
        +guardar(objeto)
        encontrado(objeto)
    }
    Bicho *-- Instinto
    Instinto --> Bicho : suelta
    Bicho --> Escondido : crea la gota y la saca
    Recogible --> Jugador : guardar
    Jugador *-- Mochila
    Jugador --> EscenaDeHallazgo : encontrado
```

### Por decidir

- Cómo se rellena la luz, y qué pasa si se apaga dentro de lo oscuro. La D98 cuenta con quitar el `Reparo` cuando exista la luz. Si la luz se
  puede gastar, tendrá que volver.

### Lo que hizo falta al implementarlo

- **Las gotas saltan hacia donde sale despedido el castañito**: por delante de quien le ha dado, o lejos de aquello contra lo que se ha estampado. Si
  son dos, se separan.
- El modelo, el de la imagen y el del suelo, sale de `fuentes/resina/ambar.py`; el dibujo a tinta, de `fuentes/resina/acabado.py`; y los sonidos de
  caer y de coger, de `fuentes/sonidos/resina.py`.
- La máscara sale del modelo del castañito, con su cuerno y sus ojos. Solo está en la imagen: en el suelo, de tan pequeña, no se vería.

## Tres resinas para volver a casa

Intención: [0043](intenciones/0043-tres-resinas-para-volver-a-casa.md). Estado: implementado y aprobado por el usuario.

La primera vez que se va al bosque no se puede volver a casa hasta haber conseguido tres resinas.

### Decisiones

**D200. Con menos de tres resinas, el personaje se para él solo antes de la salida hacia casa**, como ante lo oscuro (D96). Era la del bosque hasta que se hizo
el tramo de goles; ahora es la de este (D318). Con tres o más pasa sin frenarse.
- Porqué: el tope lo pidió el usuario. Pararse así se nota menos que una pared, y usa el `Reparo` que ya hay (D98).
- También se queda quien entre al bosque sin querer. No se atasca: siempre hay castañitos, y sueltan resina sin tener que matarlos (D100).

**D201. Al pararse sale el susurro «Vamos a jugar un poco más con los castañitos.»**, cada vez que lo intenta. Se va al echarse atrás.
- Porqué: la frase es del usuario.

**D202. Cuentan las resinas conseguidas, no las que se lleven.** Una vez se han conseguido tres, siempre se puede volver.
- Porqué: el gigante quita resina (D156) y, si se le mata, no quedan castañitos (D144). Contando las que se llevan, alguien se podría quedar encerrado.
- Las que tira el gigante y se vuelven a coger cuentan otra vez. No importa: a esas alturas ya se tenían las tres.
- Descartado: que haya que llevarlas encima.

**D203. `Mochila` cuenta cuántas veces se ha conseguido cada cosa, y `Requisito` dice cuántas pide y si valen las que ya no se lleven.** El tres se
cambia en el editor. `Reparo` avisa nada más entrar en él, para que quien ya las tenga no note el freno.
- Descartado: apuntarlo en `Memoria`, que obligaría a vigilar la cuenta en otro sitio.

El susurro del farolillo vacío (D122) casi no se verá, porque a por el farolillo ya se va con resina. Se queda para quien la pierda toda con el gigante.

### Un intento de volver

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant R as Reparo, antes de la salida
    participant Q as Requisito, tres resinas
    participant M as Mochila
    participant S as Susurro
    P->>R: anda hacia casa
    R->>Q: duda, comprobar()
    Q->>M: conseguidos(resina)
    alt menos de tres
        Q->>S: no_se_cumple
        S->>S: «Vamos a jugar un poco más con los castañitos.»
        R->>P: lo frena hasta pararlo
        P->>R: se da la vuelta
        R->>S: desiste, se va
    else tres o más
        Q->>R: se_cumple, atreverse()
        P->>P: sigue hasta casa
    end
```

## Pasar de una zona a otra

Intención: [0024](intenciones/0024-la-llave-abre-la-puerta.md). Estado: implementado y aprobado por el usuario.

Con la llave, la puerta de la casita lleva al camino del bosque. Desde allí se vuelve andando hacia el sur.

### Decisiones

**D89. Con la llave, la puerta se abre y se aparece al principio del camino**, como si se hubiera cruzado la casa. El interior no se ve.
Desde la 0.2.0 la casa se cruza de verdad (D113).
- Porqué: lo pidió el usuario. El interior se diseñará aparte, y entonces irá en medio.

**D90. El camino empieza detrás de la casa y se pierde en un bosque más oscuro.** Donde pasa ya no hay piedras. Desde el claro solo se ve: el seto
sigue cerrando el paso.
- Porqué: lo pidió el usuario. Se entiende que la casa está entre el claro y el bosque, y adónde lleva la puerta.

**D127. El camino que se ve detrás de la casa está alumbrado con farolillos.** Son cinco, a los dos lados.
- Porqué: lo pidió el usuario. Si ese camino ya estaba a oscuras, no tenía sentido que luego el personaje no se atreviera a seguir por falta de luz.
- Al fondo se sigue perdiendo en lo oscuro. No hacen sombra: ahí no se llega, y en la web costaría de más.

**D91. Para volver se camina hacia el sur.** El seto del bosque se abre por ahí y el camino sigue hacia lo oscuro. Se aparece en el claro delante de la
puerta, mirando hacia fuera.
- Porqué: lo pidió el usuario. Deshace el mismo recorrido: por detrás de la casa y a través de ella.
- Descartado: que de momento fuera solo de ida.

**D92. La pantalla se funde a negro.** En la puerta se oye cómo se abre, con el personaje quieto. En el camino el
fundido es más corto y se sigue andando mientras dura.
- Descartado: un texto antes de entrar; el fundido sin sonido. Tras probarlo, que sonara también la llave en la cerradura.

**D93. Cada zona se queda como se dejó.** Al salir, la escena se guarda entera en la memoria, parada, y al volver es la misma: la pelota donde estaba, la
carta cogida y el personaje despierto.
- Porqué: no hay que apuntar ni restaurar nada, y lo que se añada a una zona también se conserva.
- Descartado: cargarla de cero, que volvería a empezar dormido; guardar una lista de lo que ha cambiado, que hay que ampliar con cada cosa nueva.
- Lo que se pierde: no sirve para guardar la partida en disco. Se diseñará cuando haga falta.

**D94. Las piezas son tres: `Requisito`, `Salida` y `Viaje`.** `Requisito` (antes `Cerradura`, D120) sabe qué hay que llevar y avisa de si se lleva o no.
`Salida` sabe a qué zona lleva y en qué sitio de ella se aparece. `Viaje` está siempre cargado, hace el fundido, cambia de zona y pasa la mochila.
- Porqué: una puerta con llave dentro de la misma zona usará solo el `Requisito`, y un sendero abierto, solo la `Salida`.
- El sitio en el que se aparece es un `Marker3D` del grupo `llegada`, que se mueve en el editor. Cada zona puede tener varios (D121).
- Descartado: un guion de la puerta que lo haga todo.

### Clases

```mermaid
classDiagram
    class Requisito {
        <<Node>>
        +Objeto objeto
        +Jugador jugador
        +comprobar()
        se_cumple()
        no_se_cumple()
    }
    class Salida {
        <<Node>>
        +String destino
        +StringName llegada
        +float al_irse
        +salir()
    }
    class Viaje {
        <<autoload>>
        zonas visitadas
        +ir(destino, llegada, al_irse)
    }
    class Llegada {
        <<Marker3D>>
        grupo llegada
    }
    Interactuable *-- Requisito : hijo
    Requisito --> Mochila : tiene(objeto)
    Requisito --> Salida : se_cumple
    Requisito --> Golpes : no_se_cumple
    Salida --> Viaje
    Viaje --> Llegada : coloca al jugador
    Viaje --> Jugador : le pasa la mochila y la memoria
```

### Ir y volver

Este es el recorrido de cuando la puerta llevaba directa al bosque. Ahora la casa va en medio (D113), pero cada paso funciona igual.

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant C as Requisito
    participant S as Salida
    participant V as Viaje
    participant Z as Zona nueva
    P->>C: Espacio en el pomo
    alt sin la llave
        C->>C: no_se_cumple, pun pun pun
    else con la llave
        C->>S: se_cumple, suena la puerta
        S->>V: ir(camino del bosque)
        V->>V: funde a negro
        V->>V: guarda el claro, parado
        V->>Z: la carga, o la saca si ya se había visitado
        V->>Z: coloca al personaje en la llegada, con su mochila
        V->>V: se aclara
    end
    P->>S: anda hacia el sur del bosque
    S->>V: ir(claro)
```

### Lo que hizo falta al implementarlo

- **El camino sale de detrás de la casa hacia la derecha**, porque recto lo tapaba el tejado. Se han quitado tres piedras y un árbol, y se han apartado
  otros cuatro árboles.
- **La oscuridad es una luz negativa**, `Oscuridad`, que quita luz a lo que tiene alrededor, también al personaje. Se mueve y se ajusta en el editor.
- **Lo que espera un tiempo dentro de una zona usa un `Timer` propio**, no el del árbol, que seguiría contando con la zona guardada. Se cambiaron el búho
  (`SonidoARatos`) y las guaridas.
- `Viaje` espera unos fotogramas a oscuras tras cargar la zona; si no, el tirón de la carga se comía el fundido.
- La carta sigue yendo antes: hasta cogerla, el pomo está apagado (D20), aunque ya se tenga la llave.
- El sonido de la puerta sale de `fuentes/sonidos/puerta.py`.
- Si se abre suelta la escena del camino y se vuelve al claro, el claro empieza con la siesta a medias. Jugando desde el principio no pasa.

## Interior de la casa y el farolillo

Intención: [0031](intenciones/0031-interior-de-la-casa-y-farolillo.md). Estado: implementado para la versión 0.2.0 y aprobado por el usuario.

La puerta de la casita ya no lleva directa al bosque: se cruza la casa por dentro. En la despensa hay un farolillo vacío que solo se encuentra después
de haber visto lo oscuro del final del camino.

### Decisiones

**D112. El interior es una zona más, sobre fondo negro, con una mesa, una cocina vieja y una despensa.**
- Porqué: lo pidió el usuario.

**D113. Al bosque se va cruzando la casa.** Se entra por la puerta de delante y se sale por una trasera. Al volver del bosque se aparece dentro, junto a
la trasera, y para ir al claro se sale por la de delante.
- Porqué: se entiende que la casa está en medio (D90), y al volver a por el farolillo no hay que dar un rodeo.
- Cambia la D89 y la D91, que saltaban del claro al bosque y del bosque al claro.
- Descartado: que del bosque se vuelva directamente al claro; ir al bosque rodeando la casa, que dejaría la llave sin uso.

**D114. La despensa no destella hasta que se ha visto lo oscuro.** Al pararse al final del camino, el personaje se acuerda de que tenía un farolillo
guardado en casa. Desde entonces la despensa destella, y al abrirla se encuentra.
- Porqué: lo pidió el usuario. Primero se tiene el problema y después se busca la solución.

**D115. En la 0.2.0 el farolillo se queda vacío y no deja pasar.** Al volver a lo oscuro con él, el susurro es otro, y da una pista.
- Porqué: encenderlo pide diseñar cuánto dura la luz, qué pasa si se apaga y qué hay al otro lado.
- Descartado, por ahora: encenderlo ya con resina; que salga el mismo susurro que sin él.

### Ir y volver

```mermaid
flowchart LR
    C[Claro] -- puerta de delante, con la llave --> I[Interior]
    I -- puerta de delante --> C
    I -- puerta trasera --> T[Tramo de goles]
    T -- con tres resinas --> I
    T <--> B[Camino del bosque]
    B -. ver lo oscuro enciende la despensa .-> I
```

### Cómo se construye

**D119. Lo que el personaje sabe va en `Memoria`, junto a la `Mochila`, y pasa con él de una zona a otra.** `Recuerdo` es el nodo que la une con las
escenas: en el bosque apunta que se ha visto lo oscuro, y en casa avisa de que ya se sabe, y con eso se enciende la despensa.
- Porqué: ver lo oscuro pasa en una zona y cambia otra, que puede estar sin cargar o guardada.
- Lo que se puede saber es una lista cerrada, `Memoria.Hecho`, para que no se pueda escribir mal en una escena.
- Descartado: un objeto invisible en la mochila, que habría que esconder del inventario.

**D120. `Cerradura` pasa a llamarse `Requisito`.** Mira si se lleva un objeto y avisa de sí o no, y sirve tanto para la puerta como para elegir el
susurro. Se pueden encadenar.

**D121. `Salida` dice en qué sitio de la zona se aparece.** Es el nombre de una de sus llegadas. El interior tiene dos, `LlegadaDelante` y `LlegadaDetras`.

**D122. En lo oscuro hay tres susurros, según lo que se lleve.**

| Qué se lleva | Susurro |
|---|---|
| Sin farolillo | «Necesito algo de luz para avanzar. En casa había un farolillo guardado.» |
| Farolillo, sin resina | «El farolillo está vacío. Necesito algo que arda.» |
| Farolillo y resina | «La resina ardería bien, pero no tengo con qué prenderla.» |

- Porqué: muchos llegarán ya con resina, y decirles que falta algo que arda parecería un fallo del juego. El tercero deja puesto el objetivo siguiente.
- El aviso de la versión lo pidió el usuario: así no se busca algo que todavía no está. Se quita cuando se pueda encender.

**D123. Lo que comparten todas las zonas está en `zona_jugable.tscn`**: personaje, cámara e interfaz. `exterior_de_noche.tscn` hereda de ella y añade el
cielo, la luna y el ambiente; el interior la usa tal cual, con la cámara más cerca.
- Porqué: dentro no hay cielo, ni luna, ni grillos, y lo demás no se repite. Amplía la D57.

**D124. La casa se ve abierta por delante y sin techo, como una casa de muñecas.** Las paredes de los lados bajan hacia la cámara para no tapar. Dentro
entra la luz de la luna y, por la puerta de delante, la del farol de fuera. La cocina está apagada.
- Mide 4,2 × 3,4 m, casi lo mismo que la casita por fuera, y la entrada está a la izquierda, como la puerta de la fachada. Lo pidió el usuario: si se
  mueve una, hay que mover la otra (`ENTRADA` en `casa.py` y `DX` en `casita.py`).
- La puerta del bosque se abre con Espacio, desde menos de 1 m: solo quien está delante. Con el metro y medio de lo demás, al ir a abrir la despensa se
  salía de casa. La despensa, por lo mismo, desde 1 m. Lo pidió el usuario.
- Al claro se sale andando por el hueco de delante, porque esa puerta no se ve.
- Cada mueble es una escena propia, en `escenas/interior/`, y se mueve en el editor.

**D126. Dentro todo es viejo y sin pintar: ladrillo visto, madera agrisada, hierro, barro y lienzo crudo.** El ladrillo es del tamaño del de la fachada, y
la luz es casi neutra.
- Porqué: lo pidió el usuario al verla. Tiene que parecer una casa vieja.
- La veta de cada tabla va a lo largo: `carpintero.py` separa la madera en tres piezas según su dirección, y cada una tiene su material.
- Descartado, tras probarlo: 6 × 4,4 m, que quedaba muy espaciosa; paredes de revoco, madera rojiza, despensa pintada y alfombra de colores, demasiado cálido.

```mermaid
classDiagram
    class Memoria {
        <<RefCounted>>
        +apuntar(hecho)
        +sabe(hecho) bool
    }
    class Recuerdo {
        <<Node>>
        +Hecho hecho
        +apuntar()
        recordado()
    }
    class Requisito {
        <<Node>>
        +Objeto objeto
        +comprobar()
        se_cumple()
        no_se_cumple()
    }
    Jugador *-- Mochila
    Jugador *-- Memoria
    Reparo --> Recuerdo : duda, en el bosque
    Reparo --> Requisito : duda
    Requisito --> Susurro : cuál sale
    Recuerdo --> Memoria
    Recuerdo --> Interactuable : recordado, enciende la despensa
```

### De lo oscuro al farolillo

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant R as Reparo, en el bosque
    participant M as Memoria
    participant E as Recuerdo, en casa
    participant D as Despensa
    participant J as Jugador
    P->>R: anda hacia lo oscuro
    R->>M: apuntar(LO_OSCURO)
    R->>P: susurro del farolillo guardado
    P->>E: vuelve a casa
    E->>M: sabe(LO_OSCURO)
    E->>D: encender()
    P->>D: Espacio
    D->>D: se apaga el destello y se abren las hojas
    D->>J: guardar(farolillo)
    J->>P: escena de hallazgo
```

### Lo que hizo falta al implementarlo

- Los modelos salen de `fuentes/interior/`, y el farolillo de mano, de `fuentes/farolillo/de_mano.py`. Su dibujo sale del mismo modelo, con
  `imagen.py` y `acabado.py`, a tinta como la llave (D11).
- `Interactuable` se puede apagar, para que el destello no tape el farolillo mientras se abre la despensa.
- Los pasos suenan a madera, con un `Terreno` dentro de la casa. Fuera se oye el viento, más flojo.

## Inventario

Intención: [0032](intenciones/0032-inventario.md). Estado: implementado para la versión 0.2.0. El susurro que lo enseña (D197), implementado y aprobado por el usuario.

Con la H se ve lo que se lleva encima.

### Decisiones

**D116. La H para el juego, oscurece un poco la pantalla y enseña lo que se lleva en cuadrados.** Solo se mira, y no hay límite de cosas.
- Porqué: lo pidió el usuario.
- Cambia la D13, que decía que lo que se lleva no se ve en pantalla.

**D117. Lo que se repite va en un solo cuadrado con su número**, como «×7» en la resina.
- Porqué: sin límite, la lista se llenaría de cuadrados iguales.
- Descartado: un cuadrado por gota.

**D118. Sale todo lo que se ha cogido, también la carta.**
- Porqué: sin excepciones no hace falta que cada objeto diga si se ve o no.
- Descartado: enseñar solo lo que sirve para algo.

**D125. Se cierra con H o con Escape**, y no se abre leyendo, dormido ni a medio cambiar de zona. Si no caben todos los cuadrados, la lista se desplaza
con la rueda. Sin nada encima se lee «No llevas nada.».
- El viento y los grillos siguen sonando con el juego parado.

**D197. La primera vez que se consigue algo, un susurro cuenta cómo mirarlo: «Pulsa [H] y tus bolsillos te dirán qué guardan.»** Intención:
[0042](intenciones/0042-susurro-del-inventario.md). Sale una sola vez, 1 s después de cerrar lo que se lee al coger la carta o la llave, lo que llegue
antes. La tecla es la que esté puesta (D169).
- Porqué: lo pidió el usuario. Nada decía que hubiera un inventario.
- Se va al abrir el inventario, o a los 12 s como los demás (D72). Si ya se había abierto antes de coger nada, no sale: contaría algo que ya se sabe.
- Descartado: «Pulsa [H] y verás lo que llevas encima.», más directa y con menos misterio.

**D198. Si lo primero es la carta, sale antes que el de correr** (D72), que espera a que este se vaya.
- Porqué: habla de lo que se acaba de coger. Si mientras tanto se echa a correr, el de correr ya no sale.

**D199. Es otro `Susurro` del claro, unido a `encontrado` del jugador, y `Inventario` avisa con `abierto`.**
- Porqué: `encontrado` ya avisa de cualquier cosa nueva, así que no hay que distinguir la carta de la llave.
- Solo está en el claro: sin la llave no se sale de él, así que lo primero siempre se consigue allí.

```mermaid
sequenceDiagram
    participant J as Jugador
    participant S as SusurroDelInventario
    participant I as Inventario
    J->>S: encontrado (carta o llave)
    Note over S: espera a que se acabe de leer, y 1 s más
    S->>S: sale, con la tecla que esté puesta
    alt abre el inventario
        I->>S: abierto
        S->>S: se va
    else pasan 12 s
        S->>S: se va solo
    end
```

### Clases

```mermaid
classDiagram
    class Mochila {
        <<RefCounted>>
        +guardar(objeto)
        +tiene(objeto) bool
        +objetos() Array~Objeto~
        +cuantos(objeto) int
    }
    class Inventario {
        <<Control>>
        +Jugador jugador
        +PackedScene casilla
        abierto()
    }
    class Casilla {
        <<Control>>
        +mostrar(objeto, cuantos)
    }
    Inventario --> Jugador : su mochila
    Inventario ..> Mochila : lee
    Inventario *-- Casilla : una por objeto distinto
    Jugador --> Susurro : encontrado
    Inventario --> Susurro : abierto
```

## Maldad oculta

Intención: [0035](intenciones/0035-maldad-oculta-y-finales.md). Estado: la cuenta y el gruñido, implementados para la versión 0.3.0 y aprobados por el
usuario.

El juego recuerda a cuántos castañitos se ha matado, sin decirlo. De eso depende la pelea con el castañito gigante (D139).

### Decisiones

**D128. Cada castañito muerto suma un punto de maldad.** Los parrys y esperar a que se estampen no suman, y siguen dando resina (D100).
- Porqué: lo pidió el usuario. Se puede conseguir todo sin matar a ninguno.
- El contador nunca se ve.

**D129. Hay tres caminos, y no matar da ventaja en la pelea.**

| Muertes | Camino | Pelea con el gigante |
|---|---|---|
| Ninguna | Pacífico | Más fácil que la normal. No se le mata |
| 1 o 2 | Neutro | La normal. No se le mata |
| 3 o más | Malvado | Enfadado: más difícil, y hay que matarlo |

- Porqué: el usuario quiere ayudar a los pacíficos. Quien no mata, o no quiere pelear o le cuesta, y no debe encontrarse un muro al final.
- El camino neutro perdona una muerte sin querer. Desde cuántas se es malvado va en datos, para ajustarlo al probar. Pacífico es siempre ninguna.
- Descartado: solo dos caminos, que no distinguen a quien no ha matado a ninguno; que el gigante se enfade con la primera muerte.

**D130. Con cada muerte se oye un gruñido lejano que sale de lo oscuro, cada vez más cerca.**
- Porqué: avisa de que matar tiene consecuencias y anuncia al gigante, sin explicar nada ni cambiar cómo pelean los castañitos.
- Descartado: castañitos que salen asustados y huyen, porque sin embestida no hay parry ni choque y costaría sacar resina sin matar; no dar pistas.

**D131. En la 0.3.0 entran la maldad, la pelea y encender el farolillo con el colmillo.** La línea del tiempo, los finales y lo que hay al otro lado de lo
oscuro quedan para más adelante.

### Cómo se construye

**D132. La cuenta la lleva `Maldad`, una regla aparte, junto a la `Mochila` y la `Memoria`.** Cuenta las muertes y dice en qué camino se está. Es del
personaje, y `Viaje` la pasa de una zona a otra.
- Porqué: la pelea tiene que acordarse de lo que se hizo antes, aunque se haya salido del bosque a por el farolillo.
- Descartado: meterla en `Memoria`, que guarda lo que se sabe o no se sabe, y esto es una cuenta con un límite.

**D133. La pelea pregunta el camino, nunca el número de muertes.** Lo hace `Combate`, una vez, al empezar (D147).
- Porqué: el límite está en un solo sitio, y cambiarlo no toca la pelea.

**D134. La guarida avisa de que su bicho ha muerto, y `Testigo` lo apunta y gruñe.** Es un nodo del bosque, colocado en lo oscuro y unido a las cuatro
guaridas con señales en la escena.
- Porqué: ni el castañito ni la guarida saben nada de la maldad, y otra zona puede tener bichos que no cuenten.

```mermaid
classDiagram
    class Maldad {
        <<RefCounted>>
        +sumar_muerte()
        +muertes() int
        +camino() Camino
    }
    class Camino {
        <<enumeration>>
        PACIFICO
        NEUTRO
        MALVADO
    }
    class AjustesMaldad {
        <<Resource>>
        desde cuántas muertes se es malvado
    }
    class Guarida {
        <<Node3D>>
        bicho_muerto()
    }
    class Testigo {
        <<AudioStreamPlayer3D>>
        +Jugador jugador
        +apuntar()
    }
    Jugador *-- Mochila
    Jugador *-- Memoria
    Jugador *-- Maldad
    Maldad --> AjustesMaldad
    Maldad --> Camino
    Guarida --> Testigo : bicho_muerto
    Testigo --> Maldad : sumar_muerte
    Combate --> Maldad : camino
```

### De una muerte a la pelea

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant B as Castañito
    participant G as Guarida
    participant T as Testigo
    participant M as Maldad
    participant X as Combate
    P->>B: castañazo final
    B->>G: muerto
    G->>T: bicho_muerto
    T->>M: sumar_muerte()
    T->>P: gruñido, más cerca cuantas más muertes
    Note over P,M: más tarde, al volver con el farolillo
    X->>M: camino()
    M-->>X: pacífico, neutro o malvado
```

### Por decidir

- Cómo se empieza de cero en la siguiente escena sin perder el total. Hoy solo hay una, así que basta con una cuenta.

### Lo que hizo falta al implementarlo

- **Son tres gruñidos, uno por distancia**, y no uno que se acerca: el lejano es flojo, apagado y con mucho eco, y el cercano, seco y ronco. A partir de la
  tercera muerte suena siempre el cercano. Salen de `fuentes/sonidos/grunido.py`.
- Gruñe 1,2 s después de la muerte, para que no lo tape el castañazo.

## El castañito gigante

Intención: [0033](intenciones/0033-castanito-gigante.md). Estado: la pelea, implementada para la versión 0.3.0 con dibujos y sonidos provisionales, y
probada por el usuario. El colmillo ya cae y se coge. Falta el aspecto definitivo.

Al volver al bosque con el farolillo, un castañito gigante cae del cielo. Se le gana pateando contra él las bellotas que hace caer, y de la pelea sale el
colmillo chasqueante, que prende la resina.

### Decisiones

**D135. Con el farolillo ya no hay castañitos en el bosque y, al ir a llegar al final, el gigante cae del cielo.** Cae al fondo, a 10 m de quien llega andando y a 6 m de
quien llega a la carrera.
- Porqué: lo pidió el usuario. El silencio avisa de que algo va a pasar.
- Descartado, tras probarlo: que cayera cuando ya se estaba llegando al final, porque caía casi encima.

**D136. Al caer tiembla todo, y un árbol viejo se desploma sobre el camino, a la espalda del personaje.** Mientras dura la pelea no se puede volver a casa.
Al acabar lo parte otro temblor: el salto con el que huye el gigante o la explosión que lo mata.
- Porqué: el tronco lo pidió el usuario. Así lo tira y lo rompe siempre lo mismo, los temblores, aunque el gigante huya hacia el otro lado.
- Por el fondo no hace falta tapar nada: sin luz no se atreve a seguir (D96).
- Descartado: que quede agrietado y lo rompa quien juega.

**D137. El gigante golpea el suelo y caen bellotas, que se patean contra él.** A los tres bellotazos, si quedan rondas, salta a otro sitio y empieza otra.
- Porqué: lo pidió el usuario. Usa la patada y la carrera que ya se conocen.

**D138. Solo le hacen daño los castañazos.** Una bellota pateada floja le rebota.
- Porqué: lo decidió el usuario. Es la misma regla que para rematar a un castañito (D40).
- Descartado: que valga cualquier patada; que los fuertes solo hagan falta en el camino malvado.

**D139. El camino (D129) cambia las rondas, el ritmo y las bellotas.** Números para empezar, que se afinan probando:

| | Pacífico | Neutro | Malvado |
|---|---|---|---|
| Rondas, de tres bellotazos | 1 | 2 | 3 |
| Golpea el suelo cada | 5 s | 4 s | 2,5 s |
| Bellotas por golpe | 5 | 4 | 3 |
| Embiste | No | No | Sí |
| Cómo acaba | Huye | Huye | Hay que matarlo |

- Porqué: la ayuda a los pacíficos se tiene que notar, tanto en lo que dura como en lo que aprieta.
- El 2026-12-24 el usuario pidió quitar tres bellotazos a cada pelea, una ronda: eran 2, 3 y 4. En el pacífico ya no salta a otro sitio.
- Descartado: cambiar solo el ritmo o solo las rondas.

**D140. Tira de culo a quien esté pegado a él cuando golpea el suelo, y también la bellota que cae encima.** Una sombra avisa de dónde va a caer cada una.
Enfadado, además embiste entre golpe y golpe, con el aviso de la maraca (D65), y vuelve de un salto a uno de sus sitios.
- Porqué: es lo mismo que hacen los castañitos (D43), y todo avisa antes. Lo que cuesta cada caída está en la D155.
- Descartado: que no embista nunca; que embista en los tres caminos. Tras probarlo, que se quedara donde acaba la embestida: contra un rincón tiraba al
  personaje una y otra vez.

**D141. Con cada bellotazo suelta una gota de resina**, en los tres caminos.
- Porqué: quien llegue sin resina no se queda atascado.
- Descartado: que vuelvan los castañitos solo para sacarla; que el gigante no aparezca hasta llevarla.

**D142. Si no se ha sido malo, no muere.** Con el último bellotazo se le rompe el colmillo, que se queda en el suelo, y huye de un salto a lo oscuro.

**D143. Si se ha sido malo, hay que matarlo con una bomba.** Tras la última ronda se queda panza arriba y no se puede mover. Entonces, en vez de una bellota,
cae una bomba. No hace nada hasta que se patea contra él; si se falla, cae otra. Al explotar, el gigante se deshace en hojas y queda el colmillo.
- Porqué: la bomba es idea del usuario, y hace gracia. Como no explota sola, matarlo es algo que se hace a propósito.
- Nadie explica de dónde ha salido.
- Descartado: rematarlo de un castañazo; que muera con la última bellota; una bomba con la mecha encendida; que le caiga encima sola.

**D144. Si huye, los castañitos vuelven a salir de sus guaridas. Si se le ha matado, el bosque se queda vacío y en silencio.**
- Porqué: es una consecuencia que se nota sin explicarla.
- Descartado: que vuelvan siempre; que no vuelvan nunca.

**D155. Contra un jefe se puede perder.** A las cinco caídas en el camino neutro, o a las tres en el malvado, el personaje se desmaya. La pantalla se funde a
negro, despierta un poco antes del claro y la pelea empieza de nuevo. En el pacífico no se pierde nunca.
- Porqué: lo pidió el usuario tras probarlo. Que lo tiraran no costaba nada. Fuera de los jefes sigue sin poderse perder.
- Si otra cosa lo tira cuando ya está en el suelo, no cuenta otra vez.
- Descartado: que el gigante recupere vidas; que se pierda en todo el juego.

**D156. Cada embestida que acierta le quita al personaje tres gotas de resina**, que caen a su alrededor y se pueden volver a coger.
- Porqué: lo pidió el usuario. Solo pasa en el camino malvado, el único en el que embiste.
- `Mochila` se acuerda de lo que se ha llevado alguna vez. Así, quedarse a cero no hace que la escena de hallazgo salga otra vez.

**D157. Al tirar al personaje, el gigante se ríe un momento, y sus vidas se ven arriba, como castañas agrupadas por rondas.** Mientras se ríe no ataca, y se
le puede dar.
- Porqué: lo pidió el usuario. Se entiende que la caída ha costado algo, y cuánto falta para ganar.
- Las caídas que le quedan al personaje se ven abajo (D222).
- Descartado, tras verlo: bellotas. El usuario las quería castañas, como el nombre del bicho.

**D158. En la última ronda se le ponen los ojos rojos**, en los caminos neutro y malvado. Cambian con un destello durante el salto.
- Porqué: lo pidió el usuario. Se nota que se acaba la pelea y que está más furioso.

**D159. En la última ronda, con los ojos rojos, va un 50 % más rápido**, en los caminos neutro y malvado: ataca más seguido, avisa menos rato, y salta y
se gira más deprisa. El malvado también embiste más deprisa.
- Porqué: lo pidió el usuario, primero para el malvado y luego también para el neutro. Los ojos rojos (D158) avisan del cambio.
- La risa y lo que tardan en caer las bellotas y las bombas no cambian. Panza arriba tampoco va deprisa.
- Es un número de `AjustesGigante`, así que otro camino podría tenerlo.

**D219. La explosión y los saltos con los ojos rojos retumban.** Suenan más rato, con una cola que se va alejando, y la pantalla tiembla mientras tanto: 2,4 s la
explosión y 0,9 s cada despegue y cada caída. El resto de golpes sigue siendo seco.
- Porqué: lo pidió el usuario. Así se nota que está enfadado, y la bomba cierra la pelea a lo grande.
- Un golpe más flojo no corta un temblor que aún se nota.
- La duración del temblor está en `AjustesGigante`. Los sonidos salen de `fuentes/sonidos/estruendo.py`.

**D160. Al gigante le salen dos colmillos de elefante, además del cuerno.** Son una pieza aparte, `escenas/colmillo.tscn`, enganchada dos veces al hueso de la
cabeza.
- Porqué: lo pidió el usuario. Así se distingue del castañito normal, que no cambia, y la misma pieza puede servir para el colmillo que suelta.
- Descartado: otro modelo entero del castañito, que habría que mantener igual que el primero.

**D161. Al ganar, se le rompe uno de los dos colmillos, que salta al suelo hacia el personaje y se coge con Espacio.** Huye con el otro.
- Porqué: lo pidió el usuario. Es el mismo del modelo, a su mismo tamaño, roto por la base; así se ve de dónde sale.
- Cae siempre dentro del claro. Al cogerlo sale la escena de hallazgo, con su imagen a tinta (D11): «Has encontrado un colmillo chasqueante. Al rozarlo, saltan chispas.»

### Cómo va la pelea

```mermaid
stateDiagram-v2
    [*] --> Cayendo : se llega al final con el farolillo
    Cayendo --> Golpeando : tiembla y cae el tronco
    Golpeando --> Golpeando : bellotazo, suelta resina
    Golpeando --> Embistiendo : solo enfadado
    Embistiendo --> Saltando : choca o frena
    Golpeando --> Riendo : tira al personaje
    Embistiendo --> Riendo : tira al personaje
    Riendo --> Golpeando : si golpeaba
    Riendo --> Saltando : si embestía
    Golpeando --> Saltando : tercer bellotazo
    Saltando --> Golpeando : cae en otro sitio
    Golpeando --> Huyendo : último bellotazo, pacífico o neutro
    Golpeando --> PanzaArriba : último bellotazo, malvado
    PanzaArriba --> PanzaArriba : cae una bomba
    PanzaArriba --> Muerto : bombazo
    Huyendo --> [*] : colmillo, se rompe el tronco
    Muerto --> [*] : colmillo, se rompe el tronco
```

### Cómo se construye

**D220. Si se le ha matado, los castañitos que quedaban se van volando a lo oscuro.** Al apagarse la explosión hay un silencio, crujen los matorrales de alrededor
del claro, y de ahí salen siete, uno detrás de otro. Cruzan el claro a poca altura y desaparecen en el fondo.
- Porqué: lo pidió el usuario, para que se vea que no van a volver. Hasta ahora el bosque se quedaba vacío (D144) sin que nada lo contara.
- El último se para en el aire, se gira hacia el personaje, le suelta una pedorreta, con sus gotitas, y se va. Lo pidió el usuario.
- Es una cinemática: desde la explosión no se puede mover al personaje, que se gira hacia lo oscuro. La cámara se acerca al claro, luego al último, y al
  acabar vuelve a su sitio y devuelve el control. En total, unos 18 s. Lo pidió el usuario tras probarlo.
- Descartado, tras probarlo: poder seguir andando, con la cámara de siempre. Descartado: que pase también cuando el gigante huye, porque entonces vuelven a sus guaridas.

**D221. Los que se van no son `Bicho`, sino `Volador`**, con el mismo modelo, una animación más, `volar`, y unas alas finas. `Desbandada` decide de qué
matorrales salen y cuándo. `Combate` solo avisa con `matado`.
- Porqué: solo saben irse. No tienen instinto, zona, golpes ni choques.
- La cámara gana `ver_desde(sitio, segundos)` y `volver(segundos)`. Los sitios son dos marcadores de la escena, así que el encuadre no depende de dónde esté el
  personaje.
- Las alas se baten en su shader. Su forma sale de `fuentes/escarabajo/alas.py`, y los sonidos, de `fuentes/sonidos/desbandada.py` y
  `fuentes/sonidos/pedorreta.py`.

**D222. Las caídas que le quedan al personaje se ven abajo, como hojas de otoño**: cinco en el camino neutro y tres en el malvado. En el pacífico, donde no se
pierde (D155), no hay ninguna. La que se pierde da un salto y se queda apagada.
- Porqué: lo pidió el usuario. Al principio no se enseñaban.
- La hoja es de arce, como la de la llave, con el centro dorado y las puntas tostadas.
- La hoja y la castaña del gigante salen de un modelo 3D con el acabado a tinta de la llave (D11), `fuentes/vidas/`. La línea es mucho más gorda, porque se
  ven muy pequeños. Antes la castaña era un dibujo plano hecho por código.
- Van un poco por encima de los susurros, para que no se pisen.
- Descartado, tras verlo: un corazón torcido, y la hoja con ese corazón dentro.

**D223. Las dos filas son la misma clase, `FilaDeVidas`**, en dos escenas. Solo cambian la imagen y el sitio.
- Porqué: hacen lo mismo. La cuenta sigue en `Furia`, y a las filas les llega por las señales de `Combate`.

**D145. `Combate` lleva el principio y el final, y no sabe pelear.** Es un nodo del bosque. Al llegar con el farolillo apaga las guaridas, pregunta el
camino, saca al gigante con los ajustes que tocan y tira el tronco. Cuando acaba, rompe el tronco y, si el gigante ha huido, enciende las guaridas.
- Porqué: lo que cambia en el bosque está en un sitio, y el gigante se puede probar suelto.

**D146. La regla va aparte, en `Furia`**, como `Instinto` con el castañito. Sabe en qué estado está, cuántos bellotazos y rondas lleva y cuándo acaba, sin
saber de nodos, física ni animaciones. `Gigante` le cuenta lo que pasa y hace lo que toque.

**D147. Hay un `AjustesGigante` por camino.** Son tres archivos con los números de la D139, si embiste y si hay que matarlo.
- Porqué: el camino se mira una sola vez, al empezar. Ni `Gigante` ni `Furia` saben que existe la maldad.
- Descartado: preguntar si se ha sido malvado en cada parte de la pelea.

**D148. La bellota y la bomba son dos escenas de la misma clase, `Proyectil`.** Avisa con una sombra, cae, tira a quien pille debajo y se puede patear, con un
`Golpeable` como el de la pelota. Solo cambia el dibujo y si explota al dar.
- Descartado: una clase para cada una.

**D149. El gigante no es un `Bicho`.** No pasea, no tiene zona ni guarida, y funciona por rondas.
- Descartado: ampliar `Bicho` e `Instinto`, que se llenarían de casos que solo valen para uno de los dos.

```mermaid
classDiagram
    class Combate {
        <<Node3D>>
        +Jugador jugador
        ajustes de cada camino
        empezado()
        acabado()
        perdido()
        matado()
        temblado(fuerza, segundos)
        vidas_cambiadas(quedan, total, por_ronda)
        vidas_del_personaje_cambiadas(quedan, total)
    }
    class FilaDeVidas {
        <<Control>>
        +Texture2D imagen
        +poner(quedan, total, por_ronda)
        +esconder()
    }
    class Gigante {
        <<CharacterBody3D>>
        +AjustesGigante ajustes
        +caer_en(sitio)
        +recibir(proyectil)
        temblor(fuerza, segundos)
        huido()
        muerto()
    }
    class Furia {
        <<RefCounted>>
        +estado() Estado
        +avanzar(delta)
        +recibir_bellotazo()
        +recibir_bombazo()
        +tirar_al_personaje() bool
        +vidas() int
        +vidas_del_personaje() int
        cambiado(estado)
        vence()
    }
    class AjustesGigante {
        <<Resource>>
        rondas y bellotazos por ronda
        cada cuánto golpea
        bellotas por golpe
        si embiste y cuánta resina quita
        si hay que matarlo
        caídas que aguanta el personaje
    }
    class Proyectil {
        <<RigidBody3D>>
        +bool explota
        +caer_en(sitio)
    }
    class Guarida {
        <<Node3D>>
        +apagar()
        +encender()
    }
    class Desbandada {
        <<Node3D>>
        +empezar()
    }
    class Volador {
        <<Node3D>>
        +irse(camino, parada, mira_a)
    }
    Combate --> Maldad : camino
    Combate --> AjustesGigante : elige uno
    Combate --> Gigante : lo saca
    Combate --> Guarida : apagar, encender
    Combate --> Tronco : empezado, acabado, perdido
    Combate --> FilaDeVidas : las del gigante y las del personaje
    Combate --> Desbandada : matado
    Desbandada --> Volador : saca uno por matorral
    Desbandada --> CamaraSeguimiento : ver_desde, volver
    Desbandada --> Jugador : ocupar, liberar
    Jugador --> Furia : derribado
    Gigante *-- Furia
    Gigante --> AjustesGigante
    Furia --> AjustesGigante
    Gigante --> Proyectil : hace caer
    Proyectil *-- Golpeable : hijo
    Proyectil --> Gigante : recibir, si iba con un castañazo
    Proyectil --> Jugador : derribar, al caerle encima
    Gigante --> Jugador : derribar
```

### Una ronda

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant C as Combate
    participant G as Gigante
    participant F as Furia
    participant B as Proyectil
    P->>C: llega al final con el farolillo
    C->>C: apaga las guaridas y pregunta el camino
    C->>G: lo saca con sus ajustes
    G->>C: temblor, cae el tronco
    loop hasta tres bellotazos
        F->>G: toca golpear el suelo
        G->>B: caen bellotas, con su sombra
        P->>B: castañazo
        B->>G: recibir(bellota)
        G->>F: recibir_bellotazo()
        G->>P: suelta una gota de resina
    end
    alt quedan rondas
        F->>G: salta a otro sitio
    else última, y no hay que matarlo
        F->>G: se le rompe el colmillo y huye
        G->>C: huido, se rompe el tronco y vuelven los castañitos
    else última, y hay que matarlo
        F->>G: se queda panza arriba
        G->>B: cae la bomba
        P->>B: castañazo
        B->>G: recibir(bomba)
        G->>C: muerto, se rompe el tronco
    end
```

### Por decidir

- Si estamparse al embestir debe costarle algo. Ahora solo tiembla el suelo y vuelve de un salto.
- De dónde sacará más resina quien lo haya matado, si la luz se gasta (D102) y ya no hay castañitos.

### Lo que hizo falta al implementarlo

- **`Combate` pasa el camino a ajustes y avisa con señales** (`empezado`, `acabado` y `temblado`), unidas en la escena al `Tronco` y a la cámara. No lleva
  `empezar()`: mira él mismo si se lleva el farolillo y si se ha pasado de su sitio, porque la mochila llega después que la zona.
- **`Tronco`** es un nodo aparte, que cae, corta el paso y se rompe.
- **Las caídas las cuenta `Furia`**, avisada por `derribado`, de `Jugador`. `Combate` hace el desmayo con `Viaje.a_oscuras`, el mismo fundido que entre zonas, y
  borra lo que quede de la pelea menos la resina del suelo.
- **Las filas de vidas** son `VidasDelGigante`, arriba, y `VidasDelPersonaje`, abajo. Solo escuchan a `Combate`.
- **La sombra lleva un aro ámbar.** De noche, una sombra sola casi no se veía. La mancha de dentro crece según se acerca la bellota.
- **Los tres sitios a los que salta están al fondo del claro.** La cámara apenas enseña lo que hay detrás del personaje, y en uno más cercano el gigante no
  se veía. Para hacerle hueco se han apartado dos árboles, `Abeto3` y `Alto5`.
- **La primera bellota de cada golpe cae donde está el personaje**, y las demás, hacia su lado del
  gigante. Así siempre hay que moverse y siempre hay una a mano.
- Una bellota aguanta 11 s en el suelo, y la bomba, hasta que se patea. Cada patada les deja 4 s.
- **El colmillo caído** es `escenas/colmillo_caido.tscn`, hecho como la gota: un `Recogible` con un `Escondido`. Qué suelta el gigante es un dato suyo, `trofeo`.
- **Con la pelea perdida ya no se le puede hacer daño.** Lo dice `Furia`. Si no, una bellota durante el desmayo haría salir el colmillo y la pelea empezaría otra vez.
- Soltar una gota se ha pasado de `Bicho` a `Escondido.soltar`, porque ahora también lo hace el gigante.
- Es provisional: el gigante es el castañito a cinco veces su tamaño; la bellota y la bomba, formas sencillas; el tronco, el roble viejo tumbado; y los
  sonidos, otros del juego más graves.

## Música de la pelea

Intención: [0045](intenciones/0045-musica-en-la-pelea-del-gigante.md). Estado: hecha.

La pelea con el gigante lleva música, sobre todo percusión, y se acelera con cada ronda. Cada camino tiene la suya.

### Decisiones

**D212. Toda la música lleva el mismo ritmo: negra, dos corcheas y blanca.** Llena un compás de cuatro.
- Porqué: lo pidió el usuario. Es lo que tienen en común las tres peleas.

**D213. La pacífica y la neutra llevan la música del bosque, y la malvada, la ritual.** Las eligió el usuario oyendo dos maquetas.

| Camino | Ronda 1 | Ronda 2 | Ronda 3 |
|---|---|---|---|
| Pacífico | Bosque, 116 pulsos por minuto | | |
| Neutro | Bosque, 116 | Bosque, 144, con los ojos rojos (D158) | |
| Malvado | Ritual, 96 | Ritual, 116, con más instrumentos | Ritual, 144, con otra melodía |

- La del bosque lleva desde el principio todos los instrumentos: tambores, palos, marimba y la maraca de los castañitos (D218). Entre rondas solo cambia la velocidad.
- La ritual empieza solo con timbales y la maraca de los castañitos (D218). En la segunda ronda entran las cuerdas graves, el redoble y los
  platillos. En la tercera las cuerdas cambian un poco de melodía: se mueven más y se les suma una voz más aguda.
- Porqué: la malvada suena distinta desde el primer golpe, y la ayuda a los pacíficos (D139) también se nota en el tono.
- Descartado: la misma música en los tres caminos; que la del bosque empiece solo con tambor y palos. Tras probarlo, que los demás instrumentos de la
  ritual no entraran hasta la última ronda.

**D214. Se acelera cuando el gigante salta a otro sitio, y siempre al acabar un compás.**
- Porqué: el ritmo no se corta. A 96 pulsos, lo más que se espera son dos segundos y medio, y el salto dura algo más de uno.

**D215. Empieza cuando el gigante cae al suelo y se apaga al ganar o al desmayarse.** Con el juego parado, también se para.
- Porqué: antes de que caiga, el silencio avisa de que algo va a pasar (D135).

**D216. Hay un volumen más en el menú, «Música».** Cambia la D171, en la que se descartó porque solo había una melodía.
- Al moverlo suena un compás de la del bosque, como ejemplo (D172).

**D218. En toda la música suena la maraca de los castañitos (D65), tal cual, sin cambiarle el tono ni la velocidad.** Se sacude en el cuarto pulso de cada compás,
cada vez más fuerte, y entonces cae el golpe del siguiente.
- Porqué: lo pidió el usuario, para que la música tenga algo de ellos. Es lo mismo que hacen al embestir: se sacuden, y llega el golpe.
- La que avisa de la embestida del gigante es más grave y no va con el ritmo, para que se distingan.
- Descartado, tras probarlo: que en la del bosque sonara también en cada corchea. Era demasiado.

### Clases

**D217. Cada camino dice su música en su `AjustesGigante`, y es un `AudioStreamInteractive` de Godot con un trozo por ronda.**
- Porqué: Godot ya sabe repetir un trozo y cambiar a otro al acabar el compás. Otra música, u otra ronda, es cambiar un archivo.
- Descartado: lanzar cada golpe desde el código, porque con un tirón se notaría el ritmo irregular; acelerar una sola grabación, que también la haría más aguda.

```mermaid
classDiagram
    class Combate {
        <<Node3D>>
        +ajustes() AjustesGigante
        empezado()
        acabado()
        perdido()
        vidas_cambiadas(quedan, total, por_ronda)
    }
    class AjustesGigante {
        <<Resource>>
        +AudioStreamInteractive musica
    }
    class MusicaDePelea {
        <<AudioStreamPlayer>>
        +Combate combate
        +empezar()
        +seguir(quedan, total, por_ronda)
        +apagar()
    }
    MusicaDePelea --> Combate : empezado, vidas_cambiadas, acabado, perdido
    Combate --> AjustesGigante : el del camino
    MusicaDePelea --> AjustesGigante : musica
```

- `MusicaDePelea` es un nodo del bosque que solo escucha a `Combate`, como `VidasDelGigante`. La ronda sale de las vidas que quedan.
- `Combate` y `Gigante` no saben que hay música.
- Son cinco grabaciones de cuatro compases, en `assets/musica`: dos del bosque, que comparten la pacífica y la neutra, y tres de la ritual.
- Van en MP3, que en Godot también guarda los pulsos y los compases, en su importación. Lo eligió el usuario: para el OGG había que instalar un programa.

### Una pelea neutra

```mermaid
sequenceDiagram
    participant G as Gigante
    participant C as Combate
    participant M as MusicaDePelea
    G->>C: cae al suelo
    C->>M: empezado
    M->>M: bosque, a 116
    G->>C: tercer bellotazo
    C->>M: vidas_cambiadas(3, 6, 3)
    Note over G: salta, con los ojos rojos
    M->>M: acaba el compás y pasa a 144
    G->>C: último bellotazo, huye
    C->>M: acabado
    M->>M: se apaga poco a poco
```

### Lo que hizo falta al implementarlo

- **En la web este sonido va por flujo** (`playback_type`), porque por el camino de serie Godot no puede cambiar de trozo.
- **La música va 8 dB por debajo de como se grabó.** Si no, tapaba la maraca que avisa de la embestida, y con los golpes saturaba.
- **Lo que resuena al acabar cada grabación está mezclado con su principio**, para que al repetirse no se corte.
- `Volumenes` se salta los volúmenes que no están en el archivo guardado, como el de la música para quien ya jugaba.
- La música sale de `fuentes/sonidos/musica_de_pelea.py`.

## Encender el farolillo y el final de la 0.3.0

Intenciones: [0018](intenciones/0018-recolectar-y-fabricar.md) y [0033](intenciones/0033-castanito-gigante.md). Estado: implementado para la versión 0.3.0,
y aprobado por el usuario el 2026-12-24.

Con el farolillo, la resina y el colmillo ya se puede entrar en lo oscuro. La versión acaba unos pasos más adentro.

### Decisiones

**D150. El personaje enciende el farolillo él solo al pararse en lo oscuro**, si lleva las tres cosas. Suena el chasquido del colmillo, la luz se abre
alrededor y ya se atreve a seguir.
- Porqué: es donde siempre se paraba (D96), así que se entiende qué ha cambiado, y no hay ninguna tecla que aprender.

**D151. En la 0.3.0 la luz no gasta resina.** Se enciende al entrar en lo oscuro y se guarda al salir.
- Porqué: solo se anda un tramo corto. Lo de gastarla (D102) se diseñará cuando haya algo al otro lado.

**D152. Sustituida por la D344: con la luz ya se llega a la ruta 2.** Decía: con la luz avanza un poco más, hasta que vuelve a frenarse como antes, y sale otro susurro: «El camino sigue, pero eso será otra noche.» Debajo, más
pequeño: «La historia continúa en la versión 1.0.0.»
- Porqué: lo pidió el usuario, y que diga la versión en la que continúa, también. Así se sabe que no falta nada por encontrar.
- Se puede volver atrás andando, y pasa lo mismo cada vez que se entra. Decía la 0.4.0 y luego la 0.5.0, que han salido con otras cosas. Al hacer la versión en la que siga la historia hay que quitarlo.
- Descartado, tras probarlo: que la pantalla se fundiera a negro y se apareciera otra vez al borde de lo oscuro.

**D153. Los susurros de la D122 siguen, con un `Requisito` más en la cadena, el del colmillo.** Quien no lo haya cogido ve el tercero, ya sin el aviso de la
versión 0.3.0.

**D154. Se hace con las piezas que ya hay.** `Reparo` gana `atreverse()`, que deja pasar hasta que el personaje se eche atrás. Lo único nuevo es `Farolillo`, que lo pone en la mano, lo enciende y lo guarda.

### Entrar en lo oscuro

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant R as Reparo
    participant Q as Requisitos
    participant F as Farolillo
    participant S as PasoALaRuta2
    P->>R: anda hacia lo oscuro
    R->>Q: duda
    alt falta algo
        Q->>P: el susurro de lo que falta
    else farolillo, resina y colmillo
        Q->>F: encender(), chasquido
        F->>R: encendido, atreverse()
        alt sigue con la luz
            P->>S: entra en la ruta 2
        else se da la vuelta
            P->>R: sale de lo oscuro
            R->>F: desiste, guardar()
        end
    end
```

### Lo que hizo falta al implementarlo

- **`Farolillo` va en el esqueleto del personaje**, como `Cabizbajo`: levanta el brazo por encima de la animación que haya, y el farolillo cuelga derecho de la
  mano. Mientras lo enciende, el personaje se queda quieto un segundo y medio.
- **Se guarda con `desiste`**, el mismo aviso con el que se quitan los susurros.
- **La luz es casi blanca, y no naranja como la de los demás farolillos.** Las luces que oscurecen el fondo restan azul, y con una naranja se veía todo rojo.
- **El manto se abre antes de que suba el brazo**, por encima del hombro, y se cierra después de bajarlo. Es una forma del modelo, `manto_abierto`, que añade
  `fuentes/encapuchado/manto.py` y que hay que repetir si se regenera el personaje. Descartado, tras probarlo: girar entero el hueso de ese lado, porque el
  borde de la tela quedaba por delante del brazo y la manga la atravesaba.
- **Detrás del último freno el camino sigue.** `Seto` tiene ahora `despejado`, donde no planta nada, y seis árboles del fondo están 8 m más atrás. Antes la luz
  enseñaba un seto que lo cerraba. El muro invisible no se ha movido.
- El sonido sale de `fuentes/sonidos/chasquido.py`: dos chasquidos y la llama.

## El pueblo

Intención: [0065](intenciones/0065-el-pueblo-y-un-principio-con-mas-intriga.md). Estado: en curso. La ruta 2 y el pueblo se pueden recorrer, hechos con bloques, y con los cinco
vecinos se habla. Se juntan las tres pistas y se abre el camino hacia el bosque oscuro.

Al otro lado de lo oscuro hay un pueblo en plena noche de mercado. Se pregunta por Norma y se juntan pistas.

### Decisiones

**D325. Es noche de mercado: hay luces, música y gente, y nadie está asustado.** Nadie sabe que ha pasado algo; quien juega es el primero que pregunta.
- Porqué: lo aprobó el usuario. Explica que todos estén despiertos y contrasta con lo oscuro, de donde se viene.
- Descartado: un pueblo asustado y a oscuras.

**D326. Es una sola plaza, con puestos, una fuente y cuatro o cinco casas que se ven por fuera.** Sustituida por la D341: ahora es más grande y tiene forma de cruz.

**D327. Norma fue a comprar huevos.**
- Porqué: lo decidió el usuario.
- Descartado: un regalo para el protagonista.

**D328. A Norma se la llevaron dos tipos.** En el pueblo se descubre que se la han llevado y hacia dónde.
- Porqué: lo decidió el usuario.

**D329. Los vecinos son personas normales con caras variopintas, como en los juegos del profesor Layton.** Cada uno, con una forma de cabeza, una nariz y una silueta muy suyas.
- Porqué: lo decidió el usuario. Se toma la idea de la caricatura; los personajes son propios.
- Descartado: animales y bichos con ropa; encapuchados como el protagonista.

**D330. Hay cinco vecinos y tres pistas.** Unos hablan sin más, y dos piden antes un favor que se resuelve a patadas. Con las tres pistas se abre el camino por el que seguir.
- Porqué: lo aprobó el usuario.

**D331. Los cinco vecinos son Clotilde, Fermín, Bruno, Tita y Eliseo.** A cada uno se le reconoce por la forma de la cabeza.
- Porqué: los aprobó el usuario el 2026-12-30, con un boceto.

| Vecino | Cómo es | Qué sabe | Qué pide |
|---|---|---|---|
| Clotilde, la huevera | Cabeza de huevo y moño | Pista 1: Norma le compró una docena, y dos tipos no le quitaban ojo | Nada |
| Tita, una niña | Cara redonda, coletas y gafas enormes | Pista 2: vio a dos tipos cargar un saco que pataleaba | Que le bajen la cometa del tejado de un castañazo |
| Bruno, el farolero | Mandíbula enorme, bigotón y gorra | Pista 3: alguien rompió el farol del cruce, y las cáscaras suben hacia el bosque oscuro (D338) | Que le arreglen el farol, atascado, de una patada |
| Fermín, el relojero | Cara larguísima, monóculo y sombrero | A qué hora pasó todo, al segundo | Nada |
| Eliseo, un anciano | Casi todo barba y cejas | Lo cuenta todo mal, porque estaba dormido | Nada |

**D332. Los huevos que compró Norma se van rompiendo mientras se la llevan, y el rastro de cáscaras dice por dónde seguir.**
- Porqué: lo aprobó el usuario. La compra (D327) pasa a ser la pista que lleva fuera del pueblo.

**D333. Tras el camino del bosque viene la ruta 2, que sube hasta el bosque oscuro, y el pueblo queda en un desvío a la derecha.** Se entra y se sale por el mismo sitio.
- Porqué: lo decidió el usuario el 2026-12-30, con un mapa dibujado por él.
- Descartado: un pueblo de paso, con la entrada abajo y la salida a la derecha.

```mermaid
flowchart BT
    C[Casa] --> R1[Ruta 1: tramo de goles, en L]
    R1 --> K[Ruta 1, combate: camino del bosque y gigante]
    K --> R2[Ruta 2]
    R2 <--> P[Pueblo, a la derecha]
    R2 --> B[Bosque oscuro]
```

**D334. A Norma se la llevaron al bosque oscuro.**
- Porqué: lo decidió el usuario, en el mismo mapa. Es también adonde huye el gigante si no se le mata.

**D335. La ruta 2 empieza a oscuras, y hace falta el farolillo para seguir.** Lo oscuro que cierra el camino del bosque (D95) se queda como está, y detrás ya se
puede continuar.
- Porqué: lo aprobó el usuario. El colmillo del gigante sirve en cuanto se consigue.

**D336. A medio camino se ven las luces del pueblo y se oye la música, a la derecha.** Ahí está el desvío.
- Porqué: lo aprobó el usuario. Llama sin que nadie lo explique.

**D337. Hacia el bosque oscuro no se atreve hasta tener las tres pistas.** Se frena él solo, como en lo oscuro (D96), y un susurro dice algo como «Norma iba al pueblo. Miraré allí primero.»
- Porqué: lo aprobó el usuario. `Reparo` y `Susurro` ya lo hacen.

**D338. El farol roto de Bruno está en el cruce, y las cáscaras suben desde allí hacia el bosque oscuro.** Ya se ven un poco antes de encenderlo; encendido, se ve
que siguen.
- Porqué: lo aprobó el usuario, y lo de que se vean ya antes lo pidió él. Quien se fije las descubre por su cuenta.

**D339. Hasta el cruce, la ruta 2 es tranquila, sin peleas.** Entre el cruce y el bosque oscuro habrá algo nuevo, por decidir.
- Porqué: lo aprobó el usuario. Se viene de luchar contra el gigante.

**D341. El pueblo tiene forma de cruz: la plaza de la fuente en el centro, y un camino hacia la izquierda, otro hacia arriba y otro hacia la derecha.** Los puestos
del mercado bordean los caminos. Mide unos 40 por 30 m.
- Porqué: lo pidió el usuario, y aprobó el dibujo.
- Cada camino lleva a un sitio: a la izquierda, la entrada, con Bruno; arriba, la torre del reloj, con Fermín; y a la derecha, el gallinero, con el puesto de Clotilde al lado.
- No hay camino hacia abajo, que es desde donde mira la cámara. Los edificios de ese lado son bajos y están separados del camino, para no tapar.
- Descartado: una plaza ancha con los puestos en medio y las casas en fila arriba.

**D342. En los huecos que dejan los caminos hay casas y edificios de trabajo sueltos:** panadería, posada, carpintería, herrería y un huerto. Se pasea entre ellos, y no se
entra en ninguno de momento.
- Porqué: lo pidió el usuario.
- Salen de tres o cuatro modelos, cambiando colores, tejado y cartel.

**D343. El callejón está entre la panadería y la posada, a oscuras y con un par de huevos rotos en el suelo.** Allí se llevaron a Norma. Nadie los señala.
- Porqué: el usuario quiso el callejón, y entre dos edificios. Quien los vea entenderá las cáscaras del cruce (D338) antes que nadie.
- Tita está justo delante, y por eso vio el saco. Su cometa está en el tejado de la posada. Se llega por el hueco que deja un puesto que falta.

**D344. Al salir de lo oscuro se está en la ruta 2 con el farolillo ya encendido en la mano, y en el pueblo se guarda.** Se quita el susurro que decía que la historia
continuaba en otra versión (D152), que ahora está al final de la ruta 2 (D354).
- Porqué: el usuario pidió conectarlo todo para poder avanzar. La ruta está más oscura que las demás zonas, y el pueblo tiene luz de sobra.
- Por ahora sigue sin gastar resina (D151).

**D345. Primero, el pueblo con bloques sencillos, para probar el tamaño y los caminos antes de modelar nada.** Los vecinos son figuras con su nombre encima.
- Porqué: lo aprobó el usuario el 2026-12-30. Ese día lo recorrió y le gustó la disposición.

**D352. Los favores se pueden hacer antes de que los pidan.** Quien baje la cometa o encienda el farol por su cuenta no tiene que repetirlo, y el vecino contesta como corresponde.
- Porqué: en un juego de dar patadas a todo, alguien lo hará antes de hablar. Obligar a pedirlo primero dejaría un farol que no responde sin explicar por qué.
- Propuesto por Claude al implementarlo.

**D353. La cometa solo baja con un castañazo, y el farol, con cualquier patada.** Con una floja, la cometa tiembla, para que se vea que es ahí.
- Porqué: sigue lo acordado en la D331. Al encender el farol, un susurro dice que las cáscaras suben hacia el bosque oscuro.

**D354. Con las tres pistas ya se atreve a subir, y un poco más arriba un susurro dice que la historia continuará.** Es el mismo de antes (D152).
- Porqué: todavía no hay nada más allá, y sin decirlo parecería un fallo. Propuesto por Claude.

### Plano

```text
                      [ Reloj ]
   [Casa] [Carpint.]  p  2   p    [Casa]
                      p  :   p  [Panadería]#[Posada]     #  callejón, a oscuras
   [Casa]             p  :   p             4
        p    p           :          p            p
  5 : : : : : : : : : ( fuente ) : : : : : : : : : [Gallinero]
        p    p         1            p    p 3

    [Herrería]    [Casa]          [Casa]      [Huerto]

  : :  camino     p  puesto     1 Eliseo, en un banco     2 Fermín     3 Clotilde     4 Tita     5 Bruno, en la entrada
```

### Cómo se construye

Las dos zonas, los cinco vecinos, los favores y las pistas ya están. Faltan la música y los modelos definitivos.

- **Un vecino son datos, no una clase por persona.** `Vecino` es una sola escena, y lo que cambia va en su `Ficha`: el nombre, el saludo y lo que sabe contestar. El
  modelo se le pone dentro.
- **Cada `Respuesta` lleva el texto y las maneras de preguntar por ella** (D346). También dice qué hace falta saber ya para que la dé, y qué se aprende con ella. Así
  Bruno solo se decide cuando se tienen las otras dos pistas, sin código para él.
- **Las pistas son hechos de la `Memoria`**, que ya va con el personaje de una zona a otra. No hace falta un cuaderno de pistas aparte.
- **`Conversacion` son las reglas**: qué respuestas valen ahora y qué se apunta. No sabe de nodos ni de pantallas. `Charla` es la caja en la que se escribe o se habla.
- **`Interprete` solo entiende la frase**: recibe lo que se ha dicho y las respuestas posibles, y devuelve las más parecidas y si está claro. Cambiarlo no toca lo demás.
- **La conversación la guarda el vecino,** así que se acuerda de lo que ya se ha hablado y la segunda vez saluda de otra manera.
- **Mientras se habla, la cámara va al `Plano` del vecino,** por encima del hombro del personaje, y se le ve la cara. Clotilde está de espaldas a la vista de juego, así que si no,
  no se le vería.
- **Lo que dice cada uno está en `dialogos/vecinos/`:** unas 30 respuestas por vecino, también sobre su vida, y entre 430 y 600 maneras de preguntar. Se puede cambiar desde Godot.
- **Una respuesta deja de darse cuando ya hay otra mejor** (`ya_no_si`). Tita, sin la cometa, la pide; con ella, cuenta lo que vio. Es la misma pregunta con dos respuestas, y nunca valen las dos a la vez.
- **Los favores no tienen código propio.** Una patada a un `Golpeable` apunta un hecho con `Recuerdo`, y él pone en marcha la animación. Al volver a la zona se repite solo, lejos de la vista, y todo queda como estaba.
- **`LuzDeTita` solo la alumbra a ella,** para no gastar el cupo de luces del suelo en la web.
- **Se aprovecha lo que ya hay:** `Interactuable` para acercarse a hablar, `CuadroDeDialogo` para lo que dice el vecino, `Golpeable` para los favores, `Reparo` y `Susurro` para no
  atreverse a subir, y `Sendero` para los caminos.
- **`RequisitoDeSaber` es como `Requisito`, pero mira la `Memoria` en vez de la mochila.** Lo usa el `Reparo` de la ruta 2 para las tres pistas.
- **Son dos zonas nuevas:** `ruta_2.tscn` y `pueblo.tscn`. La escena del claro se llamaba `pueblo_de_noche.tscn` y ahora es `claro.tscn`, para no confundirlas.
- **Los bloques usan el material pintado con un `tinte`,** nuevo en `shaders/pintado.gdshaderinc`. Es lo que permitirá variar las casas cambiando colores (D342).
- **Casas y puestos están en el grupo `se_transparenta`,** así que se vuelven de trama cuando tapan al personaje.
- **El suelo del pueblo va a losas de 14 m,** porque en la web cada malla admite un número limitado de luces.
- **Medido como en la web:** el pueblo cuesta entre 6 y 8 ms por fotograma, menos que el camino del bosque; la ruta 2, entre 10 y 11, un poco más.

```mermaid
classDiagram
    class Vecino {
        <<Node3D>>
        +Ficha ficha
        +Marker3D plano
        abordado(vecino)
    }
    class Interactuable {
        <<Area3D>>
        usado()
    }
    class Ficha {
        <<Resource>>
        +String nombre
        +Dialogo saludo
        +Dialogo al_volver
        +Dialogo no_entiende
    }
    class Respuesta {
        <<Resource>>
        +Dialogo dialogo
        +String pregunta
        +ejemplos
        +hace_falta
        +ya_no_si
        +se_aprende
        +bool se_despide
    }
    class Charla {
        <<Control>>
        +hablar_con(vecino)
    }
    class Conversacion {
        <<RefCounted>>
        +saludar() Dialogo
        +posibles() Respuestas
        +sugerencias(cuantas) Respuestas
        +dar(respuesta) Dialogo
    }
    class Interprete {
        <<RefCounted>>
        +entender(frase, posibles) Entendido
    }
    class Memoria {
        <<RefCounted>>
        VIO_CLOTILDE
        VIO_TITA
        FAROL_DEL_CRUCE
        COMETA_BAJADA
    }
    class RequisitoDeSaber {
        <<Node>>
        se_cumple()
        no_se_cumple()
    }
    Vecino *-- Interactuable
    Vecino --> Ficha
    Ficha *-- Respuesta
    Charla --> CuadroDeDialogo : enseña lo que dice
    Charla --> Interprete : qué ha preguntado
    Vecino *-- Conversacion : se acuerda
    Charla --> Conversacion
    Charla --> AjustesCharla : cuándo duda
    Vecino ..> Charla : abordado, en la escena
    Conversacion --> Ficha
    Conversacion --> Memoria : mira y apunta
    RequisitoDeSaber --> Memoria : las tres pistas
    Recuerdo --> Memoria : apunta los favores
    Golpeable ..> Recuerdo : golpeado, en la escena
```

### Las tres pistas

```mermaid
flowchart TD
    C[Clotilde: dos tipos no le quitaban ojo] --> B
    K[Castañazo a la pared de la posada] --> T[Tita: cargaban un saco que pataleaba]
    T --> B[Bruno: tropezaron con el farol del cruce]
    B -.-> F[Patada al farol: las cáscaras suben]
    C --> S{¿Las tres pistas?}
    T --> S
    F --> S
    S --> O[Se atreve a subir hacia el bosque oscuro]
```

Lo que dice Bruno es una ayuda, y no hace falta: el farol se puede encender sin hablar con él (D352).

### Preguntarle a Clotilde

```mermaid
sequenceDiagram
    actor P as Quien juega
    participant V as Vecino
    participant C as Charla
    participant I as Interprete
    participant R as Conversacion
    participant M as Memoria
    P->>V: usar
    V->>C: abordado, hablar_con(Clotilde)
    C-->>P: su saludo, y la caja para escribir o hablar
    P->>C: «¿Has visto a una chica pelirroja?»
    C->>R: posibles()
    R->>M: qué se sabe ya
    C->>I: entender(la frase, las posibles)
    alt está claro
        I-->>C: la de Norma
        C->>R: dar(la de Norma)
        R->>M: apunta la pista
        C-->>P: «Me compró una docena. Y dos tipos no le quitaban ojo.»
    else hay duda
        I-->>C: dos o tres parecidas
        C-->>P: «¿Quieres decir...?», y elige
    else no se parece a nada
        C-->>P: «De eso no sé nada.»
    end
```

### Por decidir

- Quiénes son los dos tipos, cómo se la llevaron y por qué.
- La música del mercado, que se tiene que oír desde el cruce (D336). Todavía no hay.
- Qué hay entre el cruce y el bosque oscuro.
- Qué es portarse mal en el pueblo (D128), si se puede dar patadas a los puestos o a los vecinos.

## Hablar con los vecinos

Intención: [0067](intenciones/0067-hablar-con-los-vecinos.md). Estado: en curso. Con los cinco vecinos ya se habla, escribiendo o con el mando. Faltan la voz, e5 y más respuestas.

En el pueblo se escribe o se dice lo que se quiera, y el vecino contesta con una de sus respuestas.

### Decisiones

**D297. Las respuestas se escriben antes, con ayuda de Claude, y al jugar solo se elige una.**
- Porqué: lo decidió el usuario. Es barato, y un vecino no puede inventarse pistas.
- Descartado: un modelo que genere la respuesta mientras se juega.

**D298. Sustituida por la D346.** Decía: la elige un modelo local, `multilingual-e5-small`, que compara lo que se escribe con unas 20 maneras de preguntar cada cosa, y se queda con la más
parecida.
- Porqué: lo decidió el usuario tras ver la prueba. No necesita servidor, clave ni conexión, y si algo falla se arregla añadiendo ejemplos.
- Probado el 2026-12-29 fuera del juego, con un vecino de 15 respuestas y 26 frases que no coincidían con ningún ejemplo:

  | | Acierta a la primera | La buena está entre las tres primeras | Tarda, en un M3 Pro |
  |---|---|---|---|
  | e5, con 20 maneras de preguntar cada cosa | 23 de 26 | 25 de 26 | 1,3 ms |
  | GLiNER2.5-multi-Decide, solo con el nombre de cada respuesta | 15 de 26 | Sin medir | 77 ms |

- Las frases y los ejemplos los escribió Claude, así que con gente de verdad acertará menos.
- Descartado: Jev, de TypeSafe, a través de OpenRouter, que necesita conexión y un servidor que guarde la clave, porque el juego es público. Queda de reserva por
  si e5 no va bien en Godot. GLiNER, que acierta menos y es más grande.

**D299. También se les puede hablar por el micrófono.** Un modelo como Whisper pasa la voz a texto en el propio ordenador, y desde ahí todo sigue igual que si se
hubiera escrito.
- Porqué: lo pidió el usuario. Así con el mando también se dice lo que se quiera.

```mermaid
flowchart LR
    M[Micrófono] --> W[Whisper<br/>voz a texto] --> T[Texto]
    K[Teclado] --> T
    T --> E[Interprete<br/>qué se ha preguntado] --> R[Respuesta ya escrita]
```

**D300. Para la voz se usa Whisper `small`, y se descarga aparte, solo si se quiere.** Ocupa unos 190 MB.
- Porqué: lo decidió el usuario. Acierta casi lo mismo que escribiendo, y el juego no engorda para quien no vaya a hablar.
- Descartado: `base`, que falla bastante más; incluirlo siempre en el juego.
- Probado el 2026-12-29 fuera del juego, en un M3 Pro con su gráfica, leyendo con cuatro voces del Mac las mismas 26 frases de la D298. Escritas, e5
  acierta 23 a la primera:

  | | A la primera | Entre las tres primeras | A la primera, con ruido | Entre las tres, con ruido | Tarda | Ocupa |
  |---|---|---|---|---|---|---|
  | `base` | 17 | 22 | 9 | 17 | 0,07 s | 60 MB |
  | `small` | 22 | 25 | 15 | 21 | 0,2 s | 190 MB |

  Ayuda dejar medio segundo de silencio al principio y al final, y darle a Whisper una lista con los nombres del juego. Dos de las voces eran muy robóticas. Falta
  probarlo con voces de verdad y dentro de Godot, con el plugin `godot-whisper`, que anuncia Mac, Windows y web.

**D301. La caja en la que se escribe a un vecino lleva un botón de micrófono, y si no está descargado, al pulsarlo se pregunta si se quiere descargar**, diciendo que son
unos 190 MB. También se activa en los ajustes.
- Porqué: lo pidió el usuario, como la caja de Claude. Se descubre justo cuando hace falta.

```mermaid
stateDiagram-v2
    state "Sin descargar" as Sin
    state "Aviso: ¿descargar unos 190 MB?" as Aviso
    [*] --> Sin
    Sin --> Aviso : micrófono, o los ajustes
    Aviso --> Sin : ahora no
    Aviso --> Descargando : descargar
    Descargando --> Sin : se cancela o falla
    Descargando --> Listo : termina
    Listo --> Escuchando : micrófono
    Escuchando --> Listo : el texto sale en la caja
```

**D346. La elige un método propio, sin modelo ni descargas.** Parte las palabras en trozos de tres letras y busca la pregunta escrita que más se parece, dando más peso a los
trozos raros.
- Porqué: lo decidió el usuario el 2026-12-30. El plugin para usar e5 en Godot, NobodyWho, no tiene versión web, y el juego sí. Medido fuera del juego con los mismos
  ejemplos y 71 frases que no están en ellos, 45 de ellas nuevas y con faltas de ortografía:

  | | A la primera | Entre las tres primeras | Añade al juego | Web |
  |---|---|---|---|---|
  | e5 | 59 de 71 | 67 de 71 | Unos 120 MB, más el plugin | No |
  | Sin modelo | 60 de 71 | 70 de 71 | Nada | Sí |

- Todas las frases las escribió Claude, así que con gente de verdad acertará menos. Aguanta bien las faltas, pero no los sinónimos: se arregla añadiendo ejemplos.
- Si se queda corto, `Interprete` es lo único que hay que cambiar.

**Más adelante, e5 y más respuestas.** El usuario probó a Clotilde el 2026-12-30. Lo que hay le sirve de momento, pero no le gusta: quiere poner e5 y muchas más respuestas, para poder
hablar con los vecinos de su vida y de lo que sea.

**D347. Cuando no está claro, se enseñan hasta tres preguntas parecidas y elige quien juega.** Si no se parece a nada, el vecino dice que no sabe.
- Porqué: lo aprobó el usuario. Es mejor preguntar que contestar otra cosa.
- Desde qué parecido se duda está en `configuracion/charla.tres`.

**D348. Con el mando no se escribe: se elige entre cuatro preguntas, primero las que aún no se han hecho.**
- Porqué: lo aprobó el usuario. Cuando esté la voz (D299), también se podrá hablar.

### Por decidir

- Cómo poner e5 (D346): el plugin NobodyWho no tiene versión web, así que hay que buscar otra manera o usar e5 solo en Windows y Mac.
- Mientras se descarga. Propuesta: se puede seguir jugando y escribiendo, con lo que falta a la vista junto al micrófono y en los ajustes.
- Si se puede borrar desde los ajustes. Propuesta: sí.
- Cómo se habla. Propuesta: mantener pulsado. El texto sale en la caja y se envía aparte, así que se puede corregir antes de que el vecino conteste.
- El permiso del micrófono: en Mac hay que declararlo al exportar, y hoy no lo está.
- Qué hace quien no tenga micrófono o no quiera hablar, y la web si los modelos no funcionan ahí. Propuesta: elegir de una lista de preguntas.
- Con qué se ejecuta en Godot 4.8. El candidato es NobodyWho. Al probarlo, medir la memoria y lo que crece la descarga, unos 120 MB.

## Menú de inicio y controles

Intenciones: [0036](intenciones/0036-menu-de-inicio-y-controles.md), [0056](intenciones/0056-menu-de-ajustes.md) y
[0068](intenciones/0068-salir-al-menu-principal.md). Estado: implementado y aprobado por el usuario.

Antes de empezar se ve el claro girando, borroso, con tres botones encima. Las teclas se pueden cambiar, también con la partida empezada.

### Decisiones

**D162. El juego se abre con un menú: empezar partida, controles y salir**, en ese orden de arriba abajo. De fondo, una panorámica que gira, borrosa.
- Porqué: lo pidió el usuario. Después se añadieron el sonido (D171) y los minijuegos (D255), y los controles y el sonido pasaron a «Ajustes» (D267).
- En la web no sale «Salir», porque una página no puede cerrarse sola. En la pausa sí, desde la D355.

**D163. Al empezar, la pantalla se funde a negro** y se aclara con el personaje dormido junto a las rocas, como hasta ahora.
- Porqué: es el mismo fundido con el que se cambia de zona (D92).
- Descartado: que la cámara baje desde la panorámica hasta él, que tendría que esquivar árboles y rocas.

**D164. En controles hay una fila por acción, y a cada una se le puede poner otra tecla o un botón del ratón.** Son diez: arriba, izquierda, abajo,
derecha, usar, correr, castañazo, inventario, acercar y alejar.
- Porqué: lo pidió el usuario. A Yle y a Adri les gustaría dar el castañazo con un clic en vez de con la J.
- Se pulsa la fila, sale «Pulsa una tecla…» y vale lo siguiente que se pulse. Escape lo cancela, así que no se puede asignar.
- Se guardan en el ordenador para la próxima vez, y un botón las deja como al principio. Otro pone las del creador (D176).

**D165. Dos acciones pueden llevar la misma tecla, y entonces las dos salen con el borde rojo en la lista.** En el juego la tecla hace las dos cosas.
- Porqué: lo pidió el usuario. Cada uno decide, y el rojo avisa de que quizá no era lo que quería.
- Dentro del juego la tecla se dibuja siempre blanca.
- Con usar y correr en la misma, si hay algo a mano solo se usa. Es como iba el Espacio antes de separarlos.
- Abrir el inventario va antes que lo demás: si comparte tecla, lo otro no se hace.
- Descartado: intercambiarlas, que fue lo primero que se hizo; no dejar elegir la repetida.

**D166. Escape para la partida y abre el mismo menú, con «Seguir» en lugar de «Empezar partida».**
- Porqué: la partida no se guarda, y cerrar el juego para cambiar una tecla la perdería.
- Con el inventario abierto, Escape solo lo cierra (D125). A medio cambiar de zona no hace nada.
- Descartado: que los controles solo se puedan cambiar al principio.

**D167. Usar y correr son dos teclas distintas: Espacio y Mayús, y desde la D175, la E y el Espacio.** Cambia la D23, en la que Espacio hacía las dos cosas.
- Porqué: lo pidió el usuario. La de Mayús es la habitual para correr y se pulsa con la mano que mueve.
- Ahora se puede echar a correr aunque haya algo a mano.

**D168. La rueda y el trackpad hacen zoom siempre, y las teclas de acercar y alejar van aparte**: de serie, la + y la −.
- Porqué: la rueda no se puede mantener pulsada, así que no vale para andar ni para correr, y no se puede asignar.

**D169. Las teclas dibujadas en el juego cambian con las elegidas.** Si el castañazo va con el clic, junto a la pelota sale un ratón y no una J.
- Se guarda el sitio de la tecla y se dibuja la letra que tenga ahí ese teclado. El navegador no la dice, y allí vale la que se vio al pulsarla.

**D170. La panorámica es el claro de verdad**, con el juego parado y otra cámara.
- Porqué: empezar no tiene que cargar nada, y el personaje no se despierta ni cuentan los avisos hasta que se quita el menú.
- Descartado: una imagen ya hecha, que habría que repetir cada vez que cambie el claro.

**D175. De serie se usan las cosas con la E, se corre con el Espacio y se da el castañazo con el clic izquierdo.** Cambia la D23 y la D167.
- Porqué: lo pidió el usuario.
- Usar y correr siguen siendo dos teclas distintas, así que nada sale en rojo al principio.
- Donde este documento diga Espacio para usar o coger algo, Mayús para correr o J para patear, son las de antes. El juego dibuja siempre la que esté puesta
  (D169).

**D176. En la lista de controles, «Ajustes del creador» pone las teclas con las que juega el usuario:** el Espacio para usar y correr, y la J para el castañazo.
Las demás quedan como de serie.
- Porqué: lo pidió el usuario. Son las que tuvo el juego hasta que se separaron usar y correr.
- Usar y correr salen en rojo, como cualquier tecla repetida (D165).
- Las teclas están puestas en la escena, en `del_creador` de `ListaDeControles`, y solo las que cambian respecto a las de serie.

**D267. Los controles y el sonido están dentro de «Ajustes»**, en el menú de inicio y en el de pausa. Cambia la D162.
- Porqué: lo pidió el usuario. Con los minijuegos, el primer menú ya tenía cinco botones.
- Escape, el botón de volver del mando y «Volver» dan un solo paso atrás: de una lista a los ajustes, y de ahí al menú. Se queda elegido de donde se viene.

**D355. «Salir» en la pausa lleva al menú de inicio, sin preguntar.** Vale para la historia y para los minijuegos. El juego solo se cierra desde el menú de
inicio. Cambia la D166.
- Porqué: lo pidió el usuario para la historia, y así el botón hace lo mismo en todas las pausas.
- La historia no se guarda, así que se pierde, igual que antes al cerrar el juego. La siguiente partida empieza de cero.
- En los minijuegos, «Dejar la partida» sigue llevando a la preparación.
- Se queda a negro en 0,4 s, la mitad que al empezar la partida. Lo pidió el usuario tras probarlo.
- En la web también sale, porque ya no tiene que cerrar la página.
- Descartado: preguntar antes si se quiere perder la partida; que en los minijuegos siguiera cerrando el juego.

### Clases

```mermaid
classDiagram
    class Teclas {
        <<RefCounted>>
        qué tecla tiene cada acción
        +de(accion) InputEvent
        +poner(accion, tecla)
        +repetida(accion) bool
        +restaurar(salvo)
    }
    class Controles {
        <<autoload>>
        +tecla_de(accion) InputEvent
        +cambiar(accion, tecla)
        +repetida(accion) bool
        +restaurar(salvo)
        cambiados()
    }
    class Menu {
        <<Control>>
        +String primero
        +bool de_inicio
        +abrir()
        +cerrar()
        +volver() bool
        elegido()
    }
    class ListaDeControles {
        <<Control>>
    }
    class FilaDeControl {
        <<Control>>
        +StringName accion
        +String nombre
    }
    class TeclaDeAccion {
        <<Control>>
        +StringName accion
        +StyleBox si_se_repite
    }
    class Pausa {
        <<Node>>
    }
    class Panoramica {
        <<Camera3D>>
        +float vuelta
        +float al_irse
    }
    Controles *-- Teclas : cuáles se repiten
    Controles --> InputMap : las aplica
    Controles --> Disco : user://controles.cfg
    Menu *-- ListaDeControles
    ListaDeControles *-- FilaDeControl : diez
    FilaDeControl *-- TeclaDeAccion
    FilaDeControl --> Controles : cambiar
    TeclaDeAccion --> Controles : tecla_de, cambiados
    Pausa --> Menu : Escape
    Panoramica --> Menu : abrir, elegido
    Panoramica --> Viaje : funde a negro
    Menu --> Viaje : al_menu, al salir de la pausa
    Avisos *-- TeclaDeAccion : pelota, cruceta, acción, diálogo, correr
```

- `Teclas` es la regla, sin nodos ni disco. `Controles`, siempre cargado, la aplica al juego y la guarda.
- El menú de inicio y el de pausa son la misma escena, `Menu`, con otro texto en el primer botón. `de_inicio` dice si «Salir» cierra el juego.
  El de inicio lo abre la `Panoramica`, que solo está en el claro, y el otro, `Pausa`, que está en todas las zonas.
- `TeclaDeAccion` dibuja la tecla que toque: una letra, la barra del espacio o un ratón con el botón marcado. Sustituye a `tecla_letra` y
  `tecla_espacio`. Solo la de la lista tiene `si_se_repite`, el borde rojo.
- El resto del juego no cambia: ya pregunta por acciones (`patada`, `inventario`) y no por teclas. La acción `correr` es nueva, y la cámara escucha
  `acercar` y `alejar`.

### Cambiar una tecla

```mermaid
sequenceDiagram
    actor J as Quien juega
    participant Fila as FilaDeControl
    participant Controles
    participant Teclas
    participant Tecla as TeclaDeAccion
    J->>Fila: pulsa «Castañazo»
    Fila->>Fila: «Pulsa una tecla…»
    J->>Fila: clic izquierdo
    Fila->>Controles: cambiar(patada, clic izquierdo)
    Controles->>Teclas: poner(patada, clic izquierdo)
    Controles->>Controles: lo aplica al InputMap y lo guarda
    Controles-->>Tecla: cambiados
    Note over Tecla: la lista y los avisos dibujan un ratón
```

### Lo que hizo falta al implementarlo

- **`Viaje` funde también con el juego parado**, que es como está mientras se ve el menú.
- **El jugador y la cámara ya no se quedan las teclas para ellos**, salvo al usar algo, para que las repetidas lleguen a todas sus acciones.
- **El inventario no se abre con el juego parado.** Si no, al cerrarlo lo ponía en marcha detrás del menú.
- El desenfoque es `shaders/desenfoque.gdshader`. En la web sale menos borroso, y allí parte de una imagen más reducida.
- En `controles.cfg` se guardan números y no eventos de Godot, porque un archivo con objetos podría traer código dentro.

## Jugar con mando

Intención: [0044](intenciones/0044-jugar-con-mando.md). Estado: implementado, probado con un mando de verdad y aprobado por el usuario, con
el cambio de botones (de la D230 a la D234) y la pausa al perder el foco (D235).

Todo el juego, menús incluidos, se puede jugar con un mando. El teclado y el ratón siguen funcionando, sin elegir nada en ningún sitio.

### Decisiones

**D204. Este es el reparto de botones.** Se nombran por su sitio, porque las letras cambian de un mando a otro.

| Botón | En el juego | En los menús |
|---|---|---|
| Stick izquierdo | Andar | Moverse por las opciones |
| Izquierdo | Correr, manteniéndolo | |
| Abajo | Castañazo | Volver |
| Derecho | Usar y hablar | Aceptar |
| Arriba | Inventario | |
| De atrás, a la derecha (R) | Acercar | |
| De atrás, a la izquierda (L) | Alejar | |
| Start | Pausa | Seguir, o volver de una lista |

- Porqué: lo decidió el usuario. Correr y patear están juntos, y un solo pulgar mantiene uno y pulsa el otro para el castañazo cargado (D178).
- Descartado: correr con los gatillos; el zoom en el stick derecho.

**D205. En los menús acepta el botón derecho y vuelve el de abajo.**
- Porqué: el botón que habla y usa cosas es también el que acepta, en todo el juego. Es como en Nintendo.
- Descartado: aceptar con el de abajo, como en Xbox y PlayStation, porque los diálogos irían con un botón y los menús con otro.

**D206. Los botones se dibujan por su posición: cuatro círculos en rombo con el que toca relleno.** Amplía la D169.
- Porqué: vale para cualquier mando y no hay que saberse las letras. Es la misma idea que el ratón con su botón marcado.
- Descartado: las letras de Xbox, que en un mando de Nintendo están cambiadas de sitio; dibujar los de cada marca, porque no todos los mandos se reconocen.

**D207. Los botones del mando no se cambian, por ahora.** Desde la D230 sí se cambian. Con el mando en la mano, la lista de controles enseña los suyos.
- Porqué: es más sencillo para quien empieza, y se puede ampliar después.
- Las teclas se siguen cambiando como siempre (D164).
- Descartado: una tecla y un botón por acción, los dos cambiables.

**D208. Se dibuja la tecla o el botón de lo último que se ha tocado**, y cambia al momento.
- Porqué: no hay nada que elegir, y se puede pasar del teclado al mando a media partida.
- Mover el ratón no cuenta, ni un stick que se queda un poco torcido al soltarlo, porque puede ser sin querer.

**D209. Los de atrás son los dos de cada lado, el botón y el gatillo, y la cruceta también sirve para andar.** Desde la D232, el botón y el gatillo
van cada uno por su lado.
- Porqué: no hay que distinguirlos ni saber cuál es cuál. Se dibuja solo el lado.

**D210. Mantener acercar o alejar mueve la cámara de seguido, con el mando y con las teclas.** Cambia la D168: antes las teclas iban a saltos.
- Porqué: un botón del mando no se repite solo al mantenerlo, y así la regla es la misma para los dos. La rueda y el trackpad siguen igual.
- La rapidez es `por_segundo`, en `AjustesCamara`. Con el gatillo, según lo apretado que esté.

**D211. Si se desconecta el mando con el que se juega, la partida se para** y sale el menú.
- Porqué: suele ser que se ha quedado sin batería, y el personaje no se queda solo delante de un castañito.

**D230. Con el mando en la mano, la lista de controles cambia sus botones, igual que las teclas.** Cambia la D207.
- Porqué: lo pidió el usuario al probarlo con un mando de verdad.
- Se elige la fila, sale «Pulsa un botón…» y vale el siguiente que se pulse. Si dos acciones llevan el mismo, salen con el borde rojo (D165).
- Las teclas y los botones van cada uno por su lado: cambiar unos no toca los otros. Los dos se guardan.

**D231. Andar va siempre con el stick y la cruceta.** Esas cuatro filas se ven apagadas y no se pueden elegir con el mando.
- Porqué: el stick es una sola cosa y no cuatro, y así nadie se queda sin poder andar.

**D232. Valen los cuatro del rombo, los cuatro de atrás y las cuatro direcciones del stick derecho.** Cambia la D209: L y ZL ya no son el mismo.
- Porqué: lo pidió el usuario. Quería distinguirlos y poder llevar el zoom con el stick derecho.
- De serie, los gatillos y el stick derecho no hacen nada: quedan libres para quien los quiera.
- Los de atrás se dibujan con el mando de frente: arriba los gatillos, más altos, y debajo los botones. El stick derecho lleva al lado el izquierdo,
  pequeño.
- Un gatillo o un stick cuentan como una pulsación al pasar de su zona muerta, y no otra vez hasta que se sueltan.
- Descartado: que los dos de cada lado fueran uno solo, que fue lo primero que se hizo; apretar los sticks, que casi nadie sabe que se puede.

**D233. Start cancela la espera, y en los menús siempre acepta el derecho y vuelve el de abajo** (D205), se ponga donde se ponga usar.
- Porqué: el de abajo tiene que poder elegirse, así que no sirve para cancelar. Con los menús fijos siempre se puede volver a la lista y arreglarlo.

**D234. «Como al principio» deja como estaban solo los que se ven**: las teclas con el teclado y los botones con el mando.
- «Ajustes del creador» solo tiene teclas, así que con el mando no sale.

**D235. Si el juego deja de ser la ventana de delante, la partida se para** y sale el menú, como al desconectarse el mando (D211).
- Porqué: lo decidió el usuario. Sin el foco el juego no hace caso al mando ni a las teclas, y parecía que se había estropeado.
- Al volver sigue el menú, con «Seguir» elegido. Vale igual jugando con teclado, y en la web al cambiar de pestaña.
- Descartado: hacer caso al mando también desde detrás, porque moverían el juego los botones que se pulsan para otra cosa.

### Clases

```mermaid
classDiagram
    class Controles {
        <<autoload>>
        +con_mando() bool
        +tecla_de(accion) InputEvent
        +boton_de(accion) InputEvent
        +se_cambia(accion) bool
        +cambiar(accion, evento)
        +restaurar(salvo)
        cambiados()
        mando_perdido()
    }
    class Teclas {
        <<RefCounted>>
        qué evento tiene cada acción
    }
    class TeclaDeAccion {
        <<Control>>
        +StringName accion
    }
    class Raton {
        <<Control>>
    }
    class BotonDeMando {
        <<Control>>
        el rombo, los de atrás o un stick
    }
    class FilaDeControl {
        <<Control>>
    }
    class AvisoDeMoverse {
        <<Control>>
    }
    class Pausa {
        <<Node>>
    }
    Controles *-- Teclas : dos, las teclas y los botones
    Controles --> InputMap : aplica los dos
    TeclaDeAccion --> Controles : con_mando, cambiados
    TeclaDeAccion *-- Raton
    TeclaDeAccion *-- BotonDeMando
    FilaDeControl *-- TeclaDeAccion
    FilaDeControl --> Controles : se_cambia, cambiar
    AvisoDeMoverse --> Controles : la cruceta o el stick
    Pausa --> Controles : mando_perdido
    Pausa --> Ventana : pierde el foco
```

- Los botones de serie van en las acciones de `project.godot`, junto a la tecla. El jugador, los diálogos y el inventario no cambian: ya preguntan por acciones.
- `Teclas` sirve igual para los botones, así que `Controles` tiene dos. Al poner una tecla respeta el botón, y al revés.
- Un gatillo o un stick mandan muchos eventos seguidos mientras se mueven, y `is_action_pressed` diría que sí en todos. El jugador, los diálogos y el
  inventario preguntan con `Input.is_action_just_pressed_by_event`, que solo dice que sí en el primero.
- `TeclaDeAccion` se redibuja con `cambiados`, que avisa también al pasar del teclado al mando. Los avisos y los susurros cambian solos.
- La pausa tiene su acción, `pausa`, con Escape y Start. Con la de volver, `ui_cancel`, que en el mando es el botón de abajo, cada patada abriría el menú.
- Godot no trae ningún botón de mando para aceptar ni para volver en los menús, así que `ui_accept` y `ui_cancel` están en `project.godot`. Moverse por
  ellos con el stick sí viene hecho.

### Del teclado al mando

```mermaid
sequenceDiagram
    actor J as Quien juega
    participant Controles
    participant Tecla as TeclaDeAccion
    participant Jugador
    Note over Tecla: junto a la pelota se ve un ratón
    J->>Controles: mueve el stick
    Controles->>Controles: ahora se juega con mando
    Controles-->>Tecla: cambiados
    Note over Tecla: se ve el rombo con el de abajo relleno
    J->>Jugador: botón de abajo
    Jugador->>Jugador: patada
```

### Lo que hizo falta al implementarlo

- **`Controles` mira lo que se toca en la ventana, antes que nadie.** Si no, no se enteraría de lo que se quedan el inventario o una fila que espera tecla.
- **Una fila que espera tecla deja de esperar si se coge el mando.**
- `AvisoDeMoverse` cambia la cruceta WASD por un stick con cuatro flechas.
- Con el stick a medias el personaje anda más despacio, sin haber tenido que hacer nada.

## Vibración del mando

Intención: [0061](intenciones/0061-vibracion-del-mando.md). Estado: implementado, probado con un Joy-Con y
aprobado por el usuario.

El mando vibra con los golpes, más con los fuertes y lo que más con las explosiones. Vale para la aventura y los minijuegos.

### Decisiones

**D275. Vibra con lo que se da, con lo que se recibe y con las explosiones.** Una patada al aire no vibra.

| Qué pasa | Fuerza | Dura |
|---|---|---|
| Patada floja que da a algo | 25 % | 0,1 s |
| Castañazo que da a algo | 60 % | 0,2 s |
| Caer de culo | 70 % | 0,3 s |
| El gigante hace temblar el suelo | 70 %, o menos si el temblor es flojo | 0,3 s |
| Explosión | 100 % al lado; a 8 metros ya no se nota | 0,5 s |
| Quedarse sin aguante por una patada, en los minijuegos | 50 % | 0,2 s |
| Marcar un punto | 70 % | 0,25 s |

- Porqué: lo pidió el usuario. Si la patada al aire no vibra, con el mando en la mano se sabe si se ha dado.
- La explosión baja deprisa con la distancia, porque en la lluvia de bombas (D274) caen varias por segundo y el mando no pararía.
- Los dos últimos ya vibraban así desde los minijuegos.
- Descartado: que vibre solo con los golpes que se dan.

**D276. Manda la más fuerte.** Una más floja no corta la que esté sonando; otra igual o más fuerte, sí.
- Porqué: el mando solo sabe hacer una a la vez, y una patada floja apagaría una explosión.

**D277. En la aventura vibra el mando que se esté usando, y con teclado ninguno. En los minijuegos, cada persona siente lo suyo en el suyo.**
- Un mando que no puede vibrar no hace nada, y no hay que mirarlo antes: Godot no le manda nada.
- En la web no vibra ninguno: Godot 4.8 no lo tiene hecho para el navegador.
- No hay opción para apagarla: no se ha pedido.

### Clases

```mermaid
classDiagram
    class Vibracion {
        <<Node>>
        +golpear(fuerza)
        +caer()
        +temblar(fuerza)
        +explotar(sitio)
        +recibir_patada()
        +celebrar()
    }
    class AjustesVibracion {
        <<Resource>>
        fuerza y segundos de cada cosa
    }
    class Manejo {
        <<RefCounted>>
        +vibrar(fuerza, segundos)
    }
    class ManejoDePersona {
        su mando, o el que se use
    }
    class ManejoDeNpc
    Jugador *-- Vibracion
    Jugador --> Manejo
    Vibracion --> AjustesVibracion
    Vibracion --> Manejo : vibrar
    Manejo <|-- ManejoDePersona
    Manejo <|-- ManejoDeNpc
    Patada --> Vibracion : acertada
    Combate --> Vibracion : temblado
    Proyectil --> Vibracion : explota, a todas las del grupo
    Concursante --> Vibracion : recibir_patada
    Encuentro --> Vibracion : celebrar
```

- `Vibracion` va en la escena del personaje y sabe qué se siente con cada cosa. `Manejo` sabe en qué mando, y el de un NPC no hace nada.
- La bomba avisa a todas las `Vibracion` a la vez, y cada una mira lo lejos que está. Así vale igual con un personaje que con seis.
- Los números están en `configuracion/ajustes_vibracion.tres`.

## Menú de sonido

Intención: [0037](intenciones/0037-menu-de-sonido.md). Estado: implementado y aprobado por el usuario.

Una opción de «Ajustes» (D267), junto a los controles, con cinco volúmenes. Se puede abrir también con la partida empezada (D166).

### Decisiones

**D171. Los sonidos se reparten en categorías, y encima hay un volumen general.**

| Volumen | Qué lleva |
|---|---|
| General | Todo a la vez |
| Efectos de sonido | Búho, viento, grillos, puertas, recoger objetos, llave, farolillo, tronco y pelota. También los pasos, los jadeos y los ronquidos del personaje |
| Enemigos | Pasos, maraca y hojas de los castañitos, quejido y risa del gigante, y los gruñidos del bosque |
| Golpes y ataques | El castañazo y su silbido, los golpes a los castañitos, el pisotón del gigante, las bellotas, la bomba y la caída de culo |
| Música | La de la pelea con el gigante |

- Porqué: las categorías las pidió el usuario. El personaje va en efectos porque no es ni un enemigo ni un golpe.
- La música tiene el suyo desde que la hay en la pelea con el gigante (D216). La melodía de encontrar un objeto sigue en efectos.

**D172. Al mover un volumen suena un ejemplo de su categoría.**
- Porqué: el juego está parado detrás y no se oye nada más, así que sin él se ajustaría a ciegas.
- Suena mientras se mueve y una vez más al dejarlo, y se calla al salir. Hay que pararlo, porque la maraca está hecha para repetirse sin fin.
- La rueda y el trackpad no mueven las barras: con un solo gesto encima se quedaban a cero. Van con el ratón, arrastrando, o con las flechas.

**D173. De serie va todo al 100 %, que es como sonaba, y lo elegido se guarda en el ordenador**, como las teclas (D164). Un botón lo deja como al principio.

**D174. Cada categoría es un bus de audio de Godot que pasa por el general.** Están en `default_bus_layout.tres`, y cada sonido solo dice en su escena cuál es
el suyo.
- Porqué: ningún sonido necesita código, y cada uno conserva su volumen respecto a los demás.
- Un sonido nuevo tiene que llevar su `bus`. Si no, solo le afecta el general.

### Clases

```mermaid
classDiagram
    class Volumenes {
        <<autoload>>
        +de(categoria) float
        +cambiar(categoria, volumen)
        +restaurar()
        cambiados()
    }
    class ListaDeVolumenes {
        <<Control>>
        +abrir()
        cerrada()
    }
    class FilaDeVolumen {
        <<Control>>
        +StringName categoria
        +String nombre
        +AudioStream ejemplo
    }
    Menu *-- ListaDeVolumenes
    ListaDeVolumenes *-- FilaDeVolumen : cinco
    FilaDeVolumen --> Volumenes : cambiar, cambiados
    Volumenes --> AudioServer : un bus por categoría
    Volumenes --> Disco : user://sonido.cfg
```

- `Volumenes` no sabe qué categorías hay: usa los buses del proyecto. Así, para añadir una bastan un bus y una fila.
- No hay una regla aparte, como `Teclas`, porque los volúmenes no dependen unos de otros.

## Colisiones suaves

Intención: [0041](intenciones/0041-colisiones-suaves.md). Estado: implementado y aprobado por el usuario.

El personaje ya no se frena al rozar algo ni se atasca contra un árbol o una roca si no va derecho contra ellos.

La causa era `Jugador`: cada paso partía de la velocidad que le había dejado el choque y volvía a quitarle lo que iba de lado. En diagonal
contra un muro se quedaba en 0,4 m/s de los 3,8 que lleva corriendo.

### Decisiones

**D192. Al rozar algo se sigue por su costado sin perder rapidez.** Vale para todo lo que choca fuera de casa: bordes, árboles, rocas y la casita.
- Porqué: es lo que más le gustó al usuario al probarlo, y con 3,8 m/s en diagonal contra un muro no se nota ningún freno.
- Descartado: dejarlo como estaba; quitar solo el freno, que resbala más despacio y sigue parando cerca de la esquina de un tronco.

**D193. De frente, un árbol o una roca paran.** A menos de 7° de ir derecho no se mueve de lado, y de ahí a 37° va cogiendo rapidez.
- Porqué: ir derecho contra algo es querer llegar a ello, no rodearlo.
- Descartado: que también los rodee solo, porque el juego mueve al personaje hacia donde no se ha pulsado.

**D194. En los bordes de los escenarios, además, busca la salida.** Si va de frente contra un borde y por un lado se pasa a menos de 2,4 m, va hacia
ese lado. Si no hay por dónde, se para.
- Porqué: en un borde curvo o con esquinas no hay nada que alcanzar, y pararse solo estorba.

**D195. Es borde lo que está en el grupo `borde`.** Son el muro de `Borde`, las paredes de la casa por dentro y el árbol caído que cierra el camino.
- Porqué: se marca en cada escena, sin que el jugador conozca cada tipo de pared.
- Descartado: una capa de física propia, que obligaría a añadirla a la máscara de todo lo que ya choca con el mundo.

**D196. En un rincón se para, sin temblar.** Mientras resbala, mira hacia donde va y no hacia la tecla.
- Porqué: entre dos paredes que se contradicen iría de una a otra en cada paso; y mirando a la pared andaría de lado.

**D248. Dentro de casa no se resbala.** El personaje se queda contra lo que toca y mira hacia donde se pulsa.
- Porqué: lo pidió el usuario. Al ir a patear un mueble se deslizaba por él, miraba para otro lado y fallaba.
- Es `resbala`, en `Jugador`, apagado en la escena de la casa. Con él apagado no se usa `Resbalon`, así que rozando un mueble en diagonal casi se para, como
  antes de la intención 0041.

### Clases

`Resbalon` es una clase suelta, como `Aguante` o `Derribo`: recuerda qué lado ha elegido, para no dudar entre los dos.

```mermaid
classDiagram
    class Jugador {
        +resbala: bool
        -resbalon: Resbalon
    }
    class Resbalon {
        +de_partida() Vector2
        +desviar(querida: Vector2, delta: float) Vector2
        +resbalando() bool
        +olvidar()
    }
    class AjustesJugador {
        +resbalon_de_frente = 7°
        +resbalon_del_todo = 37°
        +resbalon_busca_salida = 2,4 m
    }
    class Borde {
        +GRUPO = "borde"
    }
    Jugador --> Resbalon : antes de moverse
    Resbalon --> AjustesJugador
    Resbalon ..> Borde : mira el grupo
```

### Un paso contra algo

```mermaid
flowchart TD
    A[Velocidad que quiere llevar] --> B{¿Toca algo?}
    B -- no --> Z[Sigue igual]
    B -- sí --> C{¿Va de frente?}
    C -- no --> D[Sigue por el costado]
    C -- sí --> E{¿Es un borde?}
    E -- no --> P[Se para]
    E -- sí --> F{¿Hay salida cerca?}
    F -- no --> P
    F -- sí --> D
    D --> G{¿Otra pared le hace volver?}
    G -- sí --> P
    G -- no --> M[Se mueve]
```

La velocidad que quiere llevar se guarda de un paso a otro sin el choque: al dejar la pared atrás ya va a la rapidez de siempre. Un derribo,
una patada que rompe algo o aparecer en otro sitio la borran (`olvidar`).

### Lo que hizo falta al implementarlo

- **La salida de un borde se busca sin atravesarlo:** un paso atrás, uno al lado y otro adelante. Mirando solo si más allá había sitio, contaba el de
  detrás del muro, y de frente contra el fondo del camino el personaje se iba él solo a la esquina.

## Minijuegos en local

Intenciones: [0055](intenciones/0055-minijuegos-en-local.md), [0057](intenciones/0057-ver-jugar-a-los-npc.md),
[0059](intenciones/0059-bombas-que-explotan-solas.md), [0060](intenciones/0060-lluvia-de-bombas.md),
[0063](intenciones/0063-flecha-de-la-patada.md), [0064](intenciones/0064-lluvia-en-solitario.md) y
[0070](intenciones/0070-minijuego-sobre-hielo.md). Estado: implementado y probado por el usuario, a quien le gusta. Se sigue iterando.
Él pidió los dos juegos, que valgan para una a cuatro personas con NPC y que los equipos se distingan por color y forma. Todo lo demás lo eligió Claude,
y no se ha repasado punto por punto.

Desde el menú de inicio, «Minijuegos» lleva a una pantalla donde se elige a qué se juega y con quién. Hay fútbol, un pilla pilla con bombas, una lluvia
de bombas y una batalla en el hielo.

### Decisiones

**D255. Los minijuegos van aparte de la historia, en su propia escena, y se abren desde el menú de inicio.**
- Porqué: se puede jugar un rato con gente sin haber empezado la partida, y nada de lo que pase ahí la toca. El personaje es el mismo, con su patada, su
  carrera y su aguante, así que quien sabe jugar a una cosa sabe jugar a la otra.
- Descartado: encontrarlos dentro del pueblo, que obliga a llegar hasta ellos y destripa la historia a quien solo venga a jugar.

**D256. Hasta cuatro personas y seis personajes en total.** Quien se une ocupa el sitio de un NPC, y los NPC van al equipo que tenga menos gente.
- Porqué: cuatro lo pidió el usuario. Con más de seis no caben bien en la pantalla ni en el campo.
- En LAN pueden ser seis personas (D281).

**D257. Cada uno se une pulsando su propio botón**: F para el teclado, L para las flechas o un botón cualquiera de su mando.
- Porqué: no hay que saber qué número de mando tiene cada uno, y así ya sabe cuál es su botón de patear.
- Quien abre la pantalla ya está dentro, con lo que lleve en la mano.
- Descartado: elegir el aparato de cada uno en una lista.

**D258. En un teclado caben dos.** Uno lleva las teclas de siempre, y además patea con F. El otro anda con las flechas, corre con K y patea con L.
- Porqué: con un solo mando, o sin ninguno, ya se puede jugar con alguien.
- El teclado y los mandos usan los controles que se hayan elegido (D164, D230). Las flechas son fijas.

**D259. Cada bando es un color y una forma, siempre juntos:** círculo azul, cuadrado rojo, triángulo amarillo, rombo verde, estrella rosa y cruz blanca.
- Porqué: lo pidió el usuario, por quien no distinga los colores.
- Van encima del personaje junto a su nombre, en la marca del suelo, en el marcador, en las porterías y en la bomba que alguien acaba de patear. La
  ropa se tiñe del color, como ayuda y nunca sola.
- Los nombres son J1, J2, J3 y J4, y se pueden cambiar. Los NPC se llaman como cosas del bosque.

**D260. El fútbol va siempre por equipos y no tiene fueras ni faltas:** el seto devuelve el balón. Gana quien más goles meta.
- Porqué: es el fútbol más sencillo que sigue siendo fútbol, y no se para nunca salvo en los goles.
- Si el balón se queda olvidado nueve segundos, vuelve al centro. En propia puerta cuenta para el otro equipo, y se dice de quién ha sido.

**D261. En las bombas, el punto es de quien la patea, si le da a un rival antes de que se frene.** Mientras va deprisa lleva encima su distintivo.
- Porqué: se ve de quién es y de cuál hay que apartarse. Una bomba parada no hace nada, y se puede pasar por su lado.
- A los de tu equipo no les hace nada.
- Hay bomba y media por personaje, cinco como mínimo, y la que falta se repone en medio segundo como mucho. Lo pidió el usuario: con menos de
  una por cabeza caían muy pocas y muy de vez en cuando.
- Quien la recibe sale volando y está a salvo 2,2 segundos, el tiempo de levantarse.

**D273. Una bomba que a los 8 segundos de caer no le ha dado a nadie explota sola y empuja a quien esté a menos de 2,4 metros.** Los dos últimos
segundos parpadea en rojo, y un aro en el suelo marca hasta dónde llega.
- Porqué: lo pidió el usuario. Así una bomba olvidada también cuenta, y hay prisa por usarla. El aviso es para que dé tiempo a apartarse.
- Patearla no reinicia la cuenta: se puede dejar junto a alguien cuando está a punto.
- Empuja a todos, también a los de tu equipo y a quien la pateó, y más cuanto más cerca. No da puntos: el punto es por darle a alguien con ella.
- Quien está a salvo no se entera, y a quien empuja queda a salvo como si le hubieran dado.
- Los NPC se apartan las mismas veces que esquivan una bomba, según su nivel.
- La cuenta es una pieza aparte, `CuentaAtras`, en la bomba de los minijuegos. La del gigante sigue sin explotar sola (D143).
- Los segundos, el aviso, la distancia y el empujón son provisionales.

**D274. En la lluvia de bombas, las bombas explotan a los 2 segundos de caer, cada uno tiene tres vidas y gana el último bando en pie.** Las vidas son
las hojas que lleva encima del nombre.
- Porqué: lo pidió el usuario. Es lo contrario del pilla pilla: aquí nadie las lanza, hay que esquivarlas.
- No se pueden patear. Las patadas a los rivales sí valen, y los dejan sin aguante.
- El aro sale en cuanto la bomba toca el suelo, y antes avisa la sombra.
- Cada una cae donde más lejos queden las que ya hay, para que entre todas ocupen el claro. Tres de cada diez lo hacen cerca de alguien, para que no
  valga quedarse quieto. Descartado: que más de la mitad fuera a por alguien, como al principio, porque se amontonaban y bastaba con ir dando vueltas.
- No hay tiempo que elegir. Empieza cayendo una cada segundo y medio, y en dos minutos llega a tandas de seis cada medio segundo, para que se acabe
  aunque se juegue muy bien. Repartirlas sin que cayeran más no bastaba: quien esquiva casi todo aguantaba igual.
- Las de una tanda no caen en el mismo instante, sino en unas décimas: si no, estallarían todas con el mismo sonido a la vez.
- Quien se queda sin vidas desaparece. Por equipos, un equipo sigue mientras le quede alguien.
- Si la misma bomba fuera a dejar a todos fuera, esa no cuenta y se sigue. Descartado: el empate, porque siempre tiene que ganar alguien.
- En el resultado, primero quien más aguantó.
- Los NPC ven venir siete, ocho o casi todas de cada diez, según su nivel, y buscan el sitio seguro que tengan más a mano.
- Las vidas, los ritmos y la puntería son provisionales.

**D290. La lluvia de bombas se puede jugar en solitario, a batir el récord de tiempo.** Son las mismas reglas y las mismas tres vidas, y se acaba al
perderlas.
- Porqué: lo pidió el usuario, que a los NPC les gana siempre.
- Se elige en la preparación, donde «Todos contra todos» y «Por equipos», y solo sale si hay una única persona. Es un atajo para quitar a los NPC:
  no hay un modo guardado aparte que pueda contradecir a la gente que hay (como en la D268).
- En la preparación, el récord va en un cartel propio, encima de los paneles, siempre que esté puesta la lluvia, aunque no se vaya a jugar solo.
  Lo pidió el usuario: al principio iba dentro de la explicación y solo al elegir el solitario, y no se veía.
- También se ve durante la partida, que avisa al pasarlo. Va en décimas y hay uno por ordenador, en `user://records.cfg`.
- La cámara enseña el claro entero, sin acercarse: de cerca no se sabría dónde caen las demás bombas.
- Si se cambia el ritmo de la lluvia, los récords de antes ya no se comparan bien. Por ahora no se borran.
- Descartado: un récord por nombre, porque casi siempre se juega como J1.

**D262. Una patada a un rival lo deja sin aguante, como si se hubiera cansado.** Si ya lo estaba, no vuelve a empezar.
- Porqué: lo primero lo pidió el usuario. Lo segundo, para que nadie se quede atrapado a patadas.
- En el fútbol no se puede patear a nadie.

**D289. Mientras se mantiene la tecla de correr, quieto o en marcha, una punta pegada por fuera al aro del suelo dice hacia dónde saldría la patada.**
Lleva el color del bando. La llevan también los NPC. En el suelo no sale, porque no se puede patear.
- Porqué: lo propuso Rulas tras probarlo. Desde la cámara de grupo no se distingue bien hacia dónde mira cada uno.
- Apunta con la misma regla que la patada: hacia lo que tenga muy cerca, aunque esté al lado (D239), hacia lo que tenga al alcance (D27) o, si no hay
  nada, hacia donde mira.
- En marcha cuenta con lo que se van a mover el personaje y el balón hasta que llegue el pie. Esprintando es casi un metro, y sin eso se desviaba más de
  55° de por donde salía. Aun así falla si el cuerpo empuja el balón antes que el pie, o si al pulsar todavía no lo tiene cerca.
- No crece con la carga, porque la fuerza no depende de lo que se espere (D183).
- Se ve también a través del personaje y del balón. Si no, la tapaban justo al ir a patearlo o al apuntar hacia el fondo.
- Sigue sin poderse girar en el sitio (D179): se apunta colocándose.
- Descartado, tras probarlo: que saliera solo al cargar la patada quieto. El usuario la quiere también corriendo.
- Descartado: que se vea siempre, tenue, que son seis moviéndose a la vez; una línea larga, que se mezcla con las de los demás.

**D263. Se juega a tiempo, de uno a cinco minutos, y si hay empate decide el siguiente punto.** En los últimos treinta segundos la música se acelera.
- Porqué: se sabe cuánto dura y siempre gana alguien.
- Descartado: llegar a unos puntos, que con NPC flojos se hace eterno.

**D264. Los NPC juegan con las mismas reglas que las personas.** Andan, corren, se cansan y patean igual. Los tres niveles cambian lo que tardan en
reaccionar, lo que apuntan y las veces que esquivan.
- Porqué: así perder contra ellos no parece trampa, y un nivel nuevo es solo un recurso más.

**D265. Una sola cámara para todos, que se aleja lo que haga falta para que quepan.**
- Porqué: se ve siempre a los demás, y en eso consisten los dos juegos.
- Descartado: partir la pantalla, que con cuatro deja trozos pequeños y dibuja la escena cuatro veces.
- En LAN, quien juega solo en su ordenador puede elegir otra (D285).

**D266. Se recuerda lo último que se eligió y los nombres**, en `user://minijuegos.cfg`. De los resultados solo se guarda el récord de la lluvia (D290).

**D268. Pueden jugar solo los NPC, de dos a seis, para verlos.** Todas las personas se pueden quitar, también la última, y su sitio lo ocupa un NPC.
Amplía la D256.
- Porqué: lo pidió el usuario.
- Al abrir la pantalla sigue habiendo una persona dentro (D257). El botón de empezar pasa a decir «¡A mirar!».
- Sin nadie dentro, en el mando solo une Start: los demás botones hacen falta para moverse por la pantalla y empezar.
- Descartado: una opción aparte de «modo espectador», que sería otra forma de decir que no hay personas.

### Clases

```mermaid
classDiagram
    class Minijuegos {
        <<Node3D>>
        la escena
    }
    class Preparacion {
        <<Control>>
        elegida()
    }
    class Partida {
        <<RefCounted>>
        +entrar(aparato, nombre) Participante
        +salir(persona)
        +todos() Array
        +lo_que_falta() String
    }
    class Participante {
        <<RefCounted>>
        +nombre, bando
    }
    class Aparato {
        <<RefCounted>>
        teclado, flechas o un mando
    }
    class Distintivo {
        <<Resource>>
        color y forma
    }
    class Encuentro {
        <<Node>>
        reloj, saque y final
    }
    class Marcador {
        <<RefCounted>>
        +sumar(bando)
        +gana() int
    }
    class RecordDeLluvia {
        <<RefCounted>>
        +mejor() float
        +intentar(segundos) bool
    }
    class Juego {
        <<Node3D>>
        punto(bando, autor, noticia)
        +colocar()
        +empezar()
        +parar()
    }
    class Concursante {
        <<Node3D>>
        el personaje con su bando
    }
    class Manejo {
        <<RefCounted>>
        +rumbo() Vector2
        +mantiene_correr() bool
        +pulsa(accion, evento) bool
    }
    class Cerebro {
        <<RefCounted>>
        +avanzar(delta)
    }
    Minijuegos *-- Preparacion
    Minijuegos *-- Juego : el que toque
    Minijuegos *-- Encuentro
    Preparacion *-- Partida
    Partida *-- Participante
    Participante --> Aparato : solo las personas
    Participante --> Distintivo
    Encuentro *-- Marcador
    Encuentro --> Juego : oye punto y novedad
    Encuentro *-- Concursante
    Juego <|-- Futbol
    Juego <|-- JuegoConBombas
    JuegoConBombas <|-- Bombas
    JuegoConBombas <|-- Lluvia
    Juego --> Marcador : crea el suyo
    Marcador <|-- MarcadorDeVidas
    Lluvia --> MarcadorDeVidas
    Encuentro ..> RecordDeLluvia : en solitario
    Preparacion ..> RecordDeLluvia : lo enseña
    Concursante --> Participante
    Concursante *-- Jugador
    Concursante *-- FlechaDePatada
    FlechaDePatada --> Jugador : si apunta y hacia dónde
    Concursante --> Cerebro : solo los NPC
    Jugador --> Manejo
    Manejo <|-- ManejoDePersona
    Manejo <|-- ManejoDeNpc
    Aparato --> ManejoDePersona : lo crea
    Cerebro --> ManejoDeNpc : dice qué pulsa
    Cerebro <|-- CerebroDeFutbol
    Cerebro <|-- CerebroDeBombas
    Cerebro <|-- CerebroDeLluvia
    JuegoConBombas o-- ProyectilConDueno
    ProyectilConDueno --> Proyectil : la bomba del gigante
    ProyectilConDueno --> CuentaAtras : solo las bombas
    CuentaAtras --> Proyectil : la rompe
    JuegoConBombas --> CuentaAtras : oye estalla
```

- **`Manejo` es lo único que cambia en el personaje.** Antes `Jugador` preguntaba a `Input`; ahora pregunta a quien lo lleve. En la historia es un
  `ManejoDePersona` con las acciones de siempre.
- `Aparato` copia las acciones del juego con su nombre detrás, como `correr@2_1`, cada una solo con los eventos de su mando. Se quitan al acabar.
- `Juego` tiene una subclase por juego, y no datos, porque lo que cambia son las reglas. El reloj, el marcador y las pantallas son de `Encuentro`, así
  que otro juego sería una escena con su campo, su `Juego` y su `Cerebro`.
- `ProyectilConDueno` se llamaba `BombaConDueno`. Vale igual para las bolas de nieve, que no llevan `CuentaAtras`.
- `JuegoConBombas` tiene lo que comparten el pilla pilla y la lluvia: cómo caen, a quién empujan y las patadas. El campo es la misma escena, `claro`.
- Cada `Juego` crea su marcador. En `MarcadorDeVidas` los puntos son vidas, y el resto del encuentro no nota la diferencia.
- `Partida` y `Marcador` no saben de nodos ni de pantallas.
- Para la historia se añade poco: `Patada` avisa de a qué da y puede tener intocables, `Proyectil` se puede romper desde fuera, y `Menu` admite un
  segundo botón, que la pausa usa para «Dejar la partida».

### Batalla en el hielo

Intención: [0070](intenciones/0070-minijuego-sobre-hielo.md). Lo que pidió el usuario: hielo rodeado de agua, resbalar un poco, bolas de nieve que
congelan, empujar a los congelados, quien cae pierde y los demás siguen, y la música de siempre con cascabeles. Las decisiones D356 a D358 las eligió
entre varias opciones el 2026-12-31. Los números son provisionales.

**D356. Las bolas de nieve caen del cielo, se quedan en el hielo y se lanzan de una patada.** A quien le da la de un rival se queda congelado 2,2
segundos.
- Porqué: son los controles de siempre, con la flecha (D289), y hay que ir a por ellas.
- También congela la que cae encima de alguien, que por algo avisa su sombra.
- Congelado no lo congela otra, y al soltarse está a salvo 1,8 segundos, para que nadie se quede atrapado.
- Descartado: que cada uno lance las suyas, que pide un control y una animación nuevos; que solo haya que esquivarlas, que ya es la lluvia.

**D357. A un congelado se lo empuja andando contra él, y de una patada sale disparado.** Los de su equipo también pueden, pero solo con el cuerpo.
- Porqué: con el cuerpo es lento y hay que arrimarse al borde; la patada es rápida, pero hay que apuntar.
- De una patada resbala mucho: 6 metros con una floja, y con un castañazo cruza la pista. Lo pidió el usuario tras ver la primera versión, en la que
  la floja lo movía uno. Mientras siga deslizándose, el bloque no se rompe, salvo que el de dentro forcejee (D362).
- Cada patada resquebraja el bloque y lo suelta 0,7 segundos antes, para que no se le pueda tener encerrado a patadas.
- Si choca con otro congelado, le pasa el empujón. Quien no está congelado lo para.
- A quien no está congelado, la patada solo lo cansa (D262).

**D362. Quien está congelado se suelta antes si aporrea la patada: en la mitad de tiempo, 1,1 segundos en vez de 2,2.** El bloque se va llenando de
rajas, y al final se rompe.
- Porqué: lo pidió el usuario. Así hay algo que hacer mientras se está dentro.
- Cada pulsación dobla durante 0,3 segundos lo deprisa que se va el hielo. Pulsando seguido se llega justo a la mitad, y más rápido no baja de ahí, para
  que no gane quien tenga mejor dedo ni quien use un botón turbo.
- También vale mientras se resbala: de una patada floja se para a los 3 metros en vez de a los 6.
- Las rajas salen aunque no se pulse nada, más despacio, y así los demás ven lo que le queda.
- Los NPC también forcejean, más cuanto mejor es su nivel.

**D358. El hielo se va rompiendo del borde hacia dentro, y al final no queda nada.** Cada trozo se agrieta y tiembla 2 segundos antes de hundirse.
- Porqué: así siempre se acaba, en un minuto como mucho, y cada vez hay que jugar más juntos.
- La música se acelera cuando queda menos de la mitad.
- Descartado: que cayeran cada vez más bolas, que no obliga a acabar.

**D359. Quien cae al agua se queda fuera a la primera, y gana el último bando en pie.** Es el `MarcadorDeVidas` de la lluvia, con una vida.
- Si los últimos caen en el mismo instante, gana el que menos se había hundido: siempre tiene que ganar alguien.
- Con la partida acabada ya no se pierde: a quien gana y se cae, el agua lo devuelve al hielo, y si ya no queda, reflota una placa.

**D360. Resbalar es otro `AjustesJugador`, no otro personaje.** Con `patina`, la velocidad se acerca poco a poco a la que se pide, también esprintando.
- Porqué: andando se tarda 0,9 metros en parar y esprintando 2,6. Se nota, pero se controla.
- Cada `Juego` puede traer los suyos y su música. Si no trae, los de siempre.

**D361. La música del hielo es la de los minijuegos con otros instrumentos:** campanas en la melodía y cascabeles donde había madera y maraca. El
ritmo, las notas y los tambores son los mismos.
- Porqué: lo pidió el usuario, para que suene a Navidad. Al principio eran los cascabeles encima de la de siempre, con su madera.
- Sale del mismo guion que las demás, `fuentes/sonidos/musica_de_pelea.py`.

```mermaid
classDiagram
    class Hielo {
        <<Node3D>>
        las reglas
    }
    class Pista {
        <<Node3D>>
        +hay_hielo(punto) bool
        +aguanta(punto) bool
        +agua_mas_cercana(punto) Vector2
        +agrietar(cuantas)
    }
    class Placa {
        <<StaticBody3D>>
        entera, agrietada o hundida
        +agrietar(aviso)
    }
    class BloqueDeHielo {
        <<Node3D>>
        +encerrar(segundos)
        +resquebrajar(segundos)
    }
    class ProyectilConDueno {
        <<Node>>
        antes, BombaConDueno
    }
    Juego <|-- Hielo
    Cerebro <|-- CerebroDeHielo
    Hielo *-- Pista
    Pista *-- Placa
    Hielo *-- BloqueDeHielo : uno por concursante
    Hielo o-- ProyectilConDueno : las bolas de nieve
    Hielo --> MarcadorDeVidas
    BloqueDeHielo --> Jugador : lo congela y lo suelta
    CerebroDeHielo --> Pista : por dónde puede andar
```

```mermaid
stateDiagram-v2
    [*] --> Suelto
    Suelto --> Congelado : le da una bola de nieve
    Congelado --> Congelado : lo empujan y se desliza
    Congelado --> ASalvo : pasan 2,2 s, o la mitad si forcejea
    ASalvo --> Suelto : pasan 1,8 s
    Suelto --> Fuera : cae al agua
    ASalvo --> Fuera : cae al agua
    Congelado --> Fuera : cae al agua
    Fuera --> [*]
```

- Simulando a NPC, con cuatro o más dura de media entre 30 y 40 segundos. De dos en dos, unos diez.
- La pista se hace al empezar, con hexágonos deformados que encajan entre sí. Cada partida se rompe de otra manera.
- Los NPC no pisan lo que se está agrietando las mismas veces que ven caer una bomba, según su nivel, y a los congelados los llevan hacia el agua que
  tengan más cerca.

### Un punto con una bomba

```mermaid
sequenceDiagram
    actor A as J1
    participant P as Patada
    participant B as Bombas
    participant D as ProyectilConDueno
    participant V as Concursante rival
    participant E as Encuentro
    A->>P: patea
    P-->>B: da(la bomba)
    B->>D: poner(J1)
    Note over D: lleva el círculo azul
    D->>D: choca, y aún va deprisa
    D-->>B: alcanza(rival, J1, rumbo)
    B->>V: volar y ponerse a salvo
    B-->>E: punto(azul, J1, «J1 ha cazado a…»)
    E->>E: suma y lo cuenta
```

### Por decidir

- Lo de arriba que no pidió el usuario y quiera cambiar.
- Si el fútbol debe tener también castañazos a los rivales, o portero.

### Lo que hizo falta al implementarlo

- **El balón se queda congelado hasta el saque.** Al aparecer los personajes de golpe en su sitio, la física creía que venían corriendo y lo lanzaba.
- **El aguante va en una barra crema debajo del nombre.** El círculo azul de la historia se confundía con el distintivo del equipo azul.
- **En el resultado, la cámara deja a los que ganan por encima del cartel**, que si no los tapaba.
- **Con el botón con el que alguien se une no se elige nada**, porque el de abajo del mando es también el de volver.

## Minijuegos en LAN

Intención: [0062](intenciones/0062-juego-en-lan.md). Estado: acordado con el usuario, sin implementar. Es para la 0.7.0.

Los minijuegos se pueden jugar también entre varios ordenadores de la misma red. Uno crea la partida, el **anfitrión**, y los demás entran, los
**invitados**. En cada ordenador puede haber una persona o varias, y lo de jugar en local sigue igual.

### Decisiones

**D278. El juego en LAN es para los tres minijuegos, en Windows y Mac.** La aventura sigue siendo de una persona, y en la web no sale la opción.
- Porqué: la historia, el inventario, las zonas y el gigante están pensados para un solo personaje. Y un navegador no puede crear ni buscar partidas:
  Godot 4.8 no tiene ahí ni ENet ni UDP, solo WebSocket como cliente y WebRTC.
- Descartado: que desde la web se pueda entrar escribiendo la dirección, que obliga a mantener un segundo tipo de conexión; la aventura con alguien.

**D279. Manda el anfitrión.** Juega la partida como en local, con los personajes de todos, los NPC, el balón, las bombas, el reloj y los puntos. Los
invitados le mandan lo que pulsan y dibujan lo que él les cuenta.
- Porqué: hay una sola física, así que todos ven lo mismo y no hay jugadas discutidas. Además las reglas de hoy valen casi sin tocarlas.
- A cambio, el invitado nota a su personaje con un poco de retraso.
- Descartado: que cada ordenador mueva a los suyos. No hay retraso al andar, pero dos personas pueden ver cosas distintas de la misma patada.

**D280. Las partidas de la red salen solas en una lista, y también se puede escribir la dirección**, que el anfitrión tiene a la vista en su pantalla.
- Porqué: con la lista se entra pulsando un botón, también con mando. La dirección es para las redes que no dejan buscar.
- Descartado: solo la lista, que en esas redes no deja entrar; solo la dirección, que con mando es incómoda.

**D281. En LAN caben hasta seis personas entre todos los ordenadores, de una a cuatro en cada uno, y seis personajes en total.** Amplía la D256; en local
siguen siendo cuatro.
- Porqué: el tope de personajes es por lo que cabe en el campo, y ese no cambia. Así pueden jugar tres en un ordenador y dos en otro.
- Descartado: cuatro en total, que obliga a que dos sean NPC; una persona por ordenador, que no deja juntar a los del sofá con los de otra habitación.

**D282. Elige el anfitrión: el juego, los minutos, los NPC, cuándo se empieza y qué se hace al acabar.** Los invitados ven la misma pantalla de preparación
en directo y solo tocan lo suyo: unirse con su botón (D257), ponerse nombre, cambiar de equipo o salir.
- Porqué: nadie pisa lo que ha elegido otro.
- Descartado: que cada ordenador diga que está listo, un paso más en cada partida; que cualquiera pueda cambiarlo todo.

**D283. Si el anfitrión abre el menú, la partida se para para todos. A los invitados se les abre sin parar nada**, y mientras lo tienen abierto sus
personajes se quedan quietos.
- Porqué: lo eligió el usuario.
- También se para si se desconecta el mando de alguien del ordenador anfitrión, porque no puede seguir. Si es el de un invitado, solo se abre su menú.
- Cambiar de ventana no para nada en ningún ordenador, y el del anfitrión sigue a 60 fotogramas por segundo, sin bajar a 10 (D269). Así un aviso del
  sistema no para a los demás, y se puede probar con dos ventanas en un solo Mac.
- Descartado: que la partida no se pare nunca; que la pueda parar cualquiera.

**D284. Si un invitado se va o se corta su conexión, a sus personajes los lleva un NPC, y puede volver antes del final.** El personaje conserva su
nombre, su equipo, sus puntos y sus vidas, y a los demás se les avisa.
- Porqué: nadie se queda con uno menos, y un corte de la wifi no deja a nadie sin partida.
- Al volver, cada persona pulsa su botón y recupera a uno de los personajes de su ordenador. Hasta entonces lo sigue llevando el NPC.
- Con la partida empezada solo entra quien ya estaba y se fue. Los demás la ven en la lista como empezada y esperan a la siguiente.
- Si se va el anfitrión, se acaba para todos, porque la lleva su ordenador. A los invitados se les dice y vuelven a la lista.
- Descartado: que el personaje desaparezca; que cualquiera entre a media partida en el sitio de un NPC.

**D285. Con una sola persona en un ordenador, se elige en la preparación si la cámara encuadra a todos o sigue a su personaje.** Si hay varias, encuadra
siempre a todos, como en local (D265).
- Porqué: lo pidió el usuario. Cada uno tiene su pantalla, así que puede verse más de cerca sin molestar a nadie.
- Lo elige cada ordenador para sí, no el anfitrión, y no se cambia durante la partida.
- Con la que sigue al suyo, unas flechas en el borde, con el color y la forma de cada uno (D259), dicen hacia dónde están los demás y el balón. Sin
  ellas no se sabría por dónde anda el balón.
- Quien se queda sin vidas en la lluvia pasa a la que encuadra a todos: ya no tiene a quién seguir, y así ve cómo acaba.
- Descartado: cambiarla en plena partida con las teclas de acercar y alejar; dejar el borde sin nada; que quien se queda fuera siga a otro.

**D286. Solo se juntan juegos de la misma versión**, la de `config/version`. Las demás partidas salen en la lista en gris, con su versión.
- Porqué: entre versiones cambian las reglas y lo que se mandan los ordenadores, y el fallo sería raro y a media partida. En gris se entiende qué pasa.
- Si se entra escribiendo la dirección, se dice qué versión tiene cada uno.

**D287. No hay contraseña: entra cualquiera de la red, y el anfitrión puede quitar a quien quiera.**
- Porqué: es la red de casa, y una contraseña es algo más que escribir con el mando.

**D288. El juego se manda los retratos él mismo, sin los nodos de Godot para copiar propiedades.** El invitado usa las mismas escenas, sin reglas, y las
mueve como marionetas.
- Porqué: la red queda en unas pocas piezas aparte, y el personaje, la patada y las bombas, que son también los de la aventura, no saben que existe.
- Descartado: `MultiplayerSynchronizer` y `MultiplayerSpawner`. Es menos código propio, pero reparte la red por esas escenas y no suaviza el movimiento.

### Qué viaja

| | De quién a quién | Cuándo | Si se pierde |
|---|---|---|---|
| Lo que se pulsa: rumbo, correr y patadas de cada personaje | Invitado a anfitrión | 60 veces por segundo | Vale el siguiente. Las patadas van numeradas, así que ninguna se queda sin dar |
| Retrato: cómo está todo en ese instante | Anfitrión a invitados | 60 veces por segundo | Vale el siguiente |
| Sucesos: patadas que dan, goles, explosiones, avisos | Anfitrión a invitados | Cuando pasan | Se repite hasta que llega |
| Sala: quién está, lo elegido y los nombres | En los dos sentidos | Cuando cambia | Se repite hasta que llega |

- **El retrato lo lleva todo**: sitio, giro, animación, hacia dónde apunta, aguante y vidas de cada personaje, el balón o las bombas, el reloj, los puntos y si está
  parada. Por eso quien vuelve (D284) queda al día con el siguiente, sin nada aparte.
- **Los sucesos son lo que suena o se nota una vez.** El invitado repite la misma señal en su marioneta, y suena y vibra lo de siempre. Cada mando vibra
  en el ordenador donde está (D277), porque ahí el personaje tiene su `ManejoDePersona`.

### Clases

Lo que no sale aquí sigue como en [Minijuegos en local](#minijuegos-en-local).

```mermaid
classDiagram
    class Conexion {
        <<Node>>
        entra(ordenador)
        se_va(ordenador)
        perdida(motivo)
        +crear()
        +entrar(direccion)
        +cerrar()
    }
    class Buscador {
        <<Node>>
        encontradas(partidas)
        +anunciar(sala)
        +buscar()
    }
    class Sala {
        <<RefCounted>>
        +llega(ordenador, pase) bool
        +se_va(ordenador)
        +vuelve(ordenador, aparato) Participante
    }
    class Partida {
        <<RefCounted>>
    }
    class Participante {
        <<RefCounted>>
        +nombre, bando
        +ordenador
    }
    class Retrato {
        <<RefCounted>>
        +a_bytes() PackedByteArray
        +de_bytes(bytes) Retrato
    }
    class Emisor {
        <<Node>>
        solo en el anfitrión
    }
    class Espejo {
        <<Node>>
        solo en los invitados
    }
    class Encuentro {
        <<Node>>
    }
    class Manejo {
        <<RefCounted>>
    }
    class ManejoDictado {
        +hacia
        +corre
    }
    class ManejoDePersona
    class Cerebro {
        <<RefCounted>>
    }
    Sala *-- Partida
    Partida *-- Participante
    Conexion --> Sala : quién llega y quién se va
    Buscador --> Sala : la anuncia
    Emisor --> Encuentro : lo retrata y oye sus señales
    Emisor --> Retrato : saca
    Emisor --> Conexion : envía
    Emisor --> ManejoDictado : apunta lo que pulsan los invitados
    Espejo --> Conexion : recibe
    Espejo --> Retrato : coloca con él a las marionetas
    Espejo --> ManejoDePersona : lee lo que pulsan aquí
    Cerebro --> ManejoDictado : apunta lo que quiere
    Manejo <|-- ManejoDictado
    Manejo <|-- ManejoDePersona
```

- **`Conexion` es lo único que sabe de la red de Godot.** Usa ENet. `Buscador` va aparte porque busca de otra forma, preguntando a toda la red por UDP.
- **`ManejoDictado` es el `ManejoDeNpc` de hoy con otro nombre.** Hace lo que le dicta alguien: un `Cerebro` o una persona de otro ordenador. Cuando un
  invitado se va o vuelve, solo cambia quién escribe en él, y el personaje no se entera.
- `Sala` son reglas, sin nodos: quién está en cada ordenador, cuántos caben y a quién le toca volver. Al entrar da a cada ordenador un **pase**, que el
  invitado guarda en su disco. Quien vuelve lo enseña, aunque haya cerrado el juego, y así se sabe cuáles eran sus personajes.
- `Participante` pasa a saber en qué ordenador está. Su `Aparato` solo existe allí.
- `Emisor` y `Espejo` son las dos mitades de lo mismo. En local no hay ninguno de los dos, y `Encuentro` no nota la diferencia.

### Una patada desde otro ordenador

```mermaid
sequenceDiagram
    actor Y as Ylenia
    participant E as Espejo (invitado)
    participant M as Emisor (anfitrión)
    participant D as ManejoDictado
    participant J as Encuentro y su juego
    Y->>E: anda y patea
    E->>M: rumbo, corre y patada número 7
    M->>D: apunta el rumbo
    M->>J: es nueva, así que su personaje patea
    J->>J: la física de siempre, y da al balón
    J-->>M: señal de que ha acertado
    M-->>E: suceso, la patada de Ylenia ha dado
    M-->>E: retrato, dónde está todo
    E->>E: coloca las marionetas y repite la señal
    E-->>Y: lo ve, lo oye y le vibra el mando
```

### Se corta la wifi y vuelve

```mermaid
sequenceDiagram
    participant I as Ordenador de Ylenia
    participant C as Conexion (anfitrión)
    participant S as Sala
    participant P as Personaje de Ylenia
    I->>C: entra en la preparación
    C->>S: llega
    S-->>I: su pase
    Note over I,P: empieza la partida
    I--xC: se corta
    C->>S: se va
    S->>P: lo lleva un Cerebro
    Note over P: mismo nombre, puntos y vidas
    I->>C: entra con su pase
    C->>S: llega
    S-->>I: el siguiente retrato, y ya está al día
    I->>S: Ylenia pulsa su botón
    S->>P: lo vuelve a llevar ella
```

### Qué tener en cuenta al implementarlo

- **El invitado dibuja con un poco de retraso a propósito**, unos tres retratos (50 ms), para que un tirón de la wifi no se note. Es provisional y va en
  un recurso de `configuracion/`.
- **macOS pide permiso para usar la red local**, desde la versión 15, la primera vez que se busca o se entra. Hay que poner el motivo en la exportación
  (`NSLocalNetworkUsageDescription`). El juego no puede saber si se lo han negado, así que si no encuentra nada tiene que decir dónde se mira. Como
  no va firmado con un certificado de Apple, puede volver a pedirlo con cada versión. En Windows, el cortafuegos también puede preguntar al crear.
- **ENet tarda varios segundos en dar por perdida una conexión.** Hay que bajarlo para que el NPC entre pronto.
- **La congelación de los castañazos (`Castanazo`) no se repite en el invitado**: los retratos ya le llegan parados, y se pararía dos veces.
- `Participante.es_persona()` mira hoy si tiene aparato, y quien juega desde otro ordenador no lo tiene en el anfitrión.
- `Menu` para siempre el juego al abrirse, y en un invitado no debe.

### Por decidir

- Si el retraso se nota demasiado por wifi. Hay que probarlo con dos ordenadores antes de hacer el resto.

## Lo que gasta el juego

Intención: [0058](intenciones/0058-que-no-caliente-el-ordenador.md). Estado: hecho.

La gráfica iba siempre al 100 %, también en el menú. Medido en un M3 Pro, con su pantalla de 3024 × 1964 a 120 Hz:

| | Antes | Ahora |
|---|---|---|
| Pueblo, en ventana | 93 fotogramas por segundo, 100 % | 60, 41 % |
| Pueblo, a pantalla completa | 28, 100 % | 60, 79 % |
| Fútbol, en ventana | 120, 100 % | 60, 40 % |
| Fútbol, a pantalla completa | 38, 100 % | 60, 76 % |

**D269. El juego dibuja como mucho 60 fotogramas por segundo, y 10 cuando no es la ventana de delante**, también en la web.
- Porqué: sin tope intentaba llegar a los 120 de la pantalla, y la gráfica no descansaba nunca. Es un juego tranquilo y no los necesita. De fondo
  está en pausa, así que dibujaba la misma imagen todo el rato.
- El tope está en `run/max_fps`, en `project.godot`; el de fondo, en `Grafica`, siempre cargado.

**D270. La sombra de la luna usa una textura de 4096 y el filtro 3, con la luna a 0,8 grados, y los bordes del 3D se suavizan ×2.** Antes, 8192,
filtro 4, 1,2 grados y ×4.
- Porqué: solo la sombra era hasta la mitad del trabajo. Comparando las imágenes no se aprecia la diferencia.
- Los grados son lo ancha que es la penumbra, que hace más suave el borde cuanto más lejos está lo que da la sombra. Con 1,2 y un filtro más bajo que
  el 4, la sombra del personaje salía punteada.
- Descartado: quitar la penumbra, que ahorraba 1 ms más pero dejaba duro el borde de las sombras en el bosque; dos pasadas en vez de cuatro, que
  casi no ahorra; quitar hierba, que se nota.

**D271. El 3D se dibuja con 1440 filas de píxeles como mucho y se estira hasta llenar la pantalla.** La interfaz va siempre a la resolución de la pantalla.
- Porqué: una pantalla Retina completa tiene casi seis millones de píxeles, tan pequeños que no se nota.
- En ventanas y pantallas de hasta 1440 filas no cambia nada. Lo hace `Grafica`.

**D272. No se dibuja lo que no se ve con lo que ya hace Godot, sin añadir más culling.** Medido en el bosque, a pantalla completa, de unos 14 ms:

| | Cómo está | Lo que daría más |
|---|---|---|
| Fuera de la cámara (frustum) | Activo; la hierba va por trozos para eso | — |
| Caras de atrás (backface) | Activo, menos en hojas, hierba y telas | 0,3 ms en las hojas, y las copas se ven con huecos |
| Menos detalle de lejos (LOD) | Activo en todas las mallas | 0,1 a 0,2 ms bajando el listón |
| Tapado por otra cosa (occlusion) | No | Como mucho 1 ms: es lo que cuestan todas las hojas juntas |

- Porqué: el tiempo se va en pintar píxeles (luces, sombras y suavizado), no en el número de triángulos. Dibujar cada brizna con un triángulo en vez
  de cinco no ahorra nada.
- El resplandor se agranda con el filtro sencillo (`glow/upscale_mode`): 0,3 ms menos y la misma imagen.
- Descartado: el filtro más bajo en las sombras de los farolillos, que ahorraba 0,9 ms pero se ve el punteado.

## Compilar para Windows, Mac y web

Los tres ajustes de exportación están en `export_presets.cfg`, y lo compilado va a `compilaciones/`, que no se sube al repositorio.

**D108. En la web se busca que el juego se vea como en Windows y Mac, sin tocar cómo se ve en ellos.** El navegador obliga a usar otro renderizador,
Compatibility, que trata los colores y las luces de otra forma. Los shaders calculan siempre en lineal y convierten al salir con `a_salida`, en
`shaders/luz.gdshaderinc`, que fuera de la web no hace nada. `LucesEnWeb`, siempre cargado, baja al 35 % las luces con sombra.
- Porqué: sin eso el personaje salía casi negro y la hierba, azulada. El 35 % sale de comparar las dos imágenes.
- Un shader 3D nuevo que use los colores de vértice tiene que pasar por `a_salida`.
- Descartado: quitar las sombras, que lo iguala mejor pero deja el juego plano; pasar todo el juego a Compatibility.

**D177. El icono del juego es un castañito delante de la luna.** Intención: [0038](intenciones/0038-caratula-con-un-castanito.md).
- Porqué: lo pidió el usuario, en lugar de la casa provisional del principio.
- Es el modelo del juego y no un dibujo aparte. `fuentes/icono/icono.gd` lo coloca, lo ilumina y guarda `icon.png`.

**D109. En la web, la sombra de la luna se dibuja en una sola pasada.** En un M3 Pro va entre 30 y 70 fotogramas por segundo.
- Porqué: las sombras eran más de dos tercios de lo que se dibuja, y con cuatro pasadas iba a 20.
- Descartado: las sombras del farol en dos pasadas, porque Compatibility no las tiene y apaga la luz.

**D110. Cuando cambia la versión del juego, GitHub la compila y la publica como release.** La versión es semver y está solo en `config/version` de
`project.godot`; las tres compilaciones la toman de ahí. Si llega a `main` una que aún no tiene release, `.github/workflows/compilar.yml` publica
`vX.Y.Z` con un zip de cada una, que también quedan en los artifacts. Los demás push solo guardan el histórico y no compilan nada.
- Porqué: lo pidió el usuario, para subir commits cuando quiera sin llenar GitHub de compilaciones y releases.
- La descripción de la release es su changelog, `versiones/X.Y.Z.md`, uno por versión. `.claude/hooks/subir-version.sh` lo mete en el commit de la
  versión, y sin él no se sube ni se compila. Lo pidió el usuario.
- Descartado: sacar las notas de los títulos de los commits, porque los hay de paso; escribirlas en el commit de la versión.
- Descartado: una release en cada push, que es como empezó.

**D111. Antes de cada push, Claude tiene que saber si sale una versión nueva o solo se guarda el histórico.** El hook `.claude/hooks/revisar-push.py`
para cualquier `git push` que no lo diga con `SUBIDA=historial` o `SUBIDA=version` delante, y comprueba que la versión lo confirme. Si el usuario no
lo ha dicho, Claude se lo pregunta.
- Porqué: lo pidió el usuario, en lugar del gancho de git `pre-push`, que obligaba a cambiar la versión siempre.
- Solo vigila a Claude. En un push a mano desde la terminal manda la versión: si ha cambiado, hay release.
