class_name AjustesCharla
extends Resource
## Cuándo se da por entendido lo que se escribe a un vecino. Los parecidos van de 0, nada, a 1, igual que uno de los ejemplos.

## Con menos que esto, no se parece a nada.
@export_range(0.0, 1.0, 0.01) var parecido_minimo := 0.34
## Con menos que esto, se pregunta antes de contestar, aunque solo haya una.
@export_range(0.0, 1.0, 0.01) var parecido_claro := 0.42
## Con esto o más, no hay duda aunque otra se le acerque.
@export_range(0.0, 1.0, 0.01) var parecido_seguro := 0.7
## Lo que tiene que sacar la primera a la segunda para no dudar.
@export_range(0.0, 1.0, 0.01) var ventaja := 0.06
## Las que se ofrecen como mucho cuando se duda.
@export_range(2, 5) var opciones := 3
## Las que se proponen a quien no escribe.
@export_range(1, 6) var sugerencias := 4
