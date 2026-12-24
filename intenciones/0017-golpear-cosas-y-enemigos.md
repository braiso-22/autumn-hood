# Golpear cosas y enemigos

- Estado: en curso
- Fecha: 2026-12-23

## Qué se pidió

> Pegarle a cosas por el suelo y que suene un castañazo y quiero que haya enemigos que se puedan matar

> quiero que en claro haya una pelota hecha de tela como cosida a mano y a eso le puedas dar el castañazo

> con los pies una patada

> solo te empujan y te hacen un pequeño stun

> para las nuevas acciones quiero usar JKLÑ y la patada usa la J

> suena muy a hojalata [...] quiero que suene más a mezclar el primero con una claqueta de cine

> me gusta el 1 pero la claqueta tiene que sonar más como en catedral con eco y amplificada

> quiero iglesia pero con eco más corto

> sigue sin gustarme usa este vídeo https://youtu.be/fSk5oYFsQ3Q el segundo sonido

> me gusta más el de puñetazo y quiero que solo suene cuando le damos rápido a la pelota corriendo, si le damos andando o despacio quiero que
> suene más el de chasquido pero más flojito igual 6 dB menos

> la patada fuerte sí, quita el sonido de la patada no fuerte del todo y el sonido de pasos quiero que se lo pongas también a la pelota [...]
> quiero que la pelota rebote un poquito más alto y que si me pongo de frente a una pared y el jugador pararía el rebote, que entonces se
> vaya para un lado en vez de quedarse quieta

> la pelota no sé si hiciste ya que rebote un poquito más alto

> quiero que cuando se da una patada normal sin ir rápido suene el sonido de la pelota y que la pelota salte un poquito más pero llegue
> menos lejos

> [el bicho, al morir] solo desaparece deshaciéndose en hojas y al rato aparece otro pero no suelta cosas

> sí, me gusta cómo se comportan pero no me gusta el modelo, vamos a pararnos a modelarlo y dejamos Godot un rato

> me gusta más el rinoceronte pero quiero que sea redondo, el cuerpo va a ser una esfera y las alas le cubren el resto del cuerpo, es como un
> cuarto de circunferencia que le cubre el cuerpo y la cara como una máscara plana que le tapa la esfera y esa máscara tiene el cuerno,
> colores parecidos a ese y las patas por debajo del cuerpo en vez de a los lados

> las alas que lleguen hasta el suelo, como un manto, no alas funcionales y que la máscara sea un poco como media esfera en vez de plana o
> igual un poco menos de media esfera

> no me gustó, baja el cuerpo más al suelo que la esfera casi toque y el manto que por los lados sí se vean un poco los pies, no tan a ras de
> suelo [...] y que el manto no le cubra por delante del cuerpo, la parte de la máscara no tiene que estar tapada

> [con un dibujo, guardado en `fuentes/escarabajo/referencia.png`] toma esto de referencia para el cuerpo y alas, la cara como ya está

> sin pinchos, y la máscara como un pentágono con lados redondeados con la punta para abajo en vez de base circular

> haz más ancha la máscara e igual de alta [...] las patas le están saliendo de las alas, o haces un poco más corta la ala para que no toque
> la pata o mueves la pata [...] las patas un poco más estilizadas, dan miedo, son muy realistas

> haz que se dispersen menos las hojas, que sea un plof pequeño

> el combate me gustaría que los escarabajos necesiten 2 golpes duros y que solo se pueda dar el golpe final con uno duro

> combate bien pero que salgan más rápido bichos aunque estén cerca del jugador

> Además quiero que para la patada use la pierna que tenía más atrás cuando estaba caminando, no siempre la derecha, que si no es muy repetitivo.

> Quiero que los escarabajos hagan igual que el jugador, ruido al caminar, hierba o tierra.

> Quiero que cuando los escarabajos se sacuden suene como unas maracas o un sonajero o algo así.

