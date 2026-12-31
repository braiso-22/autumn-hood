# Hablar con los vecinos, escribiendo o por voz

- Estado: en curso
- Fecha: 2026-12-29

## Qué se pidió

> IA claude igual para generar muchas conversaciones posibles y luego algo tipo JEV para que los jugadores puedan hablar y en base a lo que dicen que el
> NPC diga una de las respuestas, eso debería ser barato

> JEV ai es un modelo clasificador super barato busca en internet si necesitas mas info, lo hay en openrouter y tengo cuenta creada

> quiero que algo tipo whisper pase audio del micro a texto, así con mando también se puede

> UN whisper small que se pueda activar por los ajustes o la primera vez que vas a hablar con un aldeano que haya una opción de microfono como en claude y
> que si le das te salga un popup preguntando si quieres descargarlo que serán sobre 190MB

> No me gusta querría poner el e5 y mas respuestas para que puedas hablar de su vida y cosas así pero por ahora me sirve, contina

## Notas

- Las respuestas se escriben antes, con ayuda de Claude, y van como texto en el juego. Al jugar no se genera nada: solo se elige una.
- Para los vecinos del pueblo (0065).
- Decidido por el usuario el 2026-12-29: un modelo local, `multilingual-e5-small`, en vez de Jev, tras probarlo con frases en español.
- Voz: Whisper `small` como descarga aparte, decidido por el usuario el 2026-12-29 tras ver la prueba (D300 y D301).
- Diseñándose en `DESIGN.md` (D297 a D301). Por decidir: qué pasa cuando duda o no hay micrófono, y probarlo todo en Godot.
- El 2026-12-30 el usuario decidió cambiar e5 por un método propio, sin descargas y que funciona en la web (D346).
- Hecho ese día con Clotilde, escribiendo y con el mando (D346 a D348), y ampliado a los cinco vecinos, con unas 30 respuestas cada uno, algunas sobre su vida.
- El usuario probó a Clotilde ese día: le sirve por ahora, pero quiere e5 y muchas más respuestas. Pendiente, igual que la voz. NobodyWho no funciona en la web.
