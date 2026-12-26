class_name AjustesMastil
extends Resource
## Cómo se dobla al patearlo lo que va en un palo clavado en el suelo.

@export_group("Balanceo")
## Lo que se dobla la punta con cada patada.
@export_range(0.0, 45.0, 0.5, "radians_as_degrees") var doblez_flojo := deg_to_rad(5.0)
@export_range(0.0, 45.0, 0.5, "radians_as_degrees") var doblez_fuerte := deg_to_rad(16.0)
## Lo rápido que va y viene.
@export_range(1.0, 60.0, 0.5) var temblor := 16.0
## Lo pronto que se calma.
@export_range(0.5, 20.0, 0.1) var calma := 3.0
@export_group("Torcido")
## Lo que se queda torcido, o se endereza, con cada castañazo.
@export_range(0.0, 45.0, 0.5, "radians_as_degrees") var queda := deg_to_rad(9.0)
## Lo más torcido que se queda.
@export_range(0.0, 60.0, 0.5, "radians_as_degrees") var tope := deg_to_rad(18.0)
