; --- Parte 4: problema de prueba basado en el caso 2.2 ---
; El lander general comienza en waypoint2, que no es adecuado para operar.
; Solo waypoint1 es adecuado (suitable_lander_site), por lo que rover0 y rover1
; deben encontrarse en waypoint2, remolcar juntos al lander hasta waypoint1
(define (problem roverprob25262) (:domain Rover-battery)
(:objects
	general - Lander
	colour high_res low_res - Mode
	rover0 - Rover
	rover0store - Store
	waypoint0 waypoint1 waypoint2 waypoint3 - Waypoint
	camera0 - Camera
	objective0 objective1 - Objective
    b0 b1 b2 b3 b4 b5 - Blevel
    bat0 - Battery
	; --- Parte 2.2: objetos nuevos (rover0 no se modifica) ---
	rover1 - Rover
	camera1 - Camera
	bat1 - Battery
	)
(:init
	(visible waypoint1 waypoint0)
	(visible waypoint0 waypoint1)
	(visible waypoint2 waypoint0)
	(visible waypoint0 waypoint2)
	(visible waypoint2 waypoint1)
	(visible waypoint1 waypoint2)
	(visible waypoint3 waypoint0)
	(visible waypoint0 waypoint3)
	(visible waypoint3 waypoint1)
	(visible waypoint1 waypoint3)
	(visible waypoint3 waypoint2)
	(visible waypoint2 waypoint3)
	(at_soil_sample waypoint0)
	(at_rock_sample waypoint1)
	(at_soil_sample waypoint2)
	(at_rock_sample waypoint2)
	(at_soil_sample waypoint3)
	(at_rock_sample waypoint3)
	(at_lander general waypoint2)
	(suitable_lander_site waypoint1)
	(channel_free general)
	(at rover0 waypoint1)
	(available rover0)
	(store_of rover0store rover0)
	(empty rover0store)
	(equipped_for_soil_analysis rover0)
	(equipped_for_rock_analysis rover0)
	(equipped_for_imaging rover0)
	(can_traverse rover0 waypoint3 waypoint0)
	(can_traverse rover0 waypoint0 waypoint3)
	(can_traverse rover0 waypoint3 waypoint1)
	(can_traverse rover0 waypoint1 waypoint3)
	(can_traverse rover0 waypoint1 waypoint2)
	(can_traverse rover0 waypoint2 waypoint1)
	(on_board camera0 rover0)
	(calibration_target camera0 objective1)
	(supports camera0 colour)
	(supports camera0 high_res)
	; Bateria cargada en rover 0
	(battery_installed rover0 bat0 b4 b2)
	; Niveles de bateria
	(lower b0 b1) (lower b1 b2) (lower b2 b3) (lower b3 b4) (lower b4 b5)
	; Visibilidad de objetivos
	(visible_from objective0 waypoint0)
	(visible_from objective0 waypoint1)
	(visible_from objective0 waypoint2)
	(visible_from objective0 waypoint3)
	(visible_from objective1 waypoint0)
	(visible_from objective1 waypoint1)
	(visible_from objective1 waypoint2)

	; --- Parte 2.2: segundo rover (rover1). No se altera ningun predicado de rover0. ---
	; Posicion inicial distinta a rover0 para permitir trabajo en paralelo.
	(at rover1 waypoint0)
	(available rover1)
	; El enunciado pide capacidad de movimiento y de toma de fotografias.
	; No se anade analisis de suelo/roca ni almacen, porque no se exige.
	(equipped_for_imaging rover1)
	; Grafo de desplazamiento de rover1: todas las aristas visibles,
	; de modo que puede alcanzar cualquier waypoint.
	(can_traverse rover1 waypoint0 waypoint1)
	(can_traverse rover1 waypoint1 waypoint0)
	(can_traverse rover1 waypoint0 waypoint2)
	(can_traverse rover1 waypoint2 waypoint0)
	(can_traverse rover1 waypoint0 waypoint3)
	(can_traverse rover1 waypoint3 waypoint0)
	(can_traverse rover1 waypoint1 waypoint2)
	(can_traverse rover1 waypoint2 waypoint1)
	(can_traverse rover1 waypoint1 waypoint3)
	(can_traverse rover1 waypoint3 waypoint1)
	(can_traverse rover1 waypoint2 waypoint3)
	(can_traverse rover1 waypoint3 waypoint2)
	; Camara propia. camera0 solo admite colour y high_res;
	; camera1 incluye low_res para cubrir los tres modos pedidos.
	(on_board camera1 rover1)
	(calibration_target camera1 objective0)
	(supports camera1 colour)
	(supports camera1 high_res)
	(supports camera1 low_res)
	; Bateria propia (bat1), nivel inicial b2, tope b4 como en rover0
	; para que la recarga en el lander restablezca el mismo maximo.
	(battery_installed rover1 bat1 b4 b2)
)

(:goal (and
	; Todas las muestras de suelo mencionadas en el problema
	(communicated_soil_data waypoint0)
	(communicated_soil_data waypoint2)
	(communicated_soil_data waypoint3)
	; Todas las muestras de roca mencionadas en el problema
	(communicated_rock_data waypoint1)
	(communicated_rock_data waypoint2)
	(communicated_rock_data waypoint3)
	; Fotografias de todos los objetivos en los tres modos
	(communicated_image_data objective0 colour)
	(communicated_image_data objective0 high_res)
	(communicated_image_data objective0 low_res)
	(communicated_image_data objective1 colour)
	(communicated_image_data objective1 high_res)
	(communicated_image_data objective1 low_res)
   )
)
)
