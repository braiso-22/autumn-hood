# Normas para escribir el documento de diseño

Resumen de lo que recomiendan varias guías sobre el documento de diseño de un videojuego, o GDD (*game design document*). No hay un
estándar oficial: cada estudio usa el suyo. Aquí está lo que más se repite, ajustado a un proyecto pequeño. Los números entre corchetes
son las [fuentes](#fuentes) del final.

La plantilla para rellenar está en [plantilla.md](plantilla.md).

## Lo esencial

1. Empieza por una página que explique el juego entero. Amplía solo lo que lo necesite.
2. Escribe primero qué debe sentir quien juega, y después las mecánicas.
3. Elige unos tres pilares y mide con ellos cada idea nueva.
4. Escribe también lo que el juego **no** va a tener.
5. Cambia el documento cuando cambie el juego. Si está desactualizado, nadie se fía de él.

## Para qué sirve

- **Para decidir.** Escribir una idea obliga a entenderla y saca a la luz lo que falta por pensar [5].
- **Para no perder el rumbo.** Cuando aparece una idea nueva, el documento dice si encaja.
- **Para recordar.** Guarda lo que se descartó y por qué, y así no se vuelve a discutir [1].

No es un contrato: si al probar el juego aparece algo mejor, se cambia el documento [4][6]. Tampoco es un anuncio, así que sobra el tono de
venta [4].

## Qué debe contener

| Parte | Pregunta que responde | Cuándo se escribe |
|---|---|---|
| Resumen en una página | ¿Qué juego es? | Lo primero |
| Pilares | ¿Qué debe sentir quien juega? | Lo primero |
| Bucle de juego | ¿Qué se hace una y otra vez, y por qué apetece seguir? | Lo primero |
| Alcance | ¿Qué entra, qué no y cuándo está terminado? | Lo primero |
| Mecánicas | ¿Qué se puede hacer y qué responde el juego? | Antes de hacer cada una |
| Mundo, historia y personajes | ¿Dónde ocurre, a quién y qué se descubre? | Poco a poco |
| Arte, sonido e interfaz | ¿Cómo se ve, se oye y se maneja? | Poco a poco |
| Hitos | ¿Cuál es la siguiente versión que se puede jugar? | Al cerrar el alcance |

## Cómo escribirlo

### El resumen

- Describe el juego en una frase centrada en lo que **hace** quien juega [6].
- Si lo esencial no cabe en una página, lo más probable es que el juego sea demasiado grande [6].
- Nombrar otros juegos ayuda, pero di qué tomas de cada uno. «Como Animal Crossing» no basta por sí solo [4].

### Los pilares

- Alrededor de tres [9]; otras guías admiten hasta cinco [8].
- Cada uno es una frase corta, en positivo, que funciona como una regla [9].
- Hablan de **sensaciones**, no de funciones [9].
- Se usan preguntando por cada idea: ¿ayuda, da igual o perjudica? [9]

| Mal pilar | Por qué falla | Mejor |
|---|---|---|
| «Hay pesca y recolección» | Es una lista de funciones | «Siempre hay algo tranquilo que hacer» |
| «Gráficos bonitos» | Vale para cualquier juego | «Cada rincón parece una ilustración de otoño» |

Los ejemplos son inventados para explicar la norma, no propuestas para Autumn Hood.

### Las mecánicas

- Explica **para qué** está cada una, no solo qué hace. Quien la construya necesita saber qué sensación se busca [1].
- Sé concreto y pon ejemplos. Una frase vaga la entiende cada uno a su manera [1].
- Separa lo que hace el juego de cómo se programa [2].
- Lo que cueste explicar con palabras, dibújalo o haz un prototipo [1].

### El alcance

- Reparte las ideas en cuatro grupos: **imprescindible**, **importante**, **si da tiempo** y **no entra** [1][6].
- El error más común es sumar «una cosa más, por si acaso». Antes de añadirla, pregunta qué pasaría si faltase [6].
- Define qué significa «terminado» con una lista que se pueda comprobar [6].
- Desconfía de los calendarios optimistas [4]. Es mejor avanzar por versiones que ya se puedan jugar.

### El formato

- Títulos claros, frases cortas, listas y tablas en vez de bloques de texto [1].
- Diagramas para lo que tenga pasos o relaciones [5][7].
- Enlaza en vez de repetir. Lo que se escribe en dos sitios acaba contradiciéndose.
- Marca lo que no está decidido como `Por decidir`. Un hueco a la vista es mejor que uno inventado.

## Cómo mantenerlo

- Una sola versión vigente, y una persona con la última palabra [1].
- Cuando cambie el juego, el documento cambia a la vez.
- Una idea descartada no se borra: pasa a «no entra», con su motivo [1].
- Si una sección crece demasiado, se lleva a su propio archivo y se deja un enlace [7].

## Si el juego quiere ser acogedor

Un informe de Project Horseshoe, un grupo de trabajo de diseñadores, propone tres bases [10]:

- **Seguridad**: no hay peligro ni castigo, y participar es voluntario.
- **Abundancia**: lo básico está cubierto y nada aprieta.
- **Suavidad**: ritmo lento, luz cálida, sonidos continuos y tranquilos.

Lo que rompe esa sensación [10]:

- Peligro, prisas o estímulos muy intensos.
- Tareas obligatorias que castigan si se dejan.
- Avisos que interrumpen.
- Premios que acaban importando más que la propia actividad.

El contraste ayuda: la lluvia en la ventana hace más acogedora la casa, siempre que no entre [10]. Es una referencia, no una obligación: un juego
puede salirse de aquí a propósito, pero conviene decidirlo y escribirlo.

## Cómo encaja en este proyecto

Esta parte no sale de las fuentes; es la propuesta para que cada cosa esté en un solo sitio.

| Documento | Qué guarda |
|---|---|
| El GDD | Qué juego es, qué debe hacer sentir y qué entra |
| [`DESIGN.md`](../DESIGN.md) | Cómo funciona cada parte: decisiones numeradas, clases y secuencias |
| [`intenciones/`](../intenciones/) | Lo que se va pidiendo, con su estado |
| `configuracion/` | Los números que se ajustan al probar |

## Fuentes

1. Tzvi Freeman, [Creating a Great Design Document](https://gamedeveloper.com/design/creating-a-great-design-document), 1997.
2. Tim Ryan, [The Anatomy of a Design Document, Part 2](https://gamedeveloper.com/design/the-anatomy-of-a-design-document-part-2-documentation-guidelines-for-the-functional-and-technical-specifications),
   1999.
3. Danielle Riendeau, [How To: Write a Game Design Document](https://gamedeveloper.com/design/how-to-write-a-game-design-document), 2023.
   Leída en parte; la lista de partes de la tabla se apoya en ella y en [4], [6] y [7].
4. Jason Bakker, [A GDD Template for the Indie Developer](https://gamedeveloper.com/design/a-gdd-template-for-the-indie-developer), 2009.
5. Stone Librande, [One-Page Designs](https://www.slideshare.net/slideshow/one-pagedesigns/13460886), charla de GDC 2010. Diapositivas leídas en parte.
6. Unity, [One-page design document](https://unity.com/blog/one-page-game-design-document), 2026.
7. Nuclino, [Game Design Document Template](https://www.nuclino.com/articles/game-design-document-template), 2026. Es una empresa que vende una
   herramienta para documentos.
8. Max Pears, [Design Pillars: The Core of Your Game](https://gamedeveloper.com/design/design-pillars-the-core-of-your-game), 2017.
9. Raspberry Pi News, [How pillars and triangles can focus your game design](https://www.raspberrypi.com/news/how-pillars-and-triangles-can-focus-your-game-design/),
   2021. Extracto de la revista Wireframe.
10. Project Horseshoe, [Coziness in Games](https://projecthorseshoe.com/reports/featured/ph17r3.htm), 2017. Leído en parte.
