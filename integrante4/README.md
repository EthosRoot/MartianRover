# Integrante 4 — Marc Duran Garcia

Apartados 2.2, 3.2 y borrador de las conclusiones de la parte 3.

## Qué hay en esta carpeta

- `rovers_parte2.2_problema.pddl` (también en `pddl/`): problema del caso 2.2. Parte del original, sin cambiar el dominio ni rover0.
- `planes/`: planes de lama-first (problema original y caso 2.2).
- `logs/`: salida de Fast Downward 24.06.1 y validación con VAL.
- `figuras/`: figuras A–G (trazas, métricas, mapa, capturas de la salida del planificador).
- `memoria/`: texto de los apartados (md, docx y pdf).

## Resultados (lama-first, en local)

No pude usar BFWS-dual-ff-parser: solver.planning.domains devolvió HTTP 500 (también al reintentarlo el 3/12/2026). Usé el otro planificador de referencia, lama-first. VAL da por válidos los dos planes.

| Métrica | Original | Caso 2.2 |
|--------|--------|--------|
| Coste / acciones | 12 / 12 | 40 / 40 |
| Nodos generados | 230 | 212.874 |
| Nodos expandidos | 44 | 13.604 |
| Tiempo de búsqueda | 0,000531 s | 0,161629 s |
| Tiempo total | 0,003543 s | 0,165813 s |
| Memoria pico | 10.832 KB | 15.868 KB |
| VAL | válido (valor 12) | válido (valor 40) |

El plan del caso 2.2 sí usa rover1 (12 de 40 acciones). Hace falta para las fotos en low_res. rover0 hace las otras 28.

## Pendiente

Las conclusiones de la parte 3 se cierran con el integrante 3 cuando estén las métricas del caso 2.1.
