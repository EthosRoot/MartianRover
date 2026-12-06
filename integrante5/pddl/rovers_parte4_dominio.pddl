(define (domain Rover-battery)
; Parte 4: se anade :equality para garantizar rovers distintos en tow_lander
(:requirements :typing :strips :equality)
(:types rover waypoint store camera mode lander objective
       blevel battery
)

(:predicates (at ?x - rover ?y - waypoint) 
             (at_lander ?x - lander ?y - waypoint)
             ; Parte 4: verdadero cuando un waypoint es adecuado para instalar y usar un lander
             (suitable_lander_site ?w - waypoint)
             (can_traverse ?r - rover ?x - waypoint ?y - waypoint)
	     (equipped_for_soil_analysis ?r - rover)
             (equipped_for_rock_analysis ?r - rover)
             (equipped_for_imaging ?r - rover)
             (empty ?s - store)
             (have_rock_analysis ?r - rover ?w - waypoint)
             (have_soil_analysis ?r - rover ?w - waypoint)
             (full ?s - store)
	     (calibrated ?c - camera ?r - rover) 
	     (supports ?c - camera ?m - mode)
             (available ?r - rover)
             (visible ?w - waypoint ?p - waypoint)
             (have_image ?r - rover ?o - objective ?m - mode)
             (communicated_soil_data ?w - waypoint)
             (communicated_rock_data ?w - waypoint)
             (communicated_image_data ?o - objective ?m - mode)
	     (at_soil_sample ?w - waypoint)
	     (at_rock_sample ?w - waypoint)
             (visible_from ?o - objective ?w - waypoint)
	     (store_of ?s - store ?r - rover)
	     (calibration_target ?i - camera ?o - objective)
	     (on_board ?i - camera ?r - rover)
	     (channel_free ?l - lander)
            (battery_installed ?r - rover ?b - battery ?bmax ?bcur - blevel)
	     (lower ?l1 ?l2 - blevel)

)

	
(:action navigate-bat
:parameters (?r - rover ?y - waypoint ?z - waypoint
              ?b - battery ?bmax ?bcur ?bnext - blevel
) 
:precondition (and (can_traverse ?r ?y ?z) (available ?r) (at ?r ?y) 
                (visible ?y ?z)
                (battery_installed ?r ?b ?bmax ?bcur)
                (lower ?bnext ?bcur)
	    )
:effect (and (not (at ?r ?y)) (at ?r ?z)
             (not (battery_installed ?r ?b ?bmax ?bcur) )
             (battery_installed ?r ?b ?bmax ?bnext)
		)
)

; Parte 4: nuevo operador de remolque conjunto del lander entre dos rovers distintos.
; Ambos rovers y el lander parten y terminan en el mismo waypoint, consumiendo 1 nivel de bateria cada rover.
(:action tow_lander
:parameters (?r1 ?r2 - rover ?l - lander ?from ?to - waypoint
             ?bat1 ?bat2 - battery
             ?bmax1 ?bcur1 ?bnext1 ?bmax2 ?bcur2 ?bnext2 - blevel
)
:precondition (and
                (not (= ?r1 ?r2))
                (at ?r1 ?from)
                (at ?r2 ?from)
                (at_lander ?l ?from)
                (available ?r1)
                (available ?r2)
                (can_traverse ?r1 ?from ?to)
                (can_traverse ?r2 ?from ?to)
                (visible ?from ?to)
                (battery_installed ?r1 ?bat1 ?bmax1 ?bcur1)
                (battery_installed ?r2 ?bat2 ?bmax2 ?bcur2)
                (lower ?bnext1 ?bcur1)
                (lower ?bnext2 ?bcur2)
               )
:effect (and
          (not (at ?r1 ?from))
          (at ?r1 ?to)
          (not (at ?r2 ?from))
          (at ?r2 ?to)
          (not (at_lander ?l ?from))
          (at_lander ?l ?to)
          (not (battery_installed ?r1 ?bat1 ?bmax1 ?bcur1))
          (battery_installed ?r1 ?bat1 ?bmax1 ?bnext1)
          (not (battery_installed ?r2 ?bat2 ?bmax2 ?bcur2))
          (battery_installed ?r2 ?bat2 ?bmax2 ?bnext2)
         )
)

(:action recharge
:parameters (?r - rover ?l - lander ?w - waypoint
              ?b - battery ?bmax ?bcur - blevel
) 
:precondition (and (at ?r ?w) (at_lander ?l ?w)
                ; Parte 4: el lander solo puede recargar si esta en un waypoint adecuado
                (suitable_lander_site ?w)
                (battery_installed ?r ?b ?bmax ?bcur)
	    )
:effect (and 
             (not (battery_installed ?r ?b ?bmax ?bcur) )
             (battery_installed ?r ?b ?bmax ?bmax)
		)
)

(:action sample_soil
:parameters (?r - rover ?s - store ?p - waypoint)
:precondition (and (at ?r ?p) (at_soil_sample ?p) (equipped_for_soil_analysis ?r) (store_of ?s ?r) (empty ?s)
		)
:effect (and (not (empty ?s)) (full ?s) (have_soil_analysis ?r ?p) (not (at_soil_sample ?p))
		)
)

(:action sample_rock
:parameters (?r - rover ?s - store ?p - waypoint)
:precondition (and (at ?r ?p) (at_rock_sample ?p) (equipped_for_rock_analysis ?r) (store_of ?s ?r)(empty ?s)
		)
:effect (and (not (empty ?s)) (full ?s) (have_rock_analysis ?r ?p) (not (at_rock_sample ?p))
		)
)

(:action drop
:parameters (?r - rover ?s - store)
:precondition (and (store_of ?s ?r) (full ?s)
		)
:effect (and (not (full ?s)) (empty ?s)
	)
)

(:action calibrate
 :parameters (?r - rover ?i - camera ?t - objective ?w - waypoint)
 :precondition (and (equipped_for_imaging ?r) (calibration_target ?i ?t) (at ?r ?w) (visible_from ?t ?w)(on_board ?i ?r)
		)
 :effect (calibrated ?i ?r) 
)




(:action take_image
 :parameters (?r - rover ?p - waypoint ?o - objective ?i - camera ?m - mode)
 :precondition (and (calibrated ?i ?r)
			 (on_board ?i ?r)
                      (equipped_for_imaging ?r)
                      (supports ?i ?m)
			  (visible_from ?o ?p)
                     (at ?r ?p)
               )
 :effect (and (have_image ?r ?o ?m)(not (calibrated ?i ?r))
		)
)


(:action communicate_soil_data
 :parameters (?r - rover ?l - lander ?p - waypoint ?x - waypoint ?y - waypoint)
 :precondition (and (at ?r ?x)(at_lander ?l ?y)(have_soil_analysis ?r ?p) 
                   ; Parte 4: el lander solo puede recibir datos si esta en un waypoint adecuado
                   (suitable_lander_site ?y)
                   (visible ?x ?y)(available ?r)(channel_free ?l)
            )
 :effect (and (not (available ?r))(not (channel_free ?l))(channel_free ?l)
		(communicated_soil_data ?p)(available ?r)
	)
)

(:action communicate_rock_data
 :parameters (?r - rover ?l - lander ?p - waypoint ?x - waypoint ?y - waypoint)
 :precondition (and (at ?r ?x)(at_lander ?l ?y)(have_rock_analysis ?r ?p)
                   ; Parte 4: el lander solo puede recibir datos si esta en un waypoint adecuado
                   (suitable_lander_site ?y)
                   (visible ?x ?y)(available ?r)(channel_free ?l)
            )
 :effect (and (not (available ?r))(not (channel_free ?l))(channel_free ?l)(communicated_rock_data ?p)(available ?r)
          )
)


(:action communicate_image_data
 :parameters (?r - rover ?l - lander ?o - objective ?m - mode ?x - waypoint ?y - waypoint)
 :precondition (and (at ?r ?x)(at_lander ?l ?y)(have_image ?r ?o ?m)
                    ; Parte 4: el lander solo puede recibir imagenes si esta en un waypoint adecuado
                    (suitable_lander_site ?y)(visible ?x ?y)(available ?r)(channel_free ?l)
            )
 :effect (and (not (available ?r))(not (channel_free ?l))(channel_free ?l)(communicated_image_data ?o ?m)(available ?r)
          )
)

)
