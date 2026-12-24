# Auditoría técnica QA · EBV 2026 — 24 de diciembre de 2026

## Identificación y alcance

- Ejecución 04 · manual, mediante GitHub Actions (Panamá).
- Último main auditado en el registro: `916f93c1876118a40e83e99f3dfb2a043e620f6f`.
- HEAD main verificado remotamente: [`786c6fc420ae5086a3e2dc968812abe0e3cda172`](https://github.com/allanbts17/ebv-2026/commit/786c6fc420ae5086a3e2dc968812abe0e3cda172).
- qa/audit anterior: `99a2cd2414d8e68a674b338a4dbd6768fbf15cc0`.
- Sincronización: [PR #1](https://github.com/allanbts17/ebv-2026/pull/1), merge normal hacia qa/audit; [SHA probado `230fbc2dc074bf8f26ad026d03a148c22a295ed4`](https://github.com/allanbts17/ebv-2026/commit/230fbc2dc074bf8f26ad026d03a148c22a295ed4). main es ancestro exacto; comparación main...qa/audit mostró exclusivamente cuatro documentos QA adicionales, ninguna diferencia de juego. main no se modificó.
- 34 commits nuevos de main desde 916f93c, 284 archivos según comparación PR: [comparar](https://github.com/allanbts17/ebv-2026/compare/916f93c...786c6fc420ae5086a3e2dc968812abe0e3cda172). Cambios principales: persistencia H03/H04, validadores M02–M04, runner M06, refactor L02 y comentario L03, diálogo Emma/Lucca, debug/laboratorios, 9 formatos experimentales y recursos, exportación/configuración y nueva planificación de contenido.
- Entorno local: Godot 4.8 disponible, pero Git contra GitHub falló por certificado TLS y gh no estaba autenticado. No se deshabilitó TLS ni se probó el checkout local desactualizado. Se sincronizó por el conector GitHub. 
- Evidencia actual: [corrida CI en qa/audit #11](https://github.com/allanbts17/ebv-2026/actions/runs/51524295490), job [regression](https://github.com/allanbts17/ebv-2026/actions/runs/51524295490/job/159235154019), [artefacto godot-qa-logs](https://github.com/allanbts17/ebv-2026/actions/runs/51524295490/artifacts/17743440632) con SHA de rama confirmado. Se revisó log del job y metadatos del artefacto, no se inspeccionó cada archivo ZIP. La [corrida #9 en main](https://github.com/allanbts17/ebv-2026/actions/runs/51522383597) del mismo SHA de juego arrojó el mismo resultado. No se suman ambas ejecuciones.

**Dictamen: regresión automatizada completa y satisfactoria en la rama sincronizada. Auditoría integral parcial:** comprobaciones adicionales independientes y análisis estático exhaustivo pendientes. No equivale a validación de publicación.

## Cinco categorías

| Categoría | Evidencia actual | Resultado |
|---|---|---|
| Unitarias | Aserciones de modelos incluidas en progress_integrity, trivia_validation, game_flow y nuevos formatos (MemoryBoard, WaterPathBoard, datos inválidos). | Ejecutadas dentro de las suites; sin fallos; no se separan artificialmente conteos. |
| Integración | 8 suites game (791 checks); 5 de contenido (1402 checks), flujos de punto, persistencia, diálogos, sellos y carta. | OK |
| Funcionales y casos límite | 18 suites lab (1229 checks), clics/arrastres, errores y reintentos, ayuda y reinicio; 150 ejercicios actuales en suites de contenido, regresión y casos límite de integridad/validación. | OK automatizado; no pruebas físicas. |
| Regresión | 32 escenas descubiertas por tools/run_qa.py; importación verificada, ejecución aislada, timeout y código de salida; log de CI del SHA auditado. | **32/32, 3446 OK, 0 fallos, todos exit 0.** |
| Análisis estático y calidad | Inspección focalizada de archivos de progreso, datos, fábrica/flujo, pruebas, runner, documentación, y comparación de cambios. GameProfile separa persistencia; validadores y señales se mantienen bajo contrato. | Parcial: no se ejecutó inventario completo de cargas ni linter/cobertura; ver L04. |

La importación realizó segunda verificación tras errores de primera carga (comportamiento previsto en runner), y el job terminó correctamente. El contador de errores de script es parte de cada suite. El runner omite capturas en headless, no las aserciones; verifica user:// separado por suite. No se repitieron de forma independiente las 99 sondas de la auditoría original ni las 391 posteriores; las nuevas pruebas integradas sí reproducen específicamente los casos P01–P07 y S08 relevantes según sus aserciones y log, y las suites de contenido y tarjetas comprueban layout lógico (S09). Las sondas complementarias no se contabilizan como ejecutadas de nuevo.

## Detalle de regresión

| Escena | Checks exitosos | Fallos | Código de salida |
|---|---:|---:|---:|
| `tests/content/contenido_nivel_1_test.tscn` | 293 | 0 | 0 |
| `tests/content/contenido_nivel_2_test.tscn` | 290 | 0 | 0 |
| `tests/content/contenido_nivel_3_test.tscn` | 266 | 0 | 0 |
| `tests/content/contenido_nivel_4_test.tscn` | 287 | 0 | 0 |
| `tests/content/contenido_nivel_5_test.tscn` | 266 | 0 | 0 |
| `tests/game/auxiliary_test.tscn` | 105 | 0 | 0 |
| `tests/game/debug_mode_test.tscn` | 31 | 0 | 0 |
| `tests/game/dialogue_test.tscn` | 64 | 0 | 0 |
| `tests/game/difficulty_test.tscn` | 67 | 0 | 0 |
| `tests/game/game_flow_test.tscn` | 265 | 0 | 0 |
| `tests/game/progress_integrity_test.tscn` | 52 | 0 | 0 |
| `tests/game/sealed_letter_test.tscn` | 166 | 0 | 0 |
| `tests/game/trivia_validation_test.tscn` | 41 | 0 | 0 |
| `tests/lab/choice_flow_test.tscn` | 82 | 0 | 0 |
| `tests/lab/count_share_flow_test.tscn` | 73 | 0 | 0 |
| `tests/lab/dialogue_flow_test.tscn` | 39 | 0 | 0 |
| `tests/lab/dialogue_script_test.tscn` | 142 | 0 | 0 |
| `tests/lab/fill_blank_flow_test.tscn` | 37 | 0 | 0 |
| `tests/lab/new_action_flow_test.tscn` | 95 | 0 | 0 |
| `tests/lab/new_mechanism_flow_test.tscn` | 50 | 0 | 0 |
| `tests/lab/new_puzzle_flow_test.tscn` | 45 | 0 | 0 |
| `tests/lab/pairing_flow_test.tscn` | 52 | 0 | 0 |
| `tests/lab/point_flow_test.tscn` | 72 | 0 | 0 |
| `tests/lab/scene_build_flow_test.tscn` | 91 | 0 | 0 |
| `tests/lab/scene_search_flow_test.tscn` | 63 | 0 | 0 |
| `tests/lab/select_all_flow_test.tscn` | 62 | 0 | 0 |
| `tests/lab/spot_difference_flow_test.tscn` | 67 | 0 | 0 |
| `tests/lab/story_order_flow_test.tscn` | 49 | 0 | 0 |
| `tests/lab/what_would_you_do_flow_test.tscn` | 115 | 0 | 0 |
| `tests/lab/who_is_flow_test.tscn` | 38 | 0 | 0 |
| `tests/lab/word_order_flow_test.tscn` | 57 | 0 | 0 |
| `tests/ui/theme_test.tscn` | 24 | 0 | 0 |
| **TOTAL** | **3446** | **0** | **32/32** |

## Hallazgos acumulados

| Severidad | No resuelto | Resuelto | Reabierto | Pendiente de verificación | No aplica | Total |
|---|---:|---:|---:|---:|---:|---:|
| High | 0 | 4 | 0 | 0 | 0 | 4 |
| Medium | 0 | 5 | 0 | 0 | 1 | 6 |
| Low | 1 | 3 | 0 | 0 | 0 | 4 |
| **Total** | **1** | **12** | **0** | **0** | **1** | **14** |

| ID | Severidad | Estado | Hallazgo | Detectado | Última revisión | Resolución | Evidencia de última revisión | Código / referencia | Criterio de cierre |
|---|---|---|---|---|---|---|---|---|---|
| H01 | High | Resuelto | Cuenta y reparte rechaza 11+1 | 2026-12-22 | 2026-12-24 | 2026-12-23 | Reparto 11+1 admitido (MAX_TARGET=12); count_share_flow_test 73 OK y contenido N4 287 OK, incluyendo expedición real. | `scripts/trivia/count_share_exercise_data.gd:9,49-59; tests/content/contenido_nivel_4_test.tscn` | Aceptar 11+1, adaptar fichas y completar el reto con y sin ayuda. |
| H02 | High | Resuelto | Arma la escena no admite distractores ni 5 piezas | 2026-12-22 | 2026-12-24 | 2026-12-23 | MAX_PIECES=5, distractores admitidos; scene_build_flow_test 91 OK y cinco suites de contenido real con solución por clics. | `scripts/trivia/scene_build_exercise_data.gd:7-11,50-69; tests/lab/scene_build_flow_test.gd` | Desacoplar piezas y lugares; probar distractores y cinco piezas. |
| H03 | High | Resuelto | Progreso corrupto puede impedir avance | 2026-12-22 | 2026-12-24 | 2026-12-24 | progress_integrity_test: 52 OK (incluye H04); saneamiento de done=999, cantidades inválidas, reapertura y avance en ambas dificultades. | `tests/game/progress_integrity_test.gd:20-61; scripts/progress/progress_store.gd:27-46` | Sanear o rechazar datos inválidos; verificar reapertura y desbloqueo. |
| H04 | High | Resuelto | Error de escritura no se comunica al jugador | 2026-12-22 | 2026-12-24 | 2026-12-24 | progress_integrity_test: 52 OK compartidos H03/H04; escritura y renombrado fallidos, aviso y reintento, salida, sello y carta sin avanzar antes de guardar. | `tests/game/progress_integrity_test.gd:65-165; scripts/progress/progress_store.gd:53-87; scenes/point/point_session.gd:89-102` | Gestionar error, reintentar, preservar versión válida y guardar de forma segura. |
| M01 | Medium | Resuelto | Opciones largas desbordan tarjetas | 2026-12-22 | 2026-12-24 | 2026-12-23 | choice_flow_test 82 OK y 5 suites de contenido (geometría y textos); pendiente revisión de render físico. | `tests/lab/choice_flow_test.gd; tests/content/expedition_content_test.gd:94-122` | Ajustar altura y espacio de insignia; validar textos reales en pantalla. |
| M02 | Medium | Resuelto | Zonas de búsqueda superpuestas admitidas | 2026-12-22 | 2026-12-24 | 2026-12-24 | trivia_validation_test 41 OK compartidos M02–M04: rechaza rectángulos idénticos y centros indistinguibles, admite solape intencional con prioridad de zona pequeña. Contenido comprueba cada objetivo. | `tests/game/trivia_validation_test.gd:45-62; tests/content/expedition_content_test.gd:125-138` | Validar solapamiento y separación; probar toques en cada objetivo. |
| M03 | Medium | Resuelto | Recurso base válido sin fábrica compatible | 2026-12-22 | 2026-12-24 | 2026-12-24 | trivia_validation_test 41 OK compartidos M02–M04: recurso base/nulo sin vista, punto inválido, bloqueo de ronda/expedición sin alterar avance. Registro único de formatos. | `tests/game/trivia_validation_test.gd:8-13,71-101; scripts/trivia/trivia_exercise_data.gd:6-47` | Validar formato registrado; manejar recursos inválidos sin iniciar ronda. |
| M04 | Medium | Resuelto | Opciones vacías y caracteres no válidos aceptados | 2026-12-22 | 2026-12-24 | 2026-12-24 | trivia_validation_test 41 OK compartidos M02–M04: opción vacía/espacios y palabra con signos o dígitos rechazadas; español con tildes aceptado. | `tests/game/trivia_validation_test.gd:18-36; scripts/trivia/word_order_exercise_data.gd:29-35` | Validar textos y caracteres admitidos, incluyendo tildes. |
| M05 | Medium | No aplica | Pareo y Elige todas no admiten imágenes requeridas | 2026-12-22 | 2026-12-24 | — | docs/CLAUDE.md mantiene Pareo y Elige todas solo texto; planificación unificada es una migración aún no integrada. No se revierte decisión vigente. | `docs/CLAUDE.md (Reglas técnicas vigentes); docs/PENDIENTES.md:1-2` | Añadir imágenes opcionales y validar las exigidas por guion. |
| M06 | Medium | Resuelto | Suite original no automatizable headless/CI | 2026-12-22 | 2026-12-24 | 2026-12-24 | CI Godot 4.8: 32/32 suites, 3446 OK, todos exit 0; runner aísla archivos, timeout y logs, modo headless sin captura; visual opcional. | `.github/workflows/qa.yml; tools/run_qa.py; tests/flow_test_base.gd:126-147` | Modo sin captura, runner aislado, CI y prueba visual por separado. |
| L01 | Low | Resuelto | Ruta de estado compartida en laboratorio | 2026-12-22 | 2026-12-24 | 2026-12-23 | Ruta propia de LabFlowTest y user root separado en runner; las 18 suites del laboratorio pasan, 1229 checks. | `tests/lab/lab_flow_test.gd:12-18; tools/run_qa.py` | Asignar estado y capturas exclusivos a cada prueba. |
| L02 | Low | Resuelto | GameFlow concentra responsabilidades | 2026-12-22 | 2026-12-24 | 2026-12-24 | GameProfile extraído: preferencias, progreso, sellos, carta y diálogos vistos; GameFlow mantiene coordinación (534 líneas por ampliación de funciones). game_flow_test 265 OK; dificultad y diálogos verdes. | `scripts/progress/game_profile.gd:1-83; scenes/game/game_flow.gd:8-12; tests/game/game_flow_test.gd` | Extraer colaboradores cuando crezca; conservar pruebas de contrato. |
| L03 | Low | Resuelto | Comentario de PointSession desactualizado | 2026-12-22 | 2026-12-24 | 2026-12-24 | Comentario describe Continuar y confirmación de salida con acierto; progress_integrity_test comprueba salida y reintento, suite point_flow_test 72 OK. | `scenes/point/point_session.gd:3-6,72-89; tests/game/progress_integrity_test.gd:117-131` | Alinear comentario con regla vigente; preservar tests de salida. |
| L04 | Low | No resuelto | Planificación maestra no distingue migración futura de contenido implementado | 2026-12-24 | 2026-12-24 | — | Inspección documental: planificación declara 75 ejercicios únicos y 9 formatos nuevos integrados en el guion; CLAUDE.md, bitácora, pendientes y test de contenido todavía definen 150 y nuevos formatos solo de laboratorio. No es fallo de juego; falta distinguir plan objetivo de estado operativo. | `docs/Planificacion_Trivias_EBV_2026.md:1-20; docs/CLAUDE.md (Reglas técnicas); docs/PENDIENTES.md:1-2; tests/content/expedition_content_test.gd:34-50` | Etiquetar versión planificada y vigente, con aprobación y momento de migración, y mantener alineadas pruebas/documentos. |

Se cierran H03, H04, M02, M03, M04, M06, L02 y L03 por la evidencia específica del SHA actual. H01, H02, M01 y L01 conservan cierre anterior revalidado por regresión y código. M05 continúa no aplicable. Nuevo L04 (deuda documental, no defecto de ejecución) se detecta en el plan maestro que ahora declara 75 ejercicios únicos y 9 nuevos formatos, mientras que la implementación vigente y sus pruebas mantienen 150. La migración como tal es alcance pendiente, no un bug. Separar «plan objetivo» de «estado actual» evita auditorías contra requisitos futuros sin aprobación.

## Riesgos y pruebas pendientes

- Bitácora reporta fallas intermitentes en suites de Pareo, Punto, Escoge y ¿Qué harías tú? cuando se ejecutan en paralelo; no se reprodujeron en estas dos corridas, no se presenta como nuevo defecto reproducido. Repetir estrés/aislamiento para determinar causa.
- Nueve nuevos formatos están en laboratorio; pausa de canasta/burbujas, aprobación, incorporación a niveles y arte son alcance conocido en docs/PENDIENTES.md, no defectos nuevos. Modo debug visible por decisión vigente previa a compartir.
- Pendiente: batería independiente de 99 comprobaciones, cargas estáticas exhaustivas, revisión visual física, toque real, Web/PWA/Android/iOS, guardado en navegador y audio audible, contenido bíblico, exportación y rendimiento. No se ejecutó ni publicó el juego.
- [Registro maestro](SEGUIMIENTO_QA.md) · [Seguimiento en Google Sheets](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit).

