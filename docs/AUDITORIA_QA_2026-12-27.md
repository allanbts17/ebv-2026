# Auditoría técnica QA · EBV 2026 — 27 de diciembre de 2026

## 1. Identificación y dictamen

- Ejecución 07 manual del 27/12/2026 (Panamá), solicitada por Allan tras la ejecución automática incompleta. Esta es una nueva ejecución de las pruebas, no una reutilización de los resultados del 26 ni de la madrugada.
- Repositorio `allanbts17/ebv-2026`. SHA anterior auditado `00c621d10b116c7e70106639055d9cb9466c57f5`; HEAD de main confirmado [`233ecc13c1d854ad6e88cdbd2941a8d2b0e75244`](https://github.com/allanbts17/ebv-2026/commit/233ecc13c1d854ad6e88cdbd2941a8d2b0e75244). Integración no destructiva main → qa/audit por [PR #6](https://github.com/allanbts17/ebv-2026/pull/6), merge [`19d31e887a75d55a7c28cdb96d5de1de8ce9789c`](https://github.com/allanbts17/ebv-2026/commit/19d31e887a75d55a7c28cdb96d5de1de8ce9789c); árbol local exacto, diferencias frente a main únicamente los siete documentos de QA. Antes de publicar se verificaron ambos HEAD; no se modifica main ni el juego ni se crean ramas.
- Godot local 4.8.stable.official.6b1d9928d, Git 2.56.1, Python 3.12.16. Preflight válido en el primer intento: entorno preparado, lectura remota mediante HTTPS con CA del entorno, checkout nuevo y aislado, sin deshabilitar verificación TLS. Godot headless y datos de usuario aislados por suite. La importación fría emitió errores de recursos sin caché; la segunda importación fue limpia y la regresión continuó.
- Cambios desde el SHA anterior: dos commits, 17 archivos (+1428/-265). [de2e423](https://github.com/allanbts17/ebv-2026/commit/de2e423) corrige el fixture de puntuación sin tocar el juego. [233ecc1](https://github.com/allanbts17/ebv-2026/commit/233ecc13c1d854ad6e88cdbd2941a8d2b0e75244) extrae el reproductor común ExercisePlayer, añade dos recorridos integrales, cobertura de botones y selección explícita por `--journey`. No hay cambios en scripts, escenas, datos, recursos ni configuración del juego; cambia la batería, documentación y runner. Fuentes: CLAUDE.md, docs/CLAUDE.md, GDD, PENDIENTES, BITACORA, planificación, README de pruebas, auditoría inicial y seguimiento.
- Los dos recorridos de principio a fin en `tests/journey/` no se ejecutan en esta auditoría: las instrucciones vigentes dicen de forma expresa que requieren petición específica de Allan. Sí se cargan los scripts y escenas, y se juegan los 75 retos de cada modo en las cinco suites de contenido. No atribuir a esta ejecución los 1421 checks por recorrido registrados en bitácora histórica.

**Dictamen:** batería ordinaria de regresión verde (**40/40**, **4338 OK**, **0 fallos**, **0 errores de script**), local y CI idénticos por suite. La auditoría de casos adversos no está verde: **653/667** aserciones independientes correctas, **14 fallos** (8 históricos, 6 nuevos del reloj); **478/478** cargas estáticas. Se cierra M10 por evidencia directa de la prueba original. Se confirman M07, M08, M09 y L06. Nuevos M11 y L07. No hay hallazgos High abiertos. Auditoría técnica ejecutada en las cinco categorías; no equivale a certificación de renderizado, dispositivos, voz audible ni exportación.

| Severidad | No resuelto | Resuelto | Reabierto | Pendiente de verificación | No aplica | Total |
|---|---:|---:|---:|---:|---:|---:|
| High | 0 | 4 | 0 | 0 | 0 | 4 |
| Medium | 4 | 6 | 0 | 0 | 1 | 11 |
| Low | 2 | 5 | 0 | 0 | 0 | 7 |
| **Total** | **6** | **15** | **0** | **0** | **1** | **22** |

## 2. Resultados de las cinco categorías

| Categoría | Método y resultado |
|---|---|
| Unitarias | Modelos de intento, canastas, orden, pareo, búsqueda, carta, memoria, puntaje y validación. Mismos 653 checks del arnés previo y nuevo caso de reloj de avance corrupto. P01–P07 reconstruidas sanas. |
| Integración | 83 recursos reales (75 retos lógicos) y 44 muestras del laboratorio válidos e instanciables; 5 músicas de zona y 75 voces localizadas por ruta. Guardado y carga aislados; se reproducen errores adversos M07/M08/M09/M11. |
| Funcionales y casos límite | Las 5 suites de contenido cubren 150 ejecuciones de reto (75 en cada modo) (1605 comprobaciones, 0 fallos), interacciones y geometría en retrato/ancho; sesiones, pausa, diálogo, repetición, reset, puntaje, sellos y carta en suites normales. El reloj corrupto genera contador negativo inmóvil. Los recorridos a través de toda la aplicación con todos los botones quedan fuera por instrucción de Allan. |
| Regresión | `python3 tools/run_qa.py --godot /usr/local/bin/godot --workers 3` en checkout exacto, sin editar las pruebas; 40/40, 4338 OK, exit 0. CI idéntica. `score_test` original 84 OK/0, sin fixture temporal. |
| Estático/calidad | 219 GDScript, 99 escenas, 160 recursos = 478 cargas correctas, +5 respecto al 26. Revisión SOLID/POO, tipos, señales, acoplamiento, repetición de lógica, ciclo de vida y contratos. Arranque normal exit 0; persiste aviso intermitente de limpieza Ogg (L06). Nuevo L07: ejemplo de invocación del runner incompatible. |

### 2.1 Regresión por suite

| Suite | OK local | OK CI | Fallos / errores de script | Exit local |
|---|---:|---:|---:|---:|
| `content/contenido_nivel_1_test.tscn` | 331 | 331 | 0 / 0 | 0 |
| `content/contenido_nivel_2_test.tscn` | 333 | 333 | 0 / 0 | 0 |
| `content/contenido_nivel_3_test.tscn` | 307 | 307 | 0 / 0 | 0 |
| `content/contenido_nivel_4_test.tscn` | 327 | 327 | 0 / 0 | 0 |
| `content/contenido_nivel_5_test.tscn` | 307 | 307 | 0 / 0 | 0 |
| `game/auxiliary_test.tscn` | 120 | 120 | 0 / 0 | 0 |
| `game/debug_mode_test.tscn` | 3 | 3 | 0 / 0 | 0 |
| `game/dialogue_test.tscn` | 59 | 59 | 0 / 0 | 0 |
| `game/difficulty_test.tscn` | 72 | 72 | 0 / 0 | 0 |
| `game/game_flow_test.tscn` | 271 | 271 | 0 / 0 | 0 |
| `game/progress_integrity_test.tscn` | 52 | 52 | 0 / 0 | 0 |
| `game/score_screens_test.tscn` | 43 | 43 | 0 / 0 | 0 |
| `game/score_test.tscn` | 84 | 84 | 0 / 0 | 0 |
| `game/sealed_letter_test.tscn` | 164 | 164 | 0 / 0 | 0 |
| `game/setup_reset_test.tscn` | 41 | 41 | 0 / 0 | 0 |
| `game/trivia_validation_test.tscn` | 39 | 39 | 0 / 0 | 0 |
| `lab/choice_flow_test.tscn` | 82 | 82 | 0 / 0 | 0 |
| `lab/count_share_flow_test.tscn` | 73 | 73 | 0 / 0 | 0 |
| `lab/dialogue_flow_test.tscn` | 48 | 48 | 0 / 0 | 0 |
| `lab/dialogue_script_test.tscn` | 142 | 142 | 0 / 0 | 0 |
| `lab/fill_blank_flow_test.tscn` | 37 | 37 | 0 / 0 | 0 |
| `lab/lab_game_test.tscn` | 29 | 29 | 0 / 0 | 0 |
| `lab/new_action_flow_test.tscn` | 94 | 94 | 0 / 0 | 0 |
| `lab/new_mechanism_flow_test.tscn` | 63 | 63 | 0 / 0 | 0 |
| `lab/new_puzzle_flow_test.tscn` | 45 | 45 | 0 / 0 | 0 |
| `lab/pairing_flow_test.tscn` | 52 | 52 | 0 / 0 | 0 |
| `lab/point_flow_test.tscn` | 72 | 72 | 0 / 0 | 0 |
| `lab/scene_build_flow_test.tscn` | 87 | 87 | 0 / 0 | 0 |
| `lab/scene_search_flow_test.tscn` | 65 | 65 | 0 / 0 | 0 |
| `lab/select_all_flow_test.tscn` | 62 | 62 | 0 / 0 | 0 |
| `lab/spot_difference_flow_test.tscn` | 67 | 67 | 0 / 0 | 0 |
| `lab/story_order_flow_test.tscn` | 49 | 49 | 0 / 0 | 0 |
| `lab/what_would_you_do_flow_test.tscn` | 115 | 115 | 0 / 0 | 0 |
| `lab/who_is_flow_test.tscn` | 44 | 44 | 0 / 0 | 0 |
| `lab/word_order_flow_test.tscn` | 57 | 57 | 0 / 0 | 0 |
| `ui/juice_fx_test.tscn` | 65 | 65 | 0 / 0 | 0 |
| `ui/map_ambient_test.tscn` | 191 | 191 | 0 / 0 | 0 |
| `ui/responsive_test.tscn` | 64 | 64 | 0 / 0 | 0 |
| `ui/theme_test.tscn` | 24 | 24 | 0 / 0 | 0 |
| `ui/visual_polish_test.tscn` | 158 | 158 | 0 / 0 | 0 |
| **Total** | **4338** | **4338** | **0 / 0** | **0** |

Por grupo: contenido 5/5, 1605 OK; juego 11/11, 948 OK; laboratorio 19/19, 1283 OK; UI 5/5, 502 OK. En comparación con el 26, mismas 40 suites ordinarias, +19 OK, −13 fallos; se recuperan las aserciones que quedaban interrumpidas en score_test (65 OK/13 fallos → 84 OK/0). El refactor del contenido mantiene el mismo número de aserciones por zona. No se suman las ejecuciones local/CI ni implica cobertura de líneas.

**CI:** [run 52141396342](https://github.com/allanbts17/ebv-2026/actions/runs/52141396342), [job 161231009035](https://github.com/allanbts17/ebv-2026/actions/runs/52141396342/job/161231009035), resultado success, todos los pasos exitosos. [Artefacto godot-qa-logs 17988453323](https://github.com/allanbts17/ebv-2026/actions/runs/52141396342/artifacts/17988453323), 128496 bytes, SHA256 `ffcc39f3869f7014d79992338a2d8a8def1eda8f474fd642dea5740b153220c2` verificado tras descargar. Se inspeccionaron 40 suite.log: 4338 OK, 0 FALLA, 0 errores de script, todos TODO PASA; comparación exacta por suite con logs locales. La ejecución CI es la generada por el merge, no una nueva automatización.

### 2.2 Sondas y estático

- Batería reproducible del 26 repetida sin cambiar el script: 645 OK, 8 fallos, exit 8, cero errores de script (SHA256 `b2b3644b1a5e0ead1d104fc15400d187cc3d00eb77ac89baaf0e18da1804b8b3`). Se regeneraron manifiestos a partir de los archivos versionados del SHA exacto. Los siete P01–P07 y las comprobaciones S08/S09 se verifican como en el informe anterior; no existe el arnés inicial literal de 99 comprobaciones en el repositorio, por lo que no se afirma reproducción idéntica de su conteo. Las 653 comprobaciones actuales sí son idénticas a las del 26.
- Nueva sonda M11: 8 OK, 6 fallos, exit 6, cero errores de script; reejecutada aisladamente con resultado idéntico, no sumada dos veces. Resultado acumulado: 653 OK, 14 fallos, 667 aserciones independientes. El chequeo de argumentos (L07) y las comparaciones de salida de audio se reportan aparte, no sumados.
- 75 retos lógicos, 67 compartidos + 8 variantes = 83 recursos; 45 dinámicos y 30 clásicos, 17 activos / 21 registrados; 44 muestras válidas de laboratorio. Todas las consignas tienen archivo de voz por ID base, 5 pistas de zona por ruta. No se comprueba interpretación doctrinal o audio audible.
- Las 478 cargas incluyen dos escenas y tres scripts nuevos de pruebas. Las dos escenas de recorrido completo se cargan pero no se ejecutan. Las pruebas de contenido siguen resolviendo los 150 retos con el nuevo ExercisePlayer; el modo arcade convencional acelera el reloj y no acredita el juego de acción en tiempo real.
- Cualitativo: se reduce duplicación al extraer ExercisePlayer y compartir las soluciones entre pruebas de contenido y recorridos completos. ExercisePlayer (504 líneas) depende del host FlowTestBase y de detalles internos de las vistas (por ejemplo, _field, _slots, _buttons); vigilar fragilidad ante refactors. FullJourneyTest (718 líneas) tiene responsabilidad acotada al arnés; ButtonCoverage agrupa tipos de botones por formato, no cada opción. Esperas de readiness y memoria tienen timeout global del runner; no se certifica el recorrido completo. Se preservan recursos/modelos separados, señales tipadas, TapShield, GameProfile y PointPause; el código del juego es idéntico al revisado el 26. No se calcula cobertura de líneas, duplicación global con linter ni perfil sostenido de memoria.

## 3. Hallazgos abiertos

### M07 · Medium · Puntaje guardado imposible
Reproduce cinco fallos: en ambos modos, 450 válido, 451 y 999999 aceptados por progreso y récord; el reto completado se conserva. Un parcial con puntos=999999 y bonus=999999 da 1999998. `ScoreBook.from_dict/is_count` (60–81), `ExerciseScore.from_dict` (31–42), `ExpeditionProgress.sanitize_for_levels` (310–337), `ScoringRules.get_max_points` (78–79). Impacto: rangos y récords inválidos, no bloquea avance. **Cierre:** límites por reto/desafío y modo sin borrar avance válido; probar límite y parciales.

### M08 · Medium · Fallo de guardado al salir o expirar
Con archivo .tmp bloqueado, `leave()` emite salida sin aviso; 10 segundos y 2 errores no persisten. Al expirar con 1 reto persistido, memoria=0 y disco=1 sin aviso. Dos fallos inducidos de escritura, no H04. `PointSession.leave` (137–152), `_save_run` (184–190), `_expire` (200–209). **Cierre:** aviso y reintento o salida explícita sin persistencia, coherencia al reabrir.

### M09 · Medium · Configuración inicial confirma aunque falle el guardado
Temporal de ajustes bloqueado; emisión del botón primario lleva a portada sin aviso, setup_done=false de disco. `GameProfile.finish_setup` (24–26), `_apply_and_save` (70–72), `GameFlow._finish_setup` (127–129), `GameSettings.save` (70–79). `setup_reset_test` sí pasa 41 checks normales. **Cierre:** propagar error y permitir reintento; verificar configuración y reapertura.

### M11 · Medium · Tiempo corrupto bloquea reloj (nuevo; distinto del valor del puntaje)
Sonda de persistencia + sesión real: JSON de un primer desafío pendiente, sin reintentos, tiempo límite y restante 1e20, elapsed=0; control válido con tiempo normal menos 10 s. Esperado: límite de 170 s Fácil y 110 s Normal (según reglas), tiempo decreciente, texto no negativo. Actual:
| Modo | Control válido | Corrupto: límite/tiempo real | Reloj visible | tick(1) |
|---|---|---|---|---|
| Fácil | 170 s límite / 160 s restantes | 1e20 / 1e20 | -9223372036854775808 s | Sin cambio |
| Normal | 110 s límite / 100 s restantes | 1e20 / 1e20 | -9223372036854775808 s | Sin cambio |

Tres aserciones por modo fallan (6 en total), repetición independiente idéntica. No requiere alterar el código; archivos de prueba aislados, no avance del jugador. `PointRun.from_dict` (89–112) solo verifica finitud y no negatividad de tiempos; acepta un valor finito fuera de escala. `PointSession.start` (62–67) reutiliza el intento si coincide número de retos completados sin contrastar reglas. `PointRun.tick` (37–43) no consigue descontar por precisión del float; `SandClock.show_time` (56–64) convierte a entero y desborda el texto. GDD Tiempo y puntuación exige tiempo según formatos/modo/reintentos. Impacto: ante datos dañados el desafío puede jugarse con reloj detenido y negativo; no indica que una partida normal produzca este JSON. **Cierre:** validar el límite contra reglas y reintentos, normalizar o rechazar intento incompatible sin perder avance válido, verificar tiempos legítimos (también legados/extra por reintentos), finitud, límite y disminución real al cargar. Prueba de 1e20, ambos modos y controles válidos.

### L06 · Low · Referencias de audio al cerrar en Dummy
3/3 arranques normales headless exit 0 con 4 instancias Ogg y 1 recurso aún en uso. Tres cierres con música activa, exit 0: en 2/3 se repite aviso, 1/3 sin aviso; cierre controlado con stop explícito y espera, exit 0 sin aviso (1/1). El resultado intermitente aconseja no inferir una fuga creciente. `AudioManager.play_music` (120–156), `GameFlow` (433–437). El backend Dummy no es validación de dispositivo físico. **Cierre:** limpiar reproducción/tweens al salir, repetir cierres y perfil en dispositivo.

### L07 · Low · Ejemplo de comando del recorrido no coincide con el runner (nuevo)
`tests/journey/full_journey_test.gd:11` indica `python tools/run_qa.py --suite recorrido_facil_test --suite recorrido_normal_test`. La ejecución de ese comando (Python3) devuelve exit 2 antes de abrir/importar Godot: «Full playthroughs only run with --journey, when explicitly requested». `tools/run_qa.py:66-74` implementa correctamente la restricción y `tests/README.md:24-31` ya documenta `--journey`. Impacto: una persona o agente que copie el comentario no podrá ejecutar el recorrido incluso cuando Allan lo solicite. **Cierre:** ajustar comentario al comando con `--journey`, no relajar restricción del runner. No se ejecutó ningún recorrido completo como parte de esta comprobación.

## 4. Revalidación de todos los IDs

| ID | Severidad | Estado | Evidencia actual |
|---|---|---|---|
| H01 | High | Resuelto | P02: 11+1 y 12 válidos; 0/13/-1 rechazados; CountBaskets conserva 11+1, bandeja y devolución. count_share_flow_test 73 OK. |
| H02 | High | Resuelto | P03: cuatro piezas con distractor y cinco piezas válidas; destino imposible rechazado. scene_build_flow_test 87 OK; cinco zonas completadas en ambos modos. |
| H03 | High | Resuelto | P01: seis variantes de done corrupto en ambos modos, reanudación, guardado y recarga correctos (24 checks). progress_integrity_test 52 OK. |
| H04 | High | Resuelto | progress_integrity_test 52 OK (fallo de commit con acierto, salida, sello y carta; reintento y preservación del archivo). M08 es un caso distinto sin acierto/expiración. |
| M01 | Medium | Resuelto | choice_flow_test 82 OK; comprobaciones de tarjetas largas y geometría; 5 suites de contenido real 1605 OK; responsive_test 64 OK. Render físico no evaluado. |
| M02 | Medium | Resuelto | P07: áreas idénticas y centros iguales rechazados; solape intencional y propiedad del toque correctos. trivia_validation_test 39 OK. |
| M03 | Medium | Resuelto | P04: base y nulo rechazados. 83 recursos reales y 44 de laboratorio válidos e instanciados; trivia_validation_test 39 OK y expedición inválida no permite avanzar. |
| M04 | Medium | Resuelto | P05/P06: opciones vacías/espacios y palabras con dígitos, signos o emoji rechazadas; tildes/ñ válidas. trivia_validation_test 39 OK. |
| M05 | Medium | No aplica | No aplica: 75 retos reales, 17 formatos activos, sin Pareo ni Elige todas; instrucciones vigentes los limitan a textos. pairing_flow_test 52 OK, select_all_flow_test 62 OK. |
| M06 | Medium | Resuelto | Importación y runner headless: 40/40 suites, 4338 OK/0 fallos local y CI; logs de las 40 suites del artefacto 17988453323 verificados. Capturas se omiten nativamente; 2 recorridos completos excluidos por instrucción expresa. |
| M07 | Medium | No resuelto | Reproducido ambos modos: 450 válido; 451 y 999999 aceptados como récord; progreso válido intacto. Parcial 999999+999999 acepta 1999998. Cinco fallos del arnés anterior repetidos. |
| M08 | Medium | No resuelto | Reproducido con .tmp bloqueado: 10 s/2 errores, salida sin aviso ni datos persistidos; expiración de 1 reto deja disco=1/memoria=0 sin aviso. Dos fallos dirigidos repetidos. |
| M09 | Medium | No resuelto | Reproducido: ajustes .tmp bloqueado, ¡Listo! confirma y lleva a portada, setup_done=false en disco y ningún aviso. setup_reset_test 41 OK en condiciones normales. |
| M10 | Medium | Resuelto | Corregido en de2e423: _wait_clock_start espera narración y escudo, toca el reto si no empezó. Suite original local y CI 84/84, exit 0 sin errores; 4338 OK en batería. Reloj con lectura simulada y sin lectura probados. |
| M11 | Medium | No resuelto | Sonda real en ambos modos: tiempo 1e20 s con 0 reintentos aceptado; reloj muestra -9223372036854775808 s y tick(1) no descuenta. Controles legítimos 170/110 s OK. 6 fallos, repetidos aisladamente. |
| L01 | Low | Resuelto | 19 suites de laboratorio ejecutadas con directorios de usuario individuales: 1283 OK, 0 fallos; guardia de aislamiento y rutas por prueba vigentes. |
| L02 | Low | Resuelto | GameProfile 144 líneas (preferencias, persistencia); PointPause y vistas separadas; GameFlow 727 líneas, coordina pantallas/señales. game_flow_test 271, difficulty_test 72, dialogue_test 59 OK. Vigilar crecimiento sin reabrir por tamaño. |
| L03 | Low | Resuelto | Comentario PointSession 3-8 y 135-136 distingue acierto/Continuar/salida; progress_integrity_test 52 y point_flow_test 72 OK. |
| L04 | Low | Resuelto | Banco vigente sigue unificado: 75 lógicos, 67 compartidos y 8 variantes=83 recursos; 45 dinámicos, 30 clásicos. Planificación y README coinciden; 5 suites de contenido 1605 OK. |
| L05 | Low | Resuelto | PENDIENTES ahora dice «17 en uso» (línea 18) y pide todos los formatos (45, 71), sin limitar a 12; 17 activos, 21 registrados corroborados con banco. Pruebas físicas siguen pendientes. |
| L06 | Low | No resuelto | Tres arranques exit 0 con 4 instancias Ogg y 1 recurso en uso. Cierre explícito con música activa: 2/3 repiten aviso; con stop y espera: 0/1. Intermitente en Dummy, no demuestra fuga sostenida. |
| L07 | Low | No resuelto | Comando de la línea 11 con --suite recorrido_facil_test --suite recorrido_normal_test termina exit 2 antes de iniciar Godot: falta --journey. README correcto. |

**Cierre de M10:** código corregido en de2e423: `_wait_clock_start()` espera narración y escudo, envía un toque si no comenzó. Las comprobaciones de reloj con lectura simulada y sin lectura (score_test:96–124) pasan, y todas las rutas de expiración, repetición y guardado retornan 84/84 sin error local ni CI. Revalidación directa del criterio de cierre, sin adaptar harness ni aserciones. No se certifica el audio real ni TTS físico. Transiciones: 1 resuelto, 2 nuevos, 0 reabiertos. El registro acumulado conserva los IDs y fechas.

## 5. Límites y próximos pasos

- No disponible servidor gráfico local: DISPLAY/WAYLAND ausentes, Xvfb no instalado, Xorg con dummy intentado nuevamente, exit 1 por sockets. No se inspeccionaron capturas gráficas ni dispositivos físicos; el runner omite capturas en headless. No hay plantillas Web instaladas ni se exportó/subió PWA, Android o iOS. No se evaluaron rendimiento, voz audible, lip sync, persistencia offline del navegador ni contenido doctrinal en profundidad.
- La exclusión de los dos recorridos completos responde a decisión expresa de Allan documentada en docs/CLAUDE.md y README, no a bloqueo de Godot. No se modifican workflows ni se programan nuevas automatizaciones.
- Priorizar robustez de persistencia y validación (M07, M08, M09, M11); después L06 y L07. Mantener los 40 tests verdes.
- [Registro maestro](SEGUIMIENTO_QA.md) · [Hoja de seguimiento](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit).

## Apéndice de reproducción (manual, sin modificar el juego)

Una vez sincronizado el código y con Godot 4.8, ejecutar el runner original. Mantener la ruta de datos aislada, comprobar la importación limpia y revisar logs; no añadir `--journey` sin petición explícita. Para repetir P01–P07 y las demás sondas, utilizar sin cambios el arnés del [informe del 26](AUDITORIA_QA_2026-12-26.md#apéndice-arnés-reproducible-de-la-corrida-06), regenerando manifiestos con git ls-files sobre el SHA actual. El nuevo arnés M11, SHA256 `47faf68a37526f4e40c708903bb8afaf5330656c9b28fe16f98b9a4e03fc19cd`, se adjunta completo.

```sh
mkdir -p qa_probe
# Guardar los dos archivos a continuación en qa_probe/ de una copia temporal ya importada.
XDG_DATA_HOME="$PWD/../time-user" timeout 60 godot --headless --audio-driver Dummy --path "$PWD" res://qa_probe/time_integrity.tscn -- "--qa-user-root=$PWD/../time-user"
# Repetir con time-retry-user como directorio independiente.
```

`qa_probe/time_integrity.tscn`:

```ini
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://qa_probe/time_integrity.gd" id="1"]
[node name="TimeIntegrity" type="Node"]
script = ExtResource("1")
```

`qa_probe/time_integrity.gd`:

```gdscript
extends FlowTestBase
const EXP: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const SESS: PackedScene = preload("res://scenes/point/point_session.tscn")

func _run() -> void:
	PromptNarrator.is_enabled = false
	var rules := ScoringRules.load_default()
	var level := EXP.get_level(0)
	var key := ExpeditionProgress.point_key(level, 0)
	for mode in Difficulty.ALL:
		var store := ProgressStore.for_difficulty(mode, "user://qa27_time_%s.json")
		var point := level.get_point_for(0, mode)
		var expected := rules.get_point_seconds(point, mode, 0, 0)
		for invalid in [false, true]:
			var run := PointRun.begin(rules, point, mode)
			run.time_left -= 10.0
			run.elapsed = 10.0
			var payload := run.to_dict()
			if invalid:
				payload.time_limit = 1.0e20
				payload.time_left = 1.0e20
				payload.elapsed = 0.0
			var f := FileAccess.open(store.path, FileAccess.WRITE)
			f.store_string(JSON.stringify({"version":6, "points":{}, "scores":{"best":{}, "runs":{key:payload}}}))
			f.close()
			var progress := store.load_progress(EXP.levels)
			var session := SESS.instantiate() as PointSession
			add_child(session)
			session.timer_enabled = true
			session.start(level, 0, progress, store)
			await _frames()
			var actual := session.get_run()
			var before := actual.time_left
			var clock_text := session.get_clock().get_text()
			print("TIME ", mode, " invalid=", invalid, " expected=", expected, " actual_limit=", actual.time_limit, " remaining=", before, " clock=", clock_text)
			_check(is_equal_approx(actual.time_limit, expected) and (invalid or is_equal_approx(before, expected-10.0)), "M11 %s %s time limit rule" % [mode, invalid])
			actual.tick(1.0)
			_check(actual.time_left < before, "M11 %s %s countdown moves" % [mode, invalid])
			var displayed := clock_text.get_slice(" ",0)
			_check(displayed.is_valid_int() and displayed.to_int() >= 0 and displayed.to_int() <= ceili(expected), "M11 %s %s visible clock within range (%s)" % [mode,invalid,clock_text])
			session.queue_free()
			await _frames()
			store.clear()
	PromptNarrator.stop()
	_run_finished = true
```

L06: script y escena de [informe del 26](AUDITORIA_QA_2026-12-26.md), repetir arranques con `--headless --audio-driver Dummy --verbose --quit-after 180` y cierre con música activa y con `--stop-audio`, cada caso con XDG independiente; inspeccionar `Leaked instance:` y `Resource still in use:`. L07: ejecutar solo la invocación que el comentario preexistente indica, que falla en el parser y no abre Godot. No corregir el juego ni publicar los scripts temporales en main.
