# Actividad 2: Planificación de un rover marciano

**Asignatura:** Razonamiento y Planificación Automática  
**Autor de esta parte:** Marc Duran Garcia (integrante 4)  
**Apartados:** 2.2, 3.2 y borrador de las conclusiones de la parte 3  
**Fecha de entrega:** 7/12/2026

## 2.2. Incorporación de un segundo rover

El caso 2.2 se resuelve de forma independiente del 2.1, a partir del problema original y sin modificar el dominio ni ningún predicado de rover0 (Gerevini et al., 2006). El fichero entregado es `rovers_parte2.2_problema.pddl`.

Se añaden tres objetos: rover1, camera1 y la batería bat1. rover1 parte de waypoint0 (rover0 sigue en waypoint1) y se declara available. El enunciado pide movimiento y toma de fotografías, no análisis de muestras, así que no se le da almacén ni capacidad de muestreo. El movimiento se representa con can_traverse sobre todas las aristas ya marcadas como visible. La batería propia se instala con nivel inicial b2, como se exige, y tope b4, el mismo que rover0: `(battery_installed rover1 bat1 b4 b2)`.

camera0 solo admite colour y high_res. Para comunicar fotos de todos los objetivos en los tres modos, camera1 se embarca en rover1, se calibra sobre objective0 y soporta colour, high_res y low_res. Sin low_res en alguna cámara el problema no tendría solución. Las metas sustituyen a las originales: las tres muestras de suelo (waypoint0, 2 y 3), las tres de roca (waypoint1, 2 y 3) y las seis imágenes de objective0 y objective1 en esos tres modos. Los comentarios del PDDL evitan tildes, según el enunciado y PDDL 1.2 (Green, s. f.).

## 3.2. Ejecución y análisis del caso 2.2

Los planificadores de referencia son BFWS-dual-ff-parser y/o lama-first. Dificultad encontrada: el servicio de solver.planning.domains (puerto 5001) no fue utilizable (HTTP 500). Se reintentó BFWS-dual-ff-parser el 3/12/2026 y el servicio siguió respondiendo HTTP 500, así que no hay métricas de ese planificador. Los resultados que se presentan son solo los de lama-first, ejecutado en local con el alias de Fast Downward 24.06.1 (Helmert, 2006; Richter y Westphal, 2010), sin opciones extra. Es una búsqueda lazy best-first (lazy_greedy) con las heurísticas landmark_sum y FF; el detalle de la configuración está en el apéndice. Es un planificador satisfactorio, no óptimo, acorde con el enfoque SAT de la actividad. Ambos problemas se resolvieron con la misma configuración y VAL validó los dos planes (Howey et al., 2004). Como evidencia de ejecución, el apéndice incluye capturas de la salida real del planificador (figuras F y G).

**Tabla 1.** Métricas de lama-first (ejecución local). Ningún valor ha sido interpolado.

| Métrica | Caso original | Caso 2.2 |
|--------|--------|--------|
| Planificador | lama-first (FD 24.06.1) | lama-first (FD 24.06.1) |
| Búsqueda / heurísticas | lazy_greedy; landmark_sum y FF | igual |
| Coste / acciones | 12 / 12 | 40 / 40 |
| Nodos generados | 230 | 212.874 |
| Nodos expandidos | 44 | 13.604 |
| Tiempo de búsqueda | 0,000531 s | 0,161629 s |
| Tiempo total / planificador | 0,003543 s / 0,11 s | 0,165813 s / 0,26 s |
| Validación VAL | válido (valor 12) | válido (valor 40) |

El plan original tiene 12 acciones (figura A): rover0 fotografía objective1 en high_res desde waypoint1, comunica, va a waypoint2 a por el suelo, recarga (b1→b4), sigue hasta waypoint3 a por la roca y comunica ambos datos desde ahí, visible al lander.

En el caso 2.2 el plan pasa a 40 acciones y el esfuerzo crece de 44 nodos expandidos y 230 generados a 13.604 y 212.874, y el tiempo de búsqueda de 0,000531 s a 0,161629 s (figura C). El salto encaja con el aumento de metas (de 3 a 12) y del espacio de estados (14 a 35 variables; 18 a 51 landmarks).

¿Utiliza el plan el nuevo rover (rover1) introducido en el problema? Sí. rover1 ejecuta 12 de las 40 acciones (figura E) y es imprescindible para las fotos en low_res, modo que camera0 no soporta. También se le asignan las tres imágenes de objective0. No se mueve: permanece en waypoint0, desde donde se ven los dos objetivos y el lander, y calibra, captura y comunica sin gastar batería. rover0 hace las otras 28: las seis muestras, sus comunicaciones, las fotos de objective1 en colour y high_res, una recarga y el recorrido waypoint1 → waypoint2 → waypoint1 → waypoint3 → waypoint0 (figuras B y D).

¿Lo hace de la mejor forma posible? lama-first no garantiza optimalidad, pero el plan es muy ajustado. Como mínimo hacen falta seis muestreos, cinco vaciados del único almacén de rover0, seis capturas, seis calibraciones (cada take_image pierde la calibración), doce comunicaciones y los desplazamientos a las muestras. rover0 no puede ir de waypoint2 a waypoint3 en un solo paso (su can_traverse solo enlaza 0-3-1-2), de modo que waypoint2 → waypoint1 → waypoint3 es el único camino, no un rodeo caprichoso. La recarga en waypoint2 también es necesaria: tras el primer navigate-bat el nivel queda en b1 y solo resta un movimiento (b1→b0), insuficiente para los tres que quedan. Un plan de 40 pasos queda así cerca de una cota inferior razonable. Si rover1 tomara también las fotos colour y high_res de objective1, rover0 ahorraría seis acciones y rover1 sumaría otras seis: la longitud no mejoraría. No se usa a rover1 para muestrear porque, fiel al enunciado, no se le dio esa capacidad.

¿Por qué se da este efecto? Se debe a tres causas: la única capacidad exclusiva de rover1 es low_res, su posición inicial le permite fotografiar y comunicar sin moverse, y lama-first es una búsqueda perezosa que devuelve el primer plan encontrado, sin comprobar de forma sistemática si existe uno más corto.

## Conclusiones de la parte 3 (borrador, a cerrar con integrante 3)

En un planificador satisfactorio como lama-first, el coste y el esfuerzo de búsqueda dependen tanto de las metas como de las restricciones del modelo: el grafo can_traverse, los niveles discretos de batería y el equipo de cada rover. Añadir un segundo agente no acorta el plan por sí solo si no puede compartir las tareas que más acciones exigen (aquí, el muestreo). Sí es decisivo cuando aporta una capacidad de la que el primero carece, como el modo low_res. Por eso las métricas hay que leerlas junto con el plan. Esta discusión se completará con los datos del caso 2.1, a cargo del integrante 3.

## Declaración de uso de IA

Para esta parte se ha utilizado un sistema de IA generativa como asistencia en la redacción del código PDDL del fichero rovers_parte2.2_problema.pddl, en la preparación del entorno local de ejecución (Fast Downward y VAL) y en una revisión formal del texto de los apartados 2.2 y 3.2. Las decisiones de modelado, la ejecución de los planificadores, la validación de los planes y el análisis de las métricas y de las trazas se han comprobado y justificado de forma personal a partir del enunciado, de la rúbrica y de los registros de ejecución.

## Apéndice (no cuenta en las 8 páginas)

Figuras A–E: trazas, métricas, mapa y reparto de acciones. Figuras F y G: capturas de la salida real de lama-first (problema original y caso 2.2). Tabla A: métricas completas. Referencias APA al final del docx.
