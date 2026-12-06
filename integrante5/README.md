# Integrante 5 — Parte 4 (Modificación del dominio y problema de prueba)

## Ficheros entregados

- `pddl/rovers_parte4_dominio.pddl`: dominio modificado a partir de `rovers_dominio.pddl` (PDDL 1.2, sin tildes ni caracteres no ASCII).
- `pddl/rovers_parte4_problema.pddl`: problema de prueba basado en `rovers_parte2.2_problema.pddl` (PDDL 1.2, sin tildes ni caracteres no ASCII).
- `planes/plan_parte4_lama-first.txt`: plan solución obtenido con `lama-first`.
- `logs/parte4_lama-first.log`: traza completa de traducción y búsqueda de Fast Downward (`lama-first`).
- `logs/val_parte4_lama-first.log`: validación paso a paso del plan (`SequentialPlanValidator` de `unified-planning` 1.3.0).
- `logs/parte4_sin_tow_lama-first.log`: prueba comparativa sin el operador `tow_lander` (insoluble).
- `logs/parte4_w2_adecuado_lama-first.log`: prueba comparativa marcando `waypoint2` también como `suitable_lander_site`.

## Notas sobre la ejecución

- **Servicio remoto (`https://solver.planning.domains:5001`)**: se ejecutaron ambos planificadores de referencia (`lama-first` y `dual-bfws-ffparser`) y la validación oficial con **KCL VAL** (`package/val/validate`) mediante peticiones JSON UTF-8. *(Nota: en una primera prueba inicial el servidor devolvió error temporal en todos los paquetes, pero posteriormente respondió con normalidad).*
- **Ejecución local adicional**: también se ejecutó `lama-first` en local (`up-fast-downward` 1.0.0) para las pruebas comparativas del apartado 4.4 (sin `tow_lander` y con `waypoint2` adecuado).

## Métricas obtenidas

### 1. Planificadores de referencia en `solver.planning.domains:5001` (Parte 4)

| Planificador | Resultado | Longitud / Coste | Nodos expandidos | Nodos generados | Tiempo búsqueda (s) | Tiempo total (s) | Memoria (KB) | KCL VAL |
|---|---|---:|---:|---:|---:|---:|---:|---|
| **`lama-first`** | Solución válida | 48 / 48 | 304 | 3.555 | 0,005928 | 0,014405 (planner 0,54s) | 12.760 | Válido (Value: 48) |
| **`dual-bfws-ffparser`** | Solución válida | 49 / 49 | 581 | 5.959 | 0,164137 | 0,164137 | — | Válido (Value: 49) |

### 2. Comparativas locales con `lama-first` (para apartado 4.4)

| Escenario | Resultado | Longitud / Coste | Estados expandidos | Estados evaluados | Estados generados | Tiempo búsqueda (s) | Tiempo total (s) | Memoria (KB) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **Parte 4 (caso completo con `tow_lander`)** | Solución válida | 48 / 48 | 304 | 310 | 3.555 | 0,004123 | 0,015917 | 2.096 |
| **Comparativa A (sin `tow_lander`)** | Insoluble (exit 11) | — | 0 | 1 | 0 | 0,000029 | 0,002217 | 1.332 |
| **Comparativa B (`waypoint2` también adecuado)** | Solución válida | 40 / 40 | 4.788 | 12.299 | 76.323 | 0,089268 | 0,096906 | 6.120 |

## Aspectos clave del plan obtenido (48 pasos)

1. `rover1` calibra `camera1` en `waypoint0` y se mueve a `waypoint2`; `rover0` se mueve de `waypoint1` a `waypoint2`. Ambos llegan con batería `b1`.
2. Ejecutan conjuntamente `tow_lander rover0 rover1 general waypoint2 waypoint1 bat0 bat1 b4 b1 b0 b4 b1 b0`, trasladando a `general` a `waypoint1` (único `suitable_lander_site`) y quedando ambos rovers en `waypoint1` con batería `b0`.
3. Ambos rovers ejecutan `recharge` en `waypoint1` (recuperando `b4`) y completan las 6 muestras (suelo/roca) y 6 fotografías (3 modos × 2 objetivos), comunicando todo a `general` en `waypoint1`.
