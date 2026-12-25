# Auditoría técnica QA · EBV 2026 — 25 de diciembre de 2026

## 1. Identificación y dictamen

- Ejecución 05 manual, solicitada tras no ejecutarse automáticamente la corrida programada. Fecha local: 2026-12-25 (Panamá).
- Repositorio `allanbts17/ebv-2026`; rama permanente `qa/audit`. Main auditado: [`02c3b03540710c6b204712c94984ba022c0563bc`](https://github.com/allanbts17/ebv-2026/commit/02c3b03540710c6b204712c94984ba022c0563bc) («feat(agua): ilustrar el árbol y ponerlo por delante de las losetas»). Anterior: `786c6fc420ae5086a3e2dc968812abe0e3cda172`.
- Sincronización por [PR #4](https://github.com/allanbts17/ebv-2026/pull/4) de main hacia qa/audit, sin reset ni force push: [`181c790fe89b3320b9401c61dc9771dd39e2582f`](https://github.com/allanbts17/ebv-2026/commit/181c790fe89b3320b9401c61dc9771dd39e2582f). Comparación: 0 commits de atraso frente a main, diferencias únicamente en 5 documentos históricos QA. Main no se modificó.
- Referencias vigentes: CLAUDE.md, DESIGN.md, GDD, planificación unificada, PENDIENTES, BITACORA, README de contenido. Se revisó la migración de contenido, nomenclatura y puntuación, además de correcciones históricas.
- Entornos: Godot 4.8.stable.official.6b1d9928d local Linux, copia limpia por `git archive` del SHA exacto de main verificado contra GitHub, y Godot 4.8 Linux en CI sobre el SHA sincronizado. No se usaron las fuentes desactualizadas del proyecto; el fetch directo al remoto falló por TLS, pero había una copia local exacta y limpia comprobada.

**Dictamen:** regresión verde (35/35, 3835 verificaciones por ejecución, local y CI concordantes), 451 recursos cargan. Dos fallos funcionales nuevos se reproducen con entradas adversas (puntaje guardado y persistencia de errores/tiempo) y se identifica una inconsistencia documental de cobertura. La deuda L04 queda cerrada. No equivale a certificación visual ni de publicación.

| Estado acumulado | High | Medium | Low | Total |
|---|---:|---:|---:|---:|
| No resuelto | 0 | 2 | 1 | 3 |
| Resuelto | 4 | 5 | 4 | 13 |
| Reabierto | 0 | 0 | 0 | 0 |
| Pendiente de verificación | 0 | 0 | 0 | 0 |
| No aplica | 0 | 1 | 0 | 1 |
| Total | 4 | 8 | 5 | 17 |

## 2. Cinco categorías de pruebas

| Categoría | Ejecución y evidencia |
|---|---|
| Unitarias | Sondas nuevas fuera del código de producción sobre AttemptTracker, CountBaskets, OrderSlots, PairingBoard, SceneSearchProgress, SealedLetter, MemoryBoard, reglas de tiempo/puntuación y validaciones. Reproducciones P01–P07 reconstruidas del informe original, todas corregidas. |
| Integración | Carga de la expedición real y fábrica de los 83 recursos físicos de los 75 retos, más 44 ejemplos del laboratorio (27 clásicos ampliados + 17 dinámicos); validación/instanciación independiente. Guardado, recarga, reintento, modos, puntuación y carta. |
| Funcionales y casos límite | 5 suites de expedición (1605 comprobaciones); 150 recorridos de reto (75 × 2 modos), solución por clic/arrastre y comprobaciones de composición en retrato/ancho. Dinámicos, ayuda, pausa, desbloqueos, narraciones, reintento y puntuación. Sondas adicionales de 5 tableros de agua (solución aplicada), 5 candados, JSON corrupto y fallo de guardado. Dos fallos adversos M07/M08. |
| Regresión | `python3 tools/run_qa.py --godot /usr/local/bin/godot --workers 3` local y el workflow Godot QA, sin cambiar tests. 35/35, 3835 OK, 0 fallos, todos exit 0 en cada corrida. No sumar recuentos duplicados. |
| Análisis estático y calidad | 451 cargas directas de ResourceLoader sobre lista de archivos versionados: 200 GDScript, 91 escenas .tscn, 160 recursos .tres, 0 fallos de carga. Revisión de código de persistencia, score, registro de formatos, guardas, aislamiento, documentación, contenido y arquitectura. No se midió cobertura de líneas ni memoria ni se ejecutó linter externo. |

El runner informó errores durante la primera importación limpia tanto local como en CI; la segunda importación pasó y no produjo esos errores. Arranque independiente: `godot --headless --path <snapshot> --quit-after 120`, con datos de usuario aislados, finalizó con código 0 y sin errores. Se probaron todos los suites descubiertos; los errores de escritura/log inducidos por las pruebas adversas son esperados y no representan errores de script. CI [run 51734115042](https://github.com/allanbts17/ebv-2026/actions/runs/51734115042), job [159929676206](https://github.com/allanbts17/ebv-2026/actions/runs/51734115042/job/159929676206), artefacto [godot-qa-logs 17828132373](https://github.com/allanbts17/ebv-2026/actions/runs/51734115042/artifacts/17828132373), 112157 bytes, confirmado para el SHA sincronizado. Se leyeron los pasos, resultado y log del job; el artefacto conserva los logs individuales (metadatos verificados).

### 2.1 Regresión detallada (idénticos conteos local y CI)

| Suite en tests/ | OK | Fallos | Exit |
|---|---:|---:|---:|
| `content/contenido_nivel_1_test.tscn` | 331 | 0 | 0 |
| `content/contenido_nivel_2_test.tscn` | 333 | 0 | 0 |
| `content/contenido_nivel_3_test.tscn` | 307 | 0 | 0 |
| `content/contenido_nivel_4_test.tscn` | 327 | 0 | 0 |
| `content/contenido_nivel_5_test.tscn` | 307 | 0 | 0 |
| `game/auxiliary_test.tscn` | 105 | 0 | 0 |
| `game/debug_mode_test.tscn` | 37 | 0 | 0 |
| `game/dialogue_test.tscn` | 64 | 0 | 0 |
| `game/difficulty_test.tscn` | 72 | 0 | 0 |
| `game/game_flow_test.tscn` | 266 | 0 | 0 |
| `game/progress_integrity_test.tscn` | 52 | 0 | 0 |
| `game/score_screens_test.tscn` | 43 | 0 | 0 |
| `game/score_test.tscn` | 79 | 0 | 0 |
| `game/sealed_letter_test.tscn` | 165 | 0 | 0 |
| `game/trivia_validation_test.tscn` | 41 | 0 | 0 |
| `lab/choice_flow_test.tscn` | 82 | 0 | 0 |
| `lab/count_share_flow_test.tscn` | 73 | 0 | 0 |
| `lab/dialogue_flow_test.tscn` | 48 | 0 | 0 |
| `lab/dialogue_script_test.tscn` | 142 | 0 | 0 |
| `lab/fill_blank_flow_test.tscn` | 37 | 0 | 0 |
| `lab/lab_game_test.tscn` | 29 | 0 | 0 |
| `lab/new_action_flow_test.tscn` | 94 | 0 | 0 |
| `lab/new_mechanism_flow_test.tscn` | 62 | 0 | 0 |
| `lab/new_puzzle_flow_test.tscn` | 45 | 0 | 0 |
| `lab/pairing_flow_test.tscn` | 52 | 0 | 0 |
| `lab/point_flow_test.tscn` | 72 | 0 | 0 |
| `lab/scene_build_flow_test.tscn` | 87 | 0 | 0 |
| `lab/scene_search_flow_test.tscn` | 65 | 0 | 0 |
| `lab/select_all_flow_test.tscn` | 62 | 0 | 0 |
| `lab/spot_difference_flow_test.tscn` | 67 | 0 | 0 |
| `lab/story_order_flow_test.tscn` | 49 | 0 | 0 |
| `lab/what_would_you_do_flow_test.tscn` | 115 | 0 | 0 |
| `lab/who_is_flow_test.tscn` | 44 | 0 | 0 |
| `lab/word_order_flow_test.tscn` | 57 | 0 | 0 |
| `ui/theme_test.tscn` | 24 | 0 | 0 |
| **Total: 35 suites** | **3835** | **0** | **0 todas** |

- Contenido: 5 suites, 1605 OK; juego: 10, 924 OK; laboratorio: 19, 1282 OK; UI: 1, 24 OK.
- Comparación con corrida 04: 32/32 → 35/35; 3446 → 3835 comprobaciones OK (+389). El aumento corresponde a la ampliación de pruebas y contenido, no a una métrica de cobertura.

### 2.2 Sondas independientes y carga estática

500 comprobaciones suplementarias: **498 OK, 2 fallos** (M07, M08). No se suman a regresión ni a las 451 cargas. Se ejecutaron en `SceneTree` sobre el mismo snapshot, con `XDG_DATA_HOME` exclusivo verificado y archivos temporales. El script original de las 99 sondas del día 22 no está versionado; se reconstruyeron las siete reproducciones P01–P07, modelos normales y fábrica y se amplió al contenido actual. Las dos pruebas dirigidas S08/S09 se revalidaron con las suites dedicadas del repositorio (guardado con acierto y geometría de tarjeta larga). No se afirma identidad literal de la batería histórica. El arnés de instanciación fuera de árbol emitió avisos de objetos/RID al cerrar; no se atribuyen a fuga de producción ni se declara medición de memoria.

| Sonda histórica | Resultado actual |
|---|---|
| P01 (H03) | done=999/negativo/fracción/texto/nulo/desbordamiento saneados en los dos modos, nuevo avance posible. |
| P02 (H01) | 11+1 válido, 12 válido, 0/13/-1 rechazados, estado de canastas correcto. |
| P03 (H02) | 4 piezas con distractor y 5 piezas admitidas; destino imposible rechazado. |
| P04 (M03) | Recurso genérico y nulo rechazados por fábrica. |
| P05 (M04) | Opción vacía o solo espacios rechazada; texto válido con tilde admitido. |
| P06 (M04) | Signos, cifras, espacios, emoji rechazados; ñ, ü y tildes admitidas. |
| P07 (M02) | Rectángulos idénticos/centro igual rechazados; solape intencional con prioridad pequeña válido. |
| S08 (H04) | Commit fallido no altera memoria ni disco y recupera con reintento; suite progress_integrity y score_test comprueban UI antes de avanzar. M08 es un caso distinto. |
| S09 (M01) | choice_flow_test incluye textos históricos largos con acierto/error en ambos tamaños; 5 suites de contenido verifican geometría. Render físico pendiente. |

Comprobaciones del banco: 67 retos usan el mismo recurso en los dos modos, 8 tienen variantes (5 rompecabezas y 3 diferencias); 83 archivos físicos, 75 retos lógicos. 45 dinámicos (60%), 30 clásicos (40%); 17 formatos activos, 21 registrados. Los 9 dinámicos aparecen cinco veces cada uno. Todos los 75 pares de consignas/pistas/explicaciones/modo coherentes entre archivos. Las sondas prueban estructura y recursos, no certifican interpretación o exactitud bíblica.

## 3. Nuevos hallazgos y criterios de cierre

### M07 · Medium · Puntaje guardado imposible se acepta como récord
**Confirmado por ejecución.** `scripts/scoring/score_book.gd:6,18-22,46-70,78-81` admite enteros hasta un millón y filtra claves por progreso, no por máximo de cada desafío; `scripts/progress/expedition_progress.gd:221-224,310-337` utiliza ese puntaje. El GDD (Tiempo y puntuación) fija 100+50 como máximo por reto; `scripts/scoring/scoring_rules.gd:78-79` calcula 450 para 3 retos.
- Reproducción aislada: escribir un JSON válido con `points[key] = {"done":0,"completed":true}` y `scores = {"best":{key:999999},"runs":{}}`, donde key es `ExpeditionProgress.point_key(expedition.levels[0],0)`. Abrir con `ProgressStore.load_progress(expedition.levels)`; consultar `get_point_score` y `get_total_score`.
- Salida observada: `IMPOSSIBLE_SCORE observed=999999 max=450 total=999999`. La prueba esperaba un máximo de 450; falla.
- Impacto: archivo semánticamente dañado falsea puntos, estrellas y rango; el récord no podrá superarse legítimamente. No reproduce bloqueo del avance, por eso Medium y no H03 reabierto.
- Cierre: validar máximos por desafío (y coherencia de scores parciales/bonos) al cargar y registrar, preservar progreso válido; casos 450, 451, 999999 y datos parciales incompatibles.

### M08 · Medium · Fallo de guardado al salir de reto no resuelto pierde tiempo y errores
**Confirmado por ejecución.** `PointSession.leave()` (`scenes/point/point_session.gd:120-135`) llama `_save_run()` si no hay acierto; éste (167-173) actualiza memoria si falla commit y permite salir sin aviso. El GDD línea 25 establece que salir conserva tiempo y errores.
- Reproducción aislada: ProgressStore propio y progreso vacío previamente guardado; abrir PointSession real con reloj, asignar run.time_left=10 y mistakes=2 sin resolver, crear directorio `<ruta guardado>.tmp` para inducir error de escritura, llamar `leave()` y recargar desde disco.
- Salida observada: `UNSOLVED_EXIT observed exit=true dialog=false durable_run=false`. El avance del último acierto no se destruye; desaparecen tiempo/errores no persistidos al cerrar y reabrir. 
- Impacto: pérdida de estado del intento e inconsistencia del contrato antitrucos tras error de almacenamiento; distinto de H04 original (avance con acierto, sellos/carta), cuya corrección se conserva.
- Cierre: mostrar aviso/reintento o permitir salir explícitamente sin guardar; probar salida antes de acierto con fallo, recarga, conservar tiempo/errores, y revisar la rama análoga de expiración (riesgo por inspección, no reproducida aquí).

### L05 · Low · Checklist de revisión de pantallas/dispositivos conserva 12 formatos
**Confirmado documentalmente.** `docs/PENDIENTES.md:93,136` limita repasos de todas las pantallas y dispositivos a 12 formatos. El registro reconoce 21 (12 clásicos y 9 nuevos); la expedición usa 17. La sección dinámica (39-45) sí identifica los 9 nuevos, por lo que no significa que falten automáticamente pruebas.
- Impacto: riesgo de omisión de formatos en la revisión manual y en dispositivos reales.
- Cierre: explicitar los 17 formatos activos (8 clásicos + 9 dinámicos) y los 4 clásicos fuera de la expedición; ajustar checklist de pantallas, celulares y laboratorio. No se cambian los documentos de producción en esta auditoría.

## 4. Revalidación del registro acumulado

| ID | Severidad | Estado | Evidencia de esta ejecución |
|---|---|---|---|
| H01 | High | Resuelto | P02 independiente: reparto 11+1 válido, 12 válido y 0/13/-1 rechazados; estado de canastas correcto. count_share_flow_test 73 OK. El guion unificado ya no exige el antiguo 11+1, pero la capacidad sigue verificada. |
| H02 | High | Resuelto | P03 independiente: cuatro piezas con distractor y cinco piezas válidas; destino imposible rechazado. scene_build_flow_test 87 OK; cinco zonas reales completadas en ambas modalidades. |
| H03 | High | Resuelto | P01 independiente: done=999, negativo, fraccionario, texto, nulo y desbordamiento descartados en ambos modos; avance posterior y reapertura. progress_integrity_test 52 OK. |
| H04 | High | Resuelto | Reproducción original de acierto/avance: progress_integrity_test 52 OK y score_test 79 OK; fallo inducido de commit conserva memoria/disco y reintento correcto. Nuevo caso de salida sin acierto se registra aparte como M08. |
| M01 | Medium | Resuelto | choice_flow_test 82 OK, incluidas tarjetas largas en vertical/ancho con error y acierto; 5 suites de contenido real (1605 OK). Render físico no evaluado. |
| M02 | Medium | Resuelto | P07 independiente: rectángulos idénticos y centros coincidentes rechazados, solape intencional con prioridad pequeña y región grande alcanzable. trivia_validation_test 41 OK y contenido real validado. |
| M03 | Medium | Resuelto | P04 independiente: recurso base y nulo rechazados; 83 recursos reales y 44 ejemplos de laboratorio válidos con fábrica; trivia_validation_test 41 OK, expedición inválida no permite avanzar. |
| M04 | Medium | Resuelto | P05/P06 independientes: opciones vacías y espacios, palabras con signos/cifras rechazados; tildes y ñ admitidas. trivia_validation_test 41 OK. |
| M05 | Medium | No aplica | No aplica: GDD vigente excluye Pareo y Elige todas de los 75 retos reales; docs/CLAUDE.md define ambos solo texto. Fábrica y suites de laboratorio siguen disponibles. |
| M06 | Medium | Resuelto | Godot 4.8 local y CI: 35/35 suites, 3835 OK en cada ejecución, exit 0. Importación inicial con errores de caché, segunda limpia; runner aislado y artefacto godot-qa-logs 17828132373. |
| M07 | Medium | No resuelto | Sonda JSON con primer desafío completado y best=999999: carga 999999, máximo del desafío 450. Total inválido y récord inalcanzable en juego normal; sin modificar avance legítimo. |
| M08 | Medium | No resuelto | Sonda PointSession: 10 s, 2 errores, .tmp bloqueado, leave() emite salida, no abre diálogo y recarga sin intento. Persistencia del nuevo sistema de puntos; no es el antiguo caso de acierto H04. |
| L01 | Low | Resuelto | LabFlowTest mantiene rutas por prueba; runner comprueba user:// aislado. 19 suites de laboratorio, 1282 OK sin colisiones observadas. |
| L02 | Low | Resuelto | GameProfile gestiona ajustes, persistencia, sellos/carta y diálogo; GameFlow 509 líneas, coordinación. game_flow_test 266 OK, difficulty_test 72 y dialogue_test 64. |
| L03 | Low | Resuelto | Comentario PointSession describe Continuar y confirmar salida con acierto; progress_integrity_test 52 OK, point_flow_test 72 OK. |
| L04 | Low | Resuelto | Planificación, GDD, CLAUDE, README y bitácora coinciden con banco operativo. Sondas: 75 retos lógicos, 67 compartidos y 8 variantes (83 archivos), 9 dinámicos × 5 = 45; 5 suites de contenido pasan en ambos modos. Cobertura documental de dispositivos se registra aparte L05. |
| L05 | Low | No resuelto | PENDIENTES líneas 93 y 136 piden todos los 12 formatos, pero se cuentan 17 activos y 21 registrados. La sección dinámica sí reconoce los 9 nuevos; no se evidencia omisión de pruebas automatizadas. |

## 5. Límites y próximos pasos

- No hubo Xvfb, DISPLAY ni Wayland en el entorno local; no se hicieron capturas/render físico, pruebas de exportación PWA/Android/iOS, interacción táctil en teléfonos reales, voz audible/lip sync ni pruebas de rendimiento sostenido. La geometría headless no sustituye esa evaluación. Estos pendientes no se cuentan como aprobados.
- No se evaluó exhaustivamente exactitud doctrinal/bíblica o pedagogía de consignas y opciones. La revisión humana de los 75 retos sigue indicada en PENDIENTES.
- Prioridad recomendada: corregir M07/M08 con pruebas de regresión de persistencia y puntajes, actualizar checklist L05, completar revisión visual y dispositivos antes de publicar. No se corrigió el juego ni se modificó main.
- La hoja de seguimiento se actualizó y se verificó por lectura nativa: los 17 IDs y sus 12 columnas coinciden con el registro maestro; se preservaron los registros históricos, las 8 reglas condicionales y las 7 filas congeladas. Los tres hallazgos nuevos se añadieron al final para preservar el orden de las filas anteriores. Se mantuvieron los permisos existentes.
- [Registro acumulado](SEGUIMIENTO_QA.md) · [Hoja de seguimiento](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit).