> Si me golpea un escarabajo hay veces que me golpea uno justo después y no me afecta, eso no me gusta, quiero que sí me puedan dar 2 seguidos.

> quiero que cambies un poco el confeti de morir de los escarabajos para que sea algo más marrón y tenga como partes del escarabajo random
> como un cuerno o una pata o un ala, pero a tamaño más pequeño

> quiero que mientras le dé patadas a los escarabajos tumbados se alargue el tiempo que se quedan tumbados

> quiero que con el golpe final en vez de empujarlos y luego explotar exploten ya en el sitio y lo atraviese

> quiero que además el golpe parry cuente para los golpes de muerte, es decir si hacen falta 2 golpes pues el parry cuenta como uno

> si el escarabajo está bocarriba, aunque sea por golpearse con un árbol o piedra, se pueda matar de un golpe fuerte

> Quiero que la hermana se llame Norma y los escarabajos se llamen castañitos.

> para la 0.2.1 vi que si haces 2 parrys uno después del otro al segundo el castañito muere, eso no me gusta ya había dejado como intención que el
> castañito solo muere con golpes fuertes

## Notas

- Salió al rellenar el GDD (0016), como una de las actividades principales del juego.
- El golpe tiene que sonar fuerte: el «castañazo» es parte de la gracia.
- Decidido por el usuario: los enemigos son bichos del bosque, sin relación con la historia. La casita y el claro son siempre seguros. Empujan
  y aturden un momento, pero no pueden vencer al personaje: no hay vida ni derrota.
- Se golpea con una patada. Lo primero es la pelota de tela, en el claro; los bichos se prueban en la escena aparte (0019).
- Patada y pelota diseñadas el 2026-12-23 en `DESIGN.md` (D23 a D36), implementadas y aprobadas por el usuario ese mismo
  día. Los bichos se diseñan aparte.
- El primer bicho es un escarabajo gordo que avisa y embiste. Diseño aprobado por el usuario en `DESIGN.md` (D37 a D49).
  Su comportamiento está aprobado por el usuario. El primer modelo no gustó; el segundo se aprobó en bocetos (D61) y ya está en el juego. El
  combate y las guaridas están hechos y aprobados por el usuario. Mide un poquito más que la pelota.
- Por decidir: qué más se puede golpear.
- El 2026-12-24, por petición del usuario: el castañazo suena cada vez con un tono, entre el original y 5 semitonos más agudo, y la patada sale con la
  pierna que va más atrás (D62).
- El 2026-12-24 los escarabajos suenan al andar, a hierba o a tierra, con los pasos del personaje (D64).
- El 2026-12-24 los escarabajos suenan a maraca mientras se sacuden para avisar, con un golpe más fuerte y un
  pasito atrás justo antes de embestir (D65).
- El 2026-12-24 se quitó la protección de después de caer: cada golpe derriba, aunque ya se esté en el suelo (D43).
- El 2026-12-24 las hojas que suelta el escarabajo al morir son marrones y llevan trocitos suyos: cuernos, patas y alas (D66). Aprobado por
  el usuario.
- El 2026-12-24, panza arriba, cada patada vuelve a empezar la cuenta de lo que tarda en levantarse (D39). Aprobado por el usuario.
- El 2026-12-24 el golpe final deshace al escarabajo en el sitio y el personaje lo atraviesa sin frenarse (D67). Aprobado por el usuario.
- El 2026-12-24 el parry, la patada en plena embestida, cuenta como un castañazo aunque sea floja (D41). Aprobado por el usuario.
- El 2026-12-24, panza arriba, un solo castañazo lo mata, también si se ha volcado al estamparse (D40). Aprobado por el usuario.
- El 2026-12-24 los escarabajos pasan a llamarse castañitos (D68). Los archivos siguen llamándose `escarabajo`.
- El 2026-12-24, para la 0.2.1: el parry sigue contando como uno de los dos golpes, pero solo remata si la patada es fuerte (D41).
