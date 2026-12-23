# Auditoría QA EBV 2026 · 2026-12-23 (03 manual)

## Versión y sincronización

- HEAD remoto vigente de main: [`916f93c1876118a40e83e99f3dfb2a043e620f6f`](https://github.com/allanbts17/ebv-2026/commit/916f93c1876118a40e83e99f3dfb2a043e620f6f); SHA auditado anterior: `6fc4c8ee02fe7cc43b2fb07f36ad69cb613ada04`.
- Se verificaron ambas referencias remotas, se hizo fetch de main y merge normal en qa/audit sin conflicto (merge local `9cd84440f4230979324ba086b4b16f9dad6f7e92`, publicado mediante commit merge equivalente `f4b32f7b07b4efadbe541b4957c576005f2989d7` (árbol idéntico)). Diff de la rama integrada respecto a main: solo tres documentos de auditoría previos. HEAD remoto de main reconfirmado después de terminar las pruebas.
- 357 archivos cambiados, 6555 adiciones y 122 eliminaciones desde el anterior HEAD. Se incorporaron 7 commits:
  - `bd3dcaf` textos largos y lectura automática Fácil, adaptación del guion y arte inicial.
  - `9b9af8d` 54 ilustraciones de trivia (65/73).
  - `ad13bf8` correcciones de concurrencia de pruebas.
  - `0fe6f40` dibujos provisionales e importación.
  - `96a7fb5` adaptación de formatos y zonas.
  - `45560b2` 150 ejercicios reales y cinco suites de contenido.
  - `916f93c` documentación de carga real.
- Godot 4.8. Linux headless. No se modificaron archivos de juego, salvo incorporar los commits de main; se restauró el harness temporal y el archivo generado de importación. [Registro acumulado](SEGUIMIENTO_QA.md) y [Google Sheets](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit).

## Resultado

**23/23 suites de regresión, 2.884 comprobaciones correctas, cero fallos y cero errores de script.** Las cinco suites nuevas de contenido recorren los 150 ejercicios, 75 por dificultad, y suman 1.399 comprobaciones. Las otras 18 suman 1.485 (antes 1.427). Se instanciaron los 150 recursos reales con fábrica válida (12 formatos), y se verificó que cada nivel contiene cinco puntos de tres ejercicios por dificultad.

| Severidad | No resuelto | Resuelto | Reabierto | Pendiente | No aplica | Total |
|---|---:|---:|---:|---:|---:|---:|
| High | 2 | 2 | 0 | 0 | 0 | 4 |
| Medium | 4 | 1 | 0 | 0 | 1 | 6 |
| Low | 2 | 1 | 0 | 0 | 0 | 3 |
| **Total** | **8** | **4** | **0** | **0** | **1** | **13** |

0 nuevos confirmados, 4 resueltos, 0 reabiertos, 1 no aplica por cambio de requisito en documentos vigentes. No constituye aprobación para publicación.

## Cinco categorías

| Categoría | Evidencia |
|---|---|
| Unitarias | Sondas de progreso, guardado/carga, validación, distribución 11+1, montaje hasta cinco piezas, distractores, recursos y estados inválidos; ayuda y errores en suites lab. Se reconstruyó el conjunto de sondas para el banco real (no los mismos 99 checks anteriores; resultado 385 OK y 6 fallos de expectativa). |
| Integración | 150 recursos únicos válidos y 150 vistas instanciadas, cinco niveles y dos dificultades. Las pruebas de contenido verifican que game.tscn abre la expedición real; guarda/reanuda en suites juego/lab. Escritura inducida fallida aún causa avance no persistido. |
| Funcionales y extremos | Los 150 ejercicios resueltos por clics siguiendo las soluciones de los recursos, incluidas las nuevas mecánicas requeridas. Narración Fácil se verifica como solicitud de texto, no como voz audible. Medición dirigida de tarjeta larga y rutas de laboratorio. |
| Regresión | Se ejecutaron 23 escenas del repositorio con aserciones originales (tabla inferior), 2.884 OK, 0 fallidas. 5 nuevas suites con 1.399 comprobaciones. |
| Estático y calidad | Carga de 122 scripts, 62 escenas y 192 recursos .tres (376 correctos, 0 fallos), importación/reimportación y arranque. Se inspeccionaron cambios de lógica y validación, ciclo de vida, persistencia y deuda. No se midió cobertura ni linter externo. |

## Resultados por suite

| Suite | OK | Fallos | Errores de script | Salida |
|---|---:|---:|---:|---:|
| auxiliary_test | 105 | 0 | 0 | 0 |
| choice_flow_test | 82 | 0 | 0 | 0 |
| contenido_nivel_1_test | 293 | 0 | 0 | 0 |
| contenido_nivel_2_test | 290 | 0 | 0 | 0 |
| contenido_nivel_3_test | 263 | 0 | 0 | 0 |
| contenido_nivel_4_test | 287 | 0 | 0 | 0 |
| contenido_nivel_5_test | 266 | 0 | 0 | 0 |
| count_share_flow_test | 73 | 0 | 0 | 0 |
| difficulty_test | 67 | 0 | 0 | 0 |
| fill_blank_flow_test | 37 | 0 | 0 | 0 |
| game_flow_test | 265 | 0 | 0 | 0 |
| pairing_flow_test | 52 | 0 | 0 | 0 |
| point_flow_test | 72 | 0 | 0 | 0 |
| scene_build_flow_test | 91 | 0 | 0 | 0 |
| scene_search_flow_test | 63 | 0 | 0 | 0 |
| sealed_letter_test | 166 | 0 | 0 | 0 |
| select_all_flow_test | 62 | 0 | 0 | 0 |
| spot_difference_flow_test | 67 | 0 | 0 | 0 |
| story_order_flow_test | 49 | 0 | 0 | 0 |
| theme_test | 24 | 0 | 0 | 0 |
| what_would_you_do_flow_test | 115 | 0 | 0 | 0 |
| who_is_flow_test | 38 | 0 | 0 | 0 |
| word_order_flow_test | 57 | 0 | 0 | 0 |

## Revalidación de los 13 hallazgos

| ID | Severidad | Estado | Hallazgo | Detectado | Revisado | Resolución | Evidencia | Referencia | Criterio de cierre |
|---|---|---|---|---|---|---|---|---|---|
| H01 | High | Resuelto | Cuenta y reparte rechaza 11+1 | 2026-12-22 | 2026-12-23 | 2026-12-23 | Sonda: [11,1] válido, solución correcta y rechazo 10+2; recurso real N4-P1-E2 Difícil resuelto por clics. Suite de reparto verde. | `scripts/trivia/count_share_exercise_data.gd:9,49-59; tests/content/contenido_nivel_4_test.tscn` | Aceptar 11+1, adaptar fichas y completar el reto con y sin ayuda. |
| H02 | High | Resuelto | Arma la escena no admite distractores ni 5 piezas | 2026-12-22 | 2026-12-23 | 2026-12-23 | Sonda: 5 piezas/4 lugares con distractor válido, distractor no encaja, clase ambigua rechazada. Los cinco N-P5-E3 Difícil se resuelven por clics; suite montaje verde. | `scripts/trivia/scene_build_exercise_data.gd:10-11,50-69; tests/content/` | Desacoplar piezas y lugares; probar distractores y cinco piezas. |
| H03 | High | No resuelto | Progreso corrupto puede impedir avance | 2026-12-22 | 2026-12-23 | — | Sonda con JSON semántico: done=999, índice=2, record_exercise=false; no existe saneamiento. | `scripts/progress/expedition_progress.gd:59-63,158-199; scripts/progress/progress_store.gd:34-46` | Sanear o rechazar datos inválidos; verificar reapertura y desbloqueo. |
| H04 | High | No resuelto | Error de escritura no se comunica al jugador | 2026-12-22 | 2026-12-23 | — | Sonda PointSession real: error 7 en directorio inexistente, índice=1 y done=1 en memoria, done=0 al recargar. | `scripts/progress/progress_store.gd:49-62; scenes/point/point_session.gd:81-83,109-119` | Gestionar error, reintentar, preservar versión válida y guardar de forma segura. |
| M01 | Medium | Resuelto | Opciones largas desbordan tarjetas | 2026-12-22 | 2026-12-23 | 2026-12-23 | N2-P3-E3 Difícil: tarjeta 676×181, contenido 606×155 dentro; texto termina x646, insignia comienza x650. choice_flow_test 82 OK; contenido real pasa. Visual físico pendiente. | `scenes/trivia/choice/choice_exercise.gd:67-94; tests/lab/choice_flow_test.gd:95-119` | Ajustar altura y espacio de insignia; validar textos reales en pantalla. |
| M02 | Medium | No resuelto | Zonas de búsqueda superpuestas admitidas | 2026-12-22 | 2026-12-23 | — | Mejora táctil: prioridad de zonas reales sobre agrandadas; centros de contenido real pasan. Dos Rect2 idénticos aún pasan is_valid(); solape intencional permitido, duplicado exacto sigue sin validación. | `scripts/trivia/scene_search_exercise_data.gd:26-36; scripts/ui/image_fitting.gd:36-43` | Validar solapamiento y separación; probar toques en cada objetivo. |
| M03 | Medium | No resuelto | Recurso base válido sin fábrica compatible | 2026-12-22 | 2026-12-23 | — | Recurso base con prompt sigue válido; fábrica no soporta clase base. Los 150 recursos reales tienen fábrica válida. | `scripts/trivia/trivia_exercise_data.gd:17-18; scenes/trivia/trivia_view_factory.gd:19-45` | Validar formato registrado; manejar recursos inválidos sin iniciar ronda. |
| M04 | Medium | No resuelto | Opciones vacías y caracteres no válidos aceptados | 2026-12-22 | 2026-12-23 | — | Sondas: opción correcta vacía y palabra A-2 aún son válidas. | `scripts/trivia/choice_exercise_data.gd:31-40; scripts/trivia/word_order_exercise_data.gd:29-32` | Validar textos y caracteres admitidos, incluyendo tildes. |
| M05 | Medium | No aplica | Pareo y Elige todas no admiten imágenes requeridas | 2026-12-22 | 2026-12-23 | — | Nuevo guion y GDD versionados declaran ambos formatos solo texto, incluso Fácil; decisión documentada en bitácora. No es corrección técnica. Reabrir si vuelven a exigirse imágenes. | `docs/CLAUDE.md:64; docs/BITACORA.md (decisión 22 dic); docs/Planificacion_Trivias_EBV_2026.md:33,39` | Añadir imágenes opcionales y validar las exigidas por guion. |
| M06 | Medium | No resuelto | Suite original no automatizable headless/CI | 2026-12-22 | 2026-12-23 | — | Original theme_test: 20 OK antes de timeout 25 s, código 124, espera frame_post_draw. Mejoró sincronización de clics y aislamiento; no hay CI ni modo sin captura. | `tests/flow_test_base.gd:113-116; .github/workflows ausente` | Modo sin captura, runner aislado, CI y prueba visual por separado. |
| L01 | Low | Resuelto | Ruta de estado compartida en laboratorio | 2026-12-22 | 2026-12-23 | 2026-12-23 | Sonda: choice_flow_test_progreso.json y pairing_flow_test_progreso.json son rutas distintas. 13 suites lab pasan. | `tests/lab/lab_flow_test.gd:13-20` | Asignar estado y capturas exclusivos a cada prueba. |
| L02 | Low | No resuelto | GameFlow concentra responsabilidades | 2026-12-22 | 2026-12-23 | — | GameFlow conserva 439 líneas, mismas responsabilidades; suites de juego verdes. Deuda de mantenibilidad, no fallo funcional. | `scenes/game/game_flow.gd` | Extraer colaboradores cuando crezca; conservar pruebas de contrato. |
| L03 | Low | No resuelto | Comentario de PointSession desactualizado | 2026-12-22 | 2026-12-23 | — | Comentario sigue indicando guardar solo al Continuar; leave registra también al salir después de resolver. | `scenes/point/point_session.gd:3-5,69-79` | Alinear comentario con regla vigente; preservar tests de salida. |

M05 no se considera arreglado: ya no se exige imagen para Pareo/Elige todas según el GDD y la planificación actualizados en main. No se verificó personalmente la aprobación del cambio de requisitos; si la decisión se revierte, reabrir M05. M02 mejoró en el uso real, pero la reproducción de rectángulos idénticos no deja de ser válida. H03/H04 siguen siendo los riesgos prioritarios (pérdida/bloqueo del avance).

## Reproducciones y limitaciones

- Sonda de validez: CountShareExerciseData con prompt y targets [11,1] válido, acepta distribución [11,1], rechaza [10,2], total 14 fichas con sobrantes; recurso real válido. SceneBuildExerciseData con cinco piezas, cuatro destinos y clase distractora válida, rechaza clase ambigua. Los cinco montajes Difícil y el reparto N4-P1-E2 se resolvieron por clics; suites lab de ayuda/reinicio verdes.
- Sonda de progreso: crear ExpeditionProgress.from_dict con done=999 y completed=false para primer punto; devuelve índice 2 y record_exercise(2)=false. Para H04, PointSession.start con ProgressStore.new("user://qa_missing_dir/progreso.json"), emitir el acierto y Continuar tras 0.45 s; índice 1, done=1 en memoria y 0 al recargar.
- M01: recurso real N2-P3-E3 Difícil, ChoiceCard más larga en estado correcto: rectángulo de tarjeta 676×181, contenido 606×155; el texto termina en x646 antes de insignia x650. No captura de píxeles. L01: _progress_path de dos suites distintas devuelve nombres propios.
- M02, M03 y M04: crear resource de búsqueda con dos Rect2 idénticos en rango; is_valid=true. TriviaExerciseData base con prompt no vacío is_valid=true aun sin fábrica registrada. Choice con opciones ["","B"], índice 0, y WordOrder con "A-2" son válidos.
- Los 391 checks suplementarios (385/6) no se suman a la regresión; se reconstruyeron en el entorno nuevo con validación de banco real. Las dos comprobaciones dirigidas de geometría/rutas se informan aparte. No es comparable directamente con 99 de ayer.
- Original theme_test sin adaptación: timeout 25 s tras 20 OK (código 124, captura). Se reemplazó exclusivamente la captura por dos fotogramas de proceso en copia temporal; no se tocaron aserciones. XDG_DATA_HOME distinto por suite, máximo tres procesos concurrentes, timeout 360 s. No había display gráfico y la resolución lógica de retrato y ancho reportó 1280 incluso en pruebas de ancho: no se considera evidencia de layout físico en dos resoluciones, ni se certifica el aspecto visual. La ejecución no verifica independientemente el contenido teológico de cada solución respecto al guion.
- No se probaron Web/PWA, Android, voz audible, desconexión, exportaciones, rendimiento ni memoria. Pendientes reconocidos: 8 ilustraciones reales de nivel 5 y el semáforo provisional, dibujos de situaciones y acciones, efectos/celebraciones, plataforma. No se clasifican como defectos nuevos de esta auditoría.

**Prioridad:** resolver H03/H04 antes de distribución; endurecer validadores M02–M04; hacer CI reproducible M06 y verificar el juego en navegador y dispositivo real.
