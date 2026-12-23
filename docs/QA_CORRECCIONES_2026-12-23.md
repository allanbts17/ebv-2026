# Cierre técnico de hallazgos QA · EBV 2026 · 23 de diciembre de 2026

## Alcance y versión

- Informe de origen: [AUDITORIA_QA_2026-12-23.md (ejecución 03)](https://github.com/allanbts17/ebv-2026/blob/qa/audit/docs/AUDITORIA_QA_2026-12-23.md), que registraba 8 hallazgos abiertos de 13.
- Base actual de main al iniciar y al verificar: `8fd0d4ca006f561954fa9ad26b0f157c796d4ff5`, posterior al SHA auditado `916f93c`.
- H03, H04 y L03 ya estaban solucionados e integrados por cambios anteriores; se revalidaron en vez de crear correcciones duplicadas.
- No se escribió en main ni se publicó el juego. Las correcciones nuevas están en ramas; su cierre en main depende del merge y de la revalidación posterior.

## Estado por hallazgo

| ID | Severidad | Estado en la revisión | Evidencia/cambio |
|---|---|---|---|
| H01 | High | Ya resuelto | Reparto 11+1; prueba de reparto y contenido de nivel 4. |
| H02 | High | Ya resuelto | Montaje con cinco piezas y distractores; suites de montaje y contenido. |
| H03 | High | Ya resuelto en main, revalidado | 52 checks de integridad: corrupción semántica, recuperación, reapertura y desbloqueo, ambas dificultades. |
| H04 | High | Ya resuelto en main, revalidado | Fallos de escritura/renombrado, conservación del estado, aviso y reintentos de ejercicio, salida, sello y carta. |
| M01 | Medium | Ya resuelto | Textos largos, pruebas de tarjetas y contenido. Revisión física de pantalla aún pendiente. |
| M02 | Medium | Corregido en rama de trivias | Rechaza centros indistinguibles y rectángulos inválidos. El solape intencional conserva el toque propio de cada centro; prioridad al centro cercano y desempate estable. Se eliminó la excepción que omitía centros solapados en la prueba de contenido. |
| M03 | Medium | Corregido en rama de trivias | Registro único de los 12 formatos y sus vistas. Los recursos base, nulos o inválidos no instancian trivia; mensaje y retorno sin alterar avance. La expedición inválida no abre el mapa ni carga el progreso. |
| M04 | Medium | Corregido en rama de trivias | Valida opción no vacía también en selección múltiple; palabras con alfabeto español y tildes, sin dígitos, espacios ni signos. |
| M05 | Medium | No aplica (sin cambio) | El GDD vigente indica Pareo y Elige todas solo con texto en ambas dificultades. |
| M06 | Medium | Runner corregido en rama CI | Headless no espera frame_post_draw: conserva aserciones y omite PNG. Runner con máximo 3 suites, timeout, archivos aislados verificados, captura visual opcional, logs y workflow GitHub Actions. Ver estado de CI en enlaces abajo. |
| L01 | Low | Ya resuelto | Archivos de laboratorio separados. Runner además verifica aislamiento de user://. |
| L02 | Low | Corregido en rama de refactor | GameProfile concentra ajustes, selección de avance por dificultad/debug y confirmación de sellos/carta; GameFlow conserva navegación, avisos y coordinación de pantallas. |
| L03 | Low | Ya resuelto en main | Comentario de PointSession describe Continuar y salida después del acierto; prueba de salida preservada. |

## Ramas (no fusionadas a main)

| Rama | Hallazgos | Commit |
|---|---|---|
| [qa/fix-trivia-validation](https://github.com/allanbts17/ebv-2026/tree/qa/fix-trivia-validation) | M02, M03, M04 | `b169917cb674bed683ce585286969008d484b1aa` |
| [qa/fix-headless-ci](https://github.com/allanbts17/ebv-2026/tree/qa/fix-headless-ci) | M06 | `79148227f0f91a3a36ba0f5898ee06077834e854` |
| [qa/refactor-game-flow](https://github.com/allanbts17/ebv-2026/tree/qa/refactor-game-flow) | L02 | `86f07730d780cbd42598b5a8a7bc3a615fb01a47` |

La tercera rama parte de la de trivias porque ambas tocan GameFlow; puede integrarse después de ella. La rama de CI parte directamente de main. La rama conjunta `qa/verify-all-fixes` integra las tres para revisión y pruebas, sin merge en main ni despliegues.

## Regresión conjunta final

Godot 4.8 Linux headless, archivos separados, máximo 3 procesos a la vez. **26/26 suites; 2.983 comprobaciones correctas; 0 fallos de aserción; 0 errores de script.** Las suites de contenido resuelven los 150 ejercicios con sus datos actuales. La ejecución inicial conjunta detectó una asignación de Array sin tipo en la nueva ruta de expedición inválida; se corrigió y se repitió la regresión completa.

| Suite | Comprobaciones OK |
|---|---:|
| auxiliary_test | 105 |
| choice_flow_test | 82 |
| contenido_nivel_1_test | 293 |
| contenido_nivel_2_test | 290 |
| contenido_nivel_3_test | 266 |
| contenido_nivel_4_test | 287 |
| contenido_nivel_5_test | 266 |
| count_share_flow_test | 73 |
| debug_mode_test | 13 |
| difficulty_test | 67 |
| fill_blank_flow_test | 37 |
| game_flow_test | 265 |
| pairing_flow_test | 52 |
| point_flow_test | 72 |
| progress_integrity_test | 52 |
| scene_build_flow_test | 91 |
| scene_search_flow_test | 63 |
| sealed_letter_test | 166 |
| select_all_flow_test | 62 |
| spot_difference_flow_test | 67 |
| story_order_flow_test | 49 |
| theme_test | 24 |
| trivia_validation_test | 31 |
| what_would_you_do_flow_test | 115 |
| who_is_flow_test | 38 |
| word_order_flow_test | 57 |

### Verificación adicional y CI

- En la base main, las pruebas de integridad H03/H04 pasaron 52 checks. En la rama CI se ejecutaron adicionalmente integridad, modo debug y tema (89 checks).
- Tras la mejora de importación del runner, se repitieron tema y validación (55 checks, 2/2).
- Exportación del paquete PCK del preset Web con Godot 4.8, sin plantillas de navegador. Se cargó el paquete exportado desde un directorio sin checkout: 150/150 recursos válidos, 150 vistas creadas, expedición válida. Esto comprueba los recursos y scripts compilados, no la ejecución Web/PWA real.
- [Primera corrida de GitHub Actions](https://github.com/allanbts17/ebv-2026/actions/runs/51458344890): falló durante la importación inicial porque el tema se carga antes de que exista la caché de fuentes/texturas. Se descargó el log y se corrigió para repetir y verificar la importación antes de ejecutar escenas, sin ignorar errores persistentes.
- [Corrida de GitHub Actions con la corrección](https://github.com/allanbts17/ebv-2026/actions/runs/51458761215): **éxito**, 25/25 suites y 2.949 checks desde un checkout limpio, verificado en el log del job. Corresponde a la rama de CI basada en main; la versión conjunta pasó 26 localmente.
- Sin pruebas de render físico, voz audible o persistencia en Android/iOS/navegador real; se mantienen como pruebas previas a publicar. No se cambió el contenido bíblico de los ejercicios ni el diseño aprobado. M05 no se reabrió y no hay decisiones de contenido necesarias para integrar los arreglos técnicos.

Reproducir desde la rama conjunta con `python3 tools/run_qa.py`. Para capturas y revisión visual en un entorno gráfico, `python3 tools/run_qa.py --visual`. Los logs quedan en `build/qa/run-*/`.
