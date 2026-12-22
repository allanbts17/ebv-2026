# Auditoría QA EBV 2026 · 22 de diciembre de 2026 (02 · ejecución manual)

- Repositorio: `allanbts17/ebv-2026`; rama permanente: `qa/audit`.
- Fecha de ejecución: 2026-12-22, zona America/Panama.
- Commit de main auditado: [`6fc4c8ee02fe7cc43b2fb07f36ad69cb613ada04`](https://github.com/allanbts17/ebv-2026/commit/6fc4c8ee02fe7cc43b2fb07f36ad69cb613ada04).
- HEAD de auditoría al iniciar: `bc562c76f08384cdb42d616065c6e4f38ae2d74c`.
- Sincronización: main no avanzó desde el informe inicial; se verificó que el SHA es ancestro de qa/audit. No fue necesario merge. No se modificó main.
- Entorno: Godot 4.8.stable.official.6b1d9928d, Linux, headless; copia local y estado de usuario separado por prueba.
- Referencias: [informe inicial](AUDITORIA_QA_2026-12-22.md), [seguimiento acumulado](SEGUIMIENTO_QA.md), [Google Sheets](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit?usp=drivesdk).

## Resumen

**13 hallazgos abiertos; 0 nuevos, 0 resueltos, 0 reabiertos.** El código auditado no cambió, pero se repitieron las comprobaciones reales. No constituye aprobación de producción.

| Severidad | No resuelto | Resuelto | Total |
|---|---:|---:|---:|
| High | 4 | 0 | 4 |
| Medium | 6 | 0 | 6 |
| Low | 3 | 0 | 3 |
| Total | 13 | 0 | 13 |

## Cinco categorías

| Prueba | Método | Evidencia de ejecución |
|---|---|---|
| Unitarias | Sonda SceneTree de modelos independientes; 32 controles de reglas normales y 7 adversos P01–P07. | 32 normales correctos; 7 casos adversos fallan como en la auditoría inicial. |
| Integración | 60 controles de validación/carga/fábrica y flujos en escenas de prueba, incluyendo 26 recursos de laboratorio; simulación de fallo de escritura. | 60 correctos; se reproduce H04: avance en memoria no persistido. |
| Funcionales y casos límite | Recorridos de 12 formatos, progreso, dificultad, pausa, carta, menús, ayuda y doble toque; casos P01–P07 y S08–S09. | Se reproducen exactamente 7 fallos suplementarios y 2 dirigidos; M01 se confirma por geometría. |
| Regresión | 18 escenas existentes, con aserciones originales. | 18/18, 1.427 comprobaciones OK, 0 fallos, 0 errores de script. Frente a la auditoría 01: sin variación. |
| Estático y calidad | Importar, reimportar, arrancar y cargar todos los scripts/escenas/recursos; inspección de contratos, persistencia y calidad. | 213/213 cargas: 121 .gd, 57 .tscn, 35 .tres; 0 fallos. Reimportación y arranque sin errores. |

Las categorías se solapan: no sumar sus cifras como pruebas únicas. Sondas suplementarias: 99 comprobaciones (92 OK, 7 fallos). Las dos reproducciones dirigidas no se suman a ese total. Se ejecutó además la sonda de foco/pausa: la pausa siguió abierta y no resolvió el ejercicio al pulsar Enter; advertencia de foco en el control, sin fallo funcional adicional confirmado.

## Regresión por suite

| Escena (nombre sin extensión) | OK | Fallos | Errores de script | Salida |
|---|---:|---:|---:|---:|
| auxiliary_test | 105 | 0 | 0 | 0 |
| choice_flow_test | 39 | 0 | 0 | 0 |
| count_share_flow_test | 73 | 0 | 0 | 0 |
| difficulty_test | 63 | 0 | 0 | 0 |
| fill_blank_flow_test | 37 | 0 | 0 | 0 |
| game_flow_test | 265 | 0 | 0 | 0 |
| pairing_flow_test | 52 | 0 | 0 | 0 |
| point_flow_test | 72 | 0 | 0 | 0 |
| scene_build_flow_test | 80 | 0 | 0 | 0 |
| scene_search_flow_test | 63 | 0 | 0 | 0 |
| sealed_letter_test | 166 | 0 | 0 | 0 |
| select_all_flow_test | 62 | 0 | 0 | 0 |
| spot_difference_flow_test | 67 | 0 | 0 | 0 |
| story_order_flow_test | 49 | 0 | 0 | 0 |
| theme_test | 24 | 0 | 0 | 0 |
| what_would_you_do_flow_test | 115 | 0 | 0 | 0 |
| who_is_flow_test | 38 | 0 | 0 | 0 |
| word_order_flow_test | 57 | 0 | 0 | 0 |
| **Total** | **1427** | **0** | **0** | **18/18 OK** |

## Revisión de todos los hallazgos

| H01 | High | No resuelto | Cuenta y reparte rechaza 11+1 | P02: is_valid() = false para [11,1], requisito N4-P1-E2 Difícil. |
| H02 | High | No resuelto | Arma la escena no admite distractores ni 5 piezas | P03: 4 piezas y 3 lugares válidos rechazados; máximo 4. |
| H03 | High | No resuelto | Progreso corrupto puede impedir avance | P01: done=999, índice 2, record_exercise=false; no sanea. |
| H04 | High | No resuelto | Error de escritura no se comunica al jugador | S08: error 7; índice=1, done=1 en memoria; tras recargar done=0. |
| M01 | Medium | No resuelto | Opciones largas desbordan tarjetas | S09: tarjeta 676×112, contenido 640×182, interseca insignia. Medición geométrica, no visual. |
| M02 | Medium | No resuelto | Zonas de búsqueda superpuestas admitidas | P07: dos Rect2 idénticos válidos; bloqueo táctil es riesgo no reproducido. |
| M03 | Medium | No resuelto | Recurso base válido sin fábrica compatible | P04: recurso genérico con prompt pasa validación; fábrica devuelve null. |
| M04 | Medium | No resuelto | Opciones vacías y caracteres no válidos aceptados | P05: respuesta correcta vacía válida; P06: A-2 válido. |
| M05 | Medium | No resuelto | Pareo y Elige todas no admiten imágenes requeridas | Contrato de datos/vistas sigue siendo textual; planificación Fácil requiere imágenes. |
| M06 | Medium | No resuelto | Suite original no automatizable headless/CI | theme_test original: timeout 25 s (124), tras 20 comprobaciones; no workflow. |
| L01 | Low | No resuelto | Ruta de estado compartida en laboratorio | Inspección: test_progreso.json compartido y borrado al iniciar; no interferencia con XDG aislado. |
| L02 | Low | No resuelto | GameFlow concentra responsabilidades | Inspección: archivo 439 líneas; navegación, pausa, diálogos, persistencia y ajustes. |
| L03 | Low | No resuelto | Comentario de PointSession desactualizado | Inspección: comentario contradice guardado en salida confirmada (fase 7). |

H01–H04 y M01–M04 reproducidos con entradas dirigidas; M05, L01–L03 confirmados por inspección del contrato/código sin variación; M06 confirmado mediante timeout de la suite original. Se conservan los identificadores, severidades y recomendaciones del informe 01. Los criterios individuales de cierre y las referencias están en [seguimiento acumulado](SEGUIMIENTO_QA.md); el informe 01 contiene las reproducciones originales completas.

## Metodología, limitaciones y próximas acciones

- Importación inicial, reimportación y arranque headless de 120 fotogramas. La importación fría emitió los mensajes de fuentes/texturas aún no importadas ya descritos en el informe 01; la segunda importación y arranque no registraron errores.
- Se ejecutó `theme_test.tscn` sin adaptación: 20 comprobaciones OK antes de timeout de 25 s (salida 124), esperando captura. En copia temporal se reemplazó exclusivamente el cuerpo de `FlowTestBase._screenshot` por `await _frames(2)`; se preservaron las aserciones. Por suite: `timeout 150 godot --headless --path . --max-fps 120 res://tests/.../test.tscn` con XDG_DATA_HOME exclusivo. Se restauraron harness e importación de icono antes de publicar; la rama recibe solo archivos de documentación.
- Sondas suplementarias: scripts SceneTree locales, mismo contenido que en la auditoría inicial, en directorios de usuario nuevos. P01–P07, S08–S09 y reproducciones mínimas detalladas en [informe inicial](AUDITORIA_QA_2026-12-22.md). Se confirma que las sondas de validación y persistencia siguen arrojando los resultados allí descritos.
- No se ejecutó regresión visual por captura, exportación Web/PWA/Android, prueba en dispositivo real, medición de cobertura/rendimiento ni linter externo. La fase 7 conserva expedición de prueba (39 ejercicios referenciados Fácil y 35 Difícil; 20 recursos distintos por dificultad), no los 150 del contenido final.
- Priorizar H01–H02 para cargar el guion y H03–H04 para asegurar integridad del avance; luego M01–M06 y las Low. Ningún estado se marca «Resuelto» sin evidencia positiva del criterio de cierre. Si faltan medios para verificar una corrección, registrar «Pendiente de verificación».
