# Auditoría técnica QA · EBV 2026 — 26 de diciembre de 2026

## 1. Identificación y dictamen

- Fecha local 2026-12-26 (Panamá), ejecución 06 manual solicitada después de la corrida automática incompleta. Se completó la auditoría técnica disponible, no la certificación visual/de dispositivos.
- Repositorio `allanbts17/ebv-2026`; rama permanente `qa/audit`. Main anterior: `02c3b03540710c6b204712c94984ba022c0563bc`; HEAD vigente comprobado: [`00c621d10b116c7e70106639055d9cb9466c57f5`](https://github.com/allanbts17/ebv-2026/commit/00c621d10b116c7e70106639055d9cb9466c57f5), «test(ui): probar el aviso de botón bloqueado dentro de los retos».
- Integración normal desde main hacia qa/audit por [PR #5](https://github.com/allanbts17/ebv-2026/pull/5), 42 commits, merge [`09e92644362e80d9f5a895d97dc782a8c2a64514`](https://github.com/allanbts17/ebv-2026/commit/09e92644362e80d9f5a895d97dc782a8c2a64514). Comparación 0 commits de atraso; solo seis documentos QA previos diferenciaban las ramas. Clone local exacto del merge y comparación Git de árbol sin los informes: cero cambios de código frente a main. No se modificó main, no se corrigió juego ni se crearon ramas.
- Cambios desde auditoría 05: 479 archivos, +9523/-2052 líneas. Se añadieron música y efectos, voces grabadas de los 75 retos y carta, temporizador iniciado por lectura/primer toque, configuración inicial, borrado seguro de avance, ajustes de audio, SafeFile, panoramas y efectos de mapas, adaptación ancha, aviso de botón bloqueado, modo debug desactivado. Se consultaron CLAUDE.md, docs/CLAUDE.md, DESIGN.md, GDD, PENDIENTES, BITACORA, planificación y README de contenido del HEAD.
- Entornos: Godot 4.8.stable.official.6b1d9928d local Linux y CI Ubuntu. Clone HTTPS con CA del entorno (el intento inicial sin CA falló); archivos de usuario independientes, runner sin editar, modo headless sin audio audible. Pruebas dirigidas con Dummy, timeout y datos de usuario aislados.

**Dictamen:** regresión **no verde**: 39/40 suites, 4319 OK y 13 fallos cada ejecución local y CI; los 13 pertenecen a score_test. Diagnóstico independiente, conservando aserciones y arrancando por toque si no hay voz, obtiene 84/84 OK: indica un defecto del fixture/test dependiente de disponibilidad de TTS, no demuestra un defecto del temporizador en gameplay normal. 645/653 sondas independientes; 8 fallos reproducen M07, M08 y M09. 473 cargas estáticas correctas. Se detecta además M10 y un riesgo Low de liberación de audio L06. L05 cierra. No se deben publicar cambios del juego dando por verde la regresión original.

| Estado | High | Medium | Low | Total |
|---|---:|---:|---:|---:|
| No resuelto | 0 | 4 | 1 | 5 |
| Resuelto | 4 | 5 | 5 | 14 |
| Reabierto | 0 | 0 | 0 | 0 |
| Pendiente de verificación | 0 | 0 | 0 | 0 |
| No aplica | 0 | 1 | 0 | 1 |
| Total | 4 | 10 | 6 | 20 |

## 2. Cinco categorías de pruebas

| Categoría | Resultado |
|---|---|
| Unitarias | Sondas de AttemptTracker, CountBaskets, OrderSlots, PairingBoard, SceneSearchProgress, SealedLetter, MemoryBoard, ScoringRules y validadores de datos. P01–P07 originales reconstruidas, sanas. |
| Integración | 83 recursos reales (75 retos lógicos) y 44 ejemplos del laboratorio validan e instancian con fábrica. 75 pares de modos comparten textos, tiempos Fácil > Normal, archivos de narración presentes, música de las cinco zonas localizada por ruta. Save/load y reintento de progreso, reset y ajustes. |
| Funcionales y casos límite | 150 recorridos de reto en cinco zonas y dos modos (1605 comprobaciones), 75 pares de modos independientes; solución de los 5 tableros de agua y 5 candados empiezan no resueltos. Pruebas de pausa, doble toque, pistas, cronometrado y opciones, setup y reset, carta, pantalla ancha. Fallos adversos en puntaje/guardado/ajustes. |
| Regresión | `python3 tools/run_qa.py --godot /usr/local/bin/godot --workers 3` sin modificar código local y workflow Godot QA sobre merge exacto. 39/40, 4319 OK, 13 fallos, runner exit 1 en ambos. score_test reejecutado por separado: mismo exit 13; diagnóstico separado 84 OK, exit 0. |
| Estático/calidad | 216 scripts .gd, 97 escenas .tscn, 160 recursos .tres = 473 cargas OK, cero fallos; importación inicial reportó errores de caché y la segunda fue limpia. Arranque aislado exit 0; advertencias de 4 objetos de audio y 1 recurso al cerrar (L06). Revisión estática focalizada en persistencia, score, ajustes, audio, UI/señales, composición, documentación y arquitectura. |

### 2.1 Regresión detallada — local y CI concordantes

| Suite en tests/ | OK | Fallos | Exit |
|---|---:|---:|---:|
| `content/contenido_nivel_1_test.tscn` | 331 | 0 | 0 |
| `content/contenido_nivel_2_test.tscn` | 333 | 0 | 0 |
| `content/contenido_nivel_3_test.tscn` | 307 | 0 | 0 |
| `content/contenido_nivel_4_test.tscn` | 327 | 0 | 0 |
| `content/contenido_nivel_5_test.tscn` | 307 | 0 | 0 |
| `game/auxiliary_test.tscn` | 120 | 0 | 0 |
| `game/debug_mode_test.tscn` | 3 | 0 | 0 |
| `game/dialogue_test.tscn` | 59 | 0 | 0 |
| `game/difficulty_test.tscn` | 72 | 0 | 0 |
| `game/game_flow_test.tscn` | 271 | 0 | 0 |
| `game/progress_integrity_test.tscn` | 52 | 0 | 0 |
| `game/score_screens_test.tscn` | 43 | 0 | 0 |
| `game/score_test.tscn` | 65 | 13 | 13 |
| `game/sealed_letter_test.tscn` | 164 | 0 | 0 |
| `game/setup_reset_test.tscn` | 41 | 0 | 0 |
| `game/trivia_validation_test.tscn` | 39 | 0 | 0 |
| `lab/choice_flow_test.tscn` | 82 | 0 | 0 |
| `lab/count_share_flow_test.tscn` | 73 | 0 | 0 |
| `lab/dialogue_flow_test.tscn` | 48 | 0 | 0 |
| `lab/dialogue_script_test.tscn` | 142 | 0 | 0 |
| `lab/fill_blank_flow_test.tscn` | 37 | 0 | 0 |
| `lab/lab_game_test.tscn` | 29 | 0 | 0 |
| `lab/new_action_flow_test.tscn` | 94 | 0 | 0 |
| `lab/new_mechanism_flow_test.tscn` | 63 | 0 | 0 |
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
| `ui/juice_fx_test.tscn` | 65 | 0 | 0 |
| `ui/map_ambient_test.tscn` | 191 | 0 | 0 |
| `ui/responsive_test.tscn` | 64 | 0 | 0 |
| `ui/theme_test.tscn` | 24 | 0 | 0 |
| `ui/visual_polish_test.tscn` | 158 | 0 | 0 |
| **Total** | **4319** | **13** | **39/40 aprobadas; runner 1** |

Por grupo: contenido 5/5, 1605 OK; juego 10/11, 929 OK, 13 fallos; laboratorio 19/19, 1283 OK; UI 5/5, 502 OK. Historial 35/35 y 3835 OK → 39/40 y 4319 OK; +5 suites, +484 checks exitosos, no es métrica de cobertura. Dos ejecuciones no se suman.

**Evidencia CI**: [run 51901523321](https://github.com/allanbts17/ebv-2026/actions/runs/51901523321), [job 160465865734](https://github.com/allanbts17/ebv-2026/actions/runs/51901523321/job/160465865734). Job terminó failure, paso regresión exit 1, upload success. Descargado [artefacto godot-qa-logs 17894266809](https://github.com/allanbts17/ebv-2026/actions/runs/51901523321/artifacts/17894266809) (129109 bytes); digest SHA256 `5f779bf87b30d83cc05250c1c796fd0964679e81d3169dd0389d1963089cdcdb` comprobado. Inspección de sus 40 suite.log: 4319 líneas OK, 13 FALLA, única suite roja score_test, exactamente los mismos fallos local/CI. Se comprobaron logs de job y artefacto, no solo el estado.

### 2.2 Sondas independientes, verificación estática y banco

- 653 aserciones independientes: 645 OK, 8 FALLA, exit 8, sin errores de script. No sumarlas a la regresión ni a las cargas estáticas. Fallos: M07 (5), M08 (2), M09 (1). Sondas de fábrica y modelos, corrupción JSON, límites, modos, archivos de audio, tiempo y escritura adversa. Los avisos de escritura fueron inducidos intencionalmente sobre archivos propios. El arnés de vistas instanciadas fuera del árbol también emite avisos de limpieza; no confundirlos con el caso de cierre de juego L06.
- P01: seis valores corruptos en los dos modos (24 checks sobre recuperación y recarga); P02: 11+1/12 válidos y 0/13/-1 rechazados, canastas correctas; P03: distractores y cinco piezas válidas, destino imposible rechazado; P04: datos base/nulos rechazados por fábrica; P05: opciones vacías/espacios rechazadas; P06: palabras no válidas rechazadas y acentos aceptados; P07: zonas idénticas/centro igual rechazadas, solape intencional consistente. S08 revalidado por progress_integrity_test 52 OK (incluye acierto/commit/sellos/carta). S09 revalidado por choice_flow_test 82 OK y geometría de contenido. El script original de 99 checks del 22 no estaba versionado: se reconstruyó su intención, no se afirma reproducción literal. Se adjunta aquí el arnés actual para próximas ejecuciones.
- Banco: 75 lógicos, 67 compartidos + 8 variantes = 83 recursos; 45 dinámicos (9 formatos × 5), 30 clásicos, 17 formatos activos de 21 registrados; todos con audio de consigna por ID base, 5 pistas por zona localizadas. No se certificó el contenido audible ni la interpretación bíblica.
- Estático: 473 cargas de lista de archivos versionados, 216/97/160. En arranque independiente y repetición verbose: exit 0, sin errores de script y advertencia de limpieza de Ogg (L06). El código se organiza con recursos por formato, registro de fábrica, modelos separados del UI, GameProfile y PointPause separados del coordinador. `GameFlow` creció 509→727 líneas; vigilar SRP y delegar transición/audio si crece más, pero no se reabre L02 solo por tamaño. Se revisaron señales (fuente de ronda, guardias `_transition_pending` y TapShield), reemplazo de vistas, tweens ligados, persistencia SafeFile y duplicidad de rutas; se detectan la asimetría de guardado M08/M09 y el cierre L06. No se calculó cobertura de líneas, duplicación global con linter ni perfil de memoria sostenida.

## 3. Hallazgos abiertos (reproducciones y criterio de cierre)

### M07 · Medium · Puntaje guardado imposible
Reproducción en ambos modos con primer desafío ya completado y puntaje 450, 451, 999999 en JSON. 450 es permitido y no se altera; 451 y 999999 sobreviven a `ProgressStore.load_progress(EXP.levels)`, excediendo máximo 450 (3 × 150). Además un `PointRun` parcial con puntos=999999 y bonus=999999 carga 1999998. Cinco aserciones fallan. `ScoreBook.from_dict/is_count` (60–81), `ExerciseScore.from_dict` (31–42), sanear por progreso solo filtra claves (ExpeditionProgress 310–337), no cuantías. Impacto: récord inalcanzable, total y rangos inválidos; no bloquea avance. **Cierre:** validar máximo y coherencia de puntos/bonos según reglas de cada reto/modo, sin borrar progreso válido. Pruebas de 450, 451, 999999 y parciales, ambos modos.

### M08 · Medium · Guardado fallido al salir o expirar
Sonda: sesión real, 10 s consumidos y 2 errores, bloqueo del archivo .tmp mediante directorio, `leave()` emite salida, ningún diálogo, recarga sin intento. Expiración con 1 reto persistido: `_expire()` deja memoria=0 (reinicio), disco=1, emite expiración sin aviso de guardado. Dos fallos. `PointSession.leave` 137–152, `_save_run` 184–190, `_expire` 200–209; error 12 esperado inducido SafeFile. GDD 25–27 exige reiniciar al agotar tiempo y conservarlo al salir. El guardado de aciertos sigue protegido (H04); estas otras rutas descartan el error como política best-effort. **Cierre:** aviso y reintento o salida explícita sin persistencia; preservar datos válidos y consistencia tras reabrir; probar expiración y salida con/sin error.

### M09 · Medium · Configuración inicial confirma sin guardar (nuevo)
Sonda primer arranque GameFlow, ajustes nuevos en archivo aislado, bloquear .tmp, emitir señal primaria de OptionsScreen. Esperado: no afirmar que terminó o advertir y permitir reintento. Actual: portada, `setup_done=false` leído del disco, ningún aviso; error 12. `GameProfile.finish_setup` (24–26) cambia memoria, `_apply_and_save` (70–72) ignora bool de save, igual select_difficulty (64–67); `GameFlow._finish_setup` (127–129) cambia pantalla siempre. `GameSettings.save` sí retorna bool (70–79), preserva escritura atómica. `setup_reset_test` 41 OK cubre almacenamiento y reset, no esta ruta adversa UI. Impacto: preferencias no confirmadas regresan al abrir; no se demuestra pérdida de avance legítimo. **Cierre:** propagar resultado, gestionar fallo y reintento en UI, verificar primera y segunda apertura, cada ajuste y archivo previo.

### M10 · Medium · Regresión score_test depende de TTS (nuevo, defecto de pruebas)
Original en local, repetición aislada y CI: 65 OK, 13 fallos, 9 errores de script secundarios, exit 13. Primer fallo «el reloj corre mientras se juega» (140); expiración y aviso no suceden (186–189); _choose fuera de índice, luego estados nulos. Los datos de prueba no tienen voz grabada; cuando no hay TTS, PromptNarrator.speak (20–37) devuelve false, TriviaRound espera primer toque (144–158 y 198–212). _wait_narration (274–277) retorna apenas no habla, no garantiza `has_started`. Contrato GDD e instrucciones: si no hay lectura, espera el toque. Diagnóstico temporal: subclase de score_test, solo override de _wait_narration que llama al original y, si falta has_started, toca la zona de ejercicio con helper normal. Se preservaron todas las aserciones originales: cuatro inicios por toque, 84/84 OK, exit 0. Esto aísla la causa del fallo en el fixture, sin afirmar que toda narración física funciona. **Cierre:** prueba determinista con/sin narración, empezar por toque cuando no se produjo lectura; volver a tener la suite original verde sin reducir cobertura. No se reabre M06, que trataba incapacidad de ejecutar el runner/capturas; ahora sí ejecuta y reporta el fallo específico.

### L06 · Low · Referencias de audio al cerrar en entorno Dummy (nuevo, riesgo de ciclo de vida)
Dos arranques aislados `godot --headless --audio-driver Dummy --quit-after` (120 y 180 frames) exit 0; verbose enumera 4 instancias: AudioStreamOggVorbis, OggPacketSequence, AudioStreamPlaybackOggVorbis, OggPacketSequencePlayback, más recurso en uso. Sonda de cierre explícito Tree.quit tras 100 frames, música activa, reproduce lo mismo. Sonda controlada parando ambos reproductores y esperando 100 frames antes de quit: exit 0 sin ese aviso. `AudioManager.play_music` (120–156) crea stream duplicado y reproductores; no se observa salida explícita de limpieza. Puede ser interacción del motor con backend Dummy; **no** demuestra fuga creciente ni fallo audible durante gameplay. **Cierre:** verificar y limpiar playback/tweens al salir, comprobar cierre normal sin avisos en headless y dispositivo; perfil de memoria en transiciones sostenidas antes de atribuir fuga.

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
| M06 | Medium | Resuelto | Runner e importación headless funcionan: 40 suites ejecutadas local y CI; 39 pasan, 4319 OK, 13 fallos en score_test por nueva suposición de narración (M10). Capturas omitidas nativamente; artefacto CI verificado 17894266809. |
| M07 | Medium | No resuelto | Reproducido ambos modos: 450 válido, 451 y 999999 aceptados pese a máximo 450; reto completado intacto. Puntaje parcial corrupto 999999+999999 se acepta (1999998). 5 fallos dirigidos. |
| M08 | Medium | No resuelto | Reproducido: con .tmp bloqueado, salida de intento con 10 s/2 errores emite salida sin aviso y no persiste. Expiración con 1 reto hecho deja disco=1, memoria=0, sin aviso de guardado. 2 fallos dirigidos. |
| M09 | Medium | No resuelto | Sonda: temporal de ajustes bloqueado; señal ¡Listo! lleva a portada, setup_done en disco=false y ningún aviso. La configuración no queda persistida; setup_reset_test 41 OK en recorridos normales. |
| M10 | Medium | No resuelto | Original local y reejecución aislada: 65 OK/13 fallos, exit 13 y 9 errores derivados; CI mismo resultado. Los datos ficticios no tienen audio ni TTS; diagnóstico por toque normal, sin cambiar aserciones, 84 OK/0, exit 0. |
| L01 | Low | Resuelto | 19 suites de laboratorio ejecutadas con directorios de usuario individuales: 1283 OK, 0 fallos; guardia de aislamiento y rutas por prueba vigentes. |
| L02 | Low | Resuelto | GameProfile 144 líneas (preferencias, persistencia); PointPause y vistas separadas; GameFlow 727 líneas, coordina pantallas/señales. game_flow_test 271, difficulty_test 72, dialogue_test 59 OK. Vigilar crecimiento sin reabrir por tamaño. |
| L03 | Low | Resuelto | Comentario PointSession 3-8 y 135-136 distingue acierto/Continuar/salida; progress_integrity_test 52 y point_flow_test 72 OK. |
| L04 | Low | Resuelto | Banco vigente sigue unificado: 75 lógicos, 67 compartidos y 8 variantes=83 recursos; 45 dinámicos, 30 clásicos. Planificación y README coinciden; 5 suites de contenido 1605 OK. |
| L05 | Low | Resuelto | PENDIENTES ahora dice «17 en uso» (línea 18) y pide todos los formatos (45, 71), sin limitar a 12; 17 activos, 21 registrados corroborados con banco. Pruebas físicas siguen pendientes. |
| L06 | Low | No resuelto | Dos arranques independientes exit 0, 4 ObjectDB de Ogg y 1 recurso aún en uso. Sonda de cierre normal con música activa repite aviso; con stop explícito y espera no aparece. Riesgo de ciclo de vida en headless; no evidencia de fuga sostenida en partida. |

Transiciones: L05 No resuelto → Resuelto (PENDIENTES ahora 17 en uso, pide todos en dispositivos); M07/M08 persisten; M09/M10/L06 nuevos; 0 reabiertos. Se conservaron los IDs y fechas previas en el maestro.

## 5. Límites y siguientes pasos

- Pruebas gráficas intentadas: entorno sin Xvfb/Wayland/Display; Xorg driver dummy intentado con configuración aislada y falla por sockets locales. No se dispone de plantilla Web instalada; intento de descarga parcial del paquete oficial de plantillas de 1,35 GB obtuvo HTTP 501. No se descargó el paquete completo ni se desplegó/alteró la PWA. Las cinco suites UI y geometría de contenido validan estructura, no render visual, dispositivos reales, exportación PWA/Android/iOS, latencia táctil, voz audible, sincronización labial ni FPS/memoria sostenida. Revisión humana doctrinal y de 75 retos pendiente.
- PENDIENTES ya reconoce licencias de pistas actuales, validación audio real, fallas esporádicas y exclusión de laboratorios en exportación; no se presentan nuevamente como defectos independientes sin reproducción nueva.
- Prioridad: restaurar CI verde (M10), reparar guardado y validación de puntuación (M07/M08/M09), revisar liberación de audio (L06), completar revisión visual/dispositivos. Sin correcciones al código.
- [Registro maestro](SEGUIMIENTO_QA.md) · [Hoja de seguimiento](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit).

## Apéndice: arnés reproducible de la corrida 06

Ejecutar en una copia temporal limpia del SHA auditado, tras la importación. Estos snippets no forman parte del juego, no se deben publicar en main. Generar manifiestos con Git, ejecutar con Dummy y XDG aislado. La lista de `git ls-files` no incluye el arnés. Se conservan las aserciones para reauditorías; si cambian APIs o requisitos, adapta y documenta equivalencias.

```sh
mkdir -p qa_probe
git ls-files '*.gd' '*.tscn' '*.tres' > qa_probe/static_manifest.txt
git ls-files 'data/expedicion/**/*.tres' 'data/lab/*.tres' > qa_probe/resource_manifest.txt
XDG_DATA_HOME="$PWD/../probe-user" timeout 180 godot --headless --audio-driver Dummy --path "$PWD" res://qa_probe/audit.tscn -- "--qa-user-root=$PWD/../probe-user"
```

`qa_probe/audit.tscn`:
```ini
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://qa_probe/audit.gd" id="1"]
[node name="IndependentQA" type="Node"]
script = ExtResource("1")
```

<details><summary>Arnés GDScript completo (653 comprobaciones y 473 cargas)</summary>

```gdscript
extends FlowTestBase
const EXP: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const SESS: PackedScene = preload("res://scenes/point/point_session.tscn")
const GAME: PackedScene = preload("res://scenes/game/game.tscn")
var rules := ScoringRules.load_default()

func _run() -> void:
	print("QA USER: ", OS.get_user_data_dir())
	PromptNarrator.is_enabled = false
	_static()
	_models()
	_resources()
	_historical()
	_scores()
	await _failed_exit()
	await _settings()
	_run_finished = true

func _static() -> void:
	var counts := {"gd":0, "tscn":0, "tres":0}
	var bad := 0
	for path: String in FileAccess.get_file_as_string("res://qa_probe/static_manifest.txt").split("\n", false):
		var loaded := ResourceLoader.load("res://" + path)
		if loaded == null:
			bad += 1
			print("STATIC FAIL ", path)
		else:
			counts[path.get_extension()] += 1
	print("STATIC ", counts, " failures=", bad)

func _models() -> void:
	var attempts := AttemptTracker.new()
	_check(attempts.failures == 0 and not attempts.is_help_available(), "U01 help starts unavailable")
	attempts.register_failure()
	_check(attempts.failures == 1 and not attempts.is_help_available(), "U02 first mistake")
	attempts.register_failure()
	_check(attempts.is_help_available(), "U03 second mistake")
	attempts.reset()
	_check(attempts.failures == 0 and not attempts.is_help_available(), "U04 reset")
	var basket := CountBaskets.new(2, 14)
	_check(basket.get_counts() == [0,0] and basket.get_tray_size() == 14, "U05 empty baskets")
	for i in range(11):
		_check(basket.take(i,0), "U06 take token %d" % i)
	_check(basket.take(11,1), "U07 second basket")
	_check(not basket.take(11,0), "U08 already placed token")
	_check(basket.get_counts() == [11,1] and basket.placed_count() == 12, "P02 state 11+1")
	_check(basket.give_back(1) and not basket.give_back(1) and basket.first_token_slot() == 0, "U09 return to first empty slot")
	var slots := OrderSlots.new(3)
	_check(slots.place(2) == 0 and slots.place(2) == -1, "U10 duplicate placement")
	_check(slots.place(1) == 1 and slots.place_at(0,1) == 1, "U11 replacement")
	slots.lock(0)
	slots.remove(0)
	_check(slots.tile_at(0) == 2 and slots.place_at(3,0) == -1, "U12 locked slot")
	slots.clear_unlocked()
	_check(slots.tile_at(0) == 2 and slots.tile_at(1) == -1, "U13 clear unlocked")
	var pairs := PairingBoard.new(3)
	_check(pairs.first_free_left() == 0 and pairs.get_joined_count() == 0, "U14 empty pairing")
	pairs.join(0,2)
	_check(pairs.is_left_joined(0) and pairs.is_right_joined(2) and pairs.left_for(2) == 0, "U15 pair lookup")
	pairs.join(1,0)
	pairs.join(2,1)
	_check(pairs.is_complete() and pairs.get_joined_count() == 3, "U16 pairing complete")
	var search := SceneSearchProgress.new(3)
	_check(search.total() == 3 and search.first_unfound() == 0, "U17 search starts")
	search.mark_found(0)
	search.mark_found(0)
	_check(search.found_count() == 1 and search.first_unfound() == 1, "U18 repeated search")
	search.mark_found(1)
	search.mark_found(2)
	_check(search.is_complete(), "U19 search complete")
	var letter := SealedLetter.new(5)
	_check(letter.touch_phrase(0) == SealedLetter.Outcome.IGNORED, "U20 letter empty selection")
	for i in range(2):
		letter.select_seal(0)
		_check(letter.touch_phrase(1) == SealedLetter.Outcome.WRONG, "U21 letter wrong %d" % i)
	_check(letter.is_help_available() and letter.get_help_seal() == 0, "U22 letter help")
	for i in range(5):
		_check(letter.select_seal(i) and letter.touch_phrase(i) == SealedLetter.Outcome.CORRECT, "U23 seal %d" % i)
	_check(letter.is_open() and not letter.is_help_available() and not letter.select_seal(0), "U24 letter open")
	var memory := MemoryBoard.new(4)
	_check(memory.layout.size() == 8 and not memory.is_complete(), "U25 memory layout")
	for i in range(4):
		var pair := memory.next_pair()
		_check(pair.size() == 2 and memory.get_pair(pair[0]) == memory.get_pair(pair[1]), "U26 memory hint %d" % i)
		_check(memory.flip(pair[0]) == MemoryBoard.Flip.FIRST and memory.flip(pair[0]) == MemoryBoard.Flip.IGNORED, "U27 duplicate flip %d" % i)
		_check(memory.flip(pair[1]) == MemoryBoard.Flip.MATCH, "U28 match %d" % i)
	_check(memory.is_complete() and memory.matched_pairs() == 4, "U29 memory complete")
	_check(rules.is_valid() and rules.get_max_points(3) == 450, "U30 score limits")
	_check(rules.get_base_points(0,false) == 100 and rules.get_base_points(1,false) == 70 and rules.get_base_points(2,false) == 50 and rules.get_base_points(0,true) == 30, "U31 base points")
	_check(rules.get_time_bonus(0,100) == 50 and rules.get_time_bonus(100,100) == 0, "U32 speed limits")

func _resources() -> void:
	_check(EXP.is_valid(), "valid expedition")
	var formats := {}
	var seen := {}
	var shared := 0
	var variants := 0
	for level: LevelData in EXP.levels:
		_check(level.get_point_count() == 5, "five points: " + String(level.id))
		for pi in level.get_point_count():
			var easy := level.get_point_for(pi,Difficulty.JUNIOR)
			var normal := level.get_point_for(pi,Difficulty.SENIOR)
			_check(easy.get_exercise_count() == 3 and normal.get_exercise_count() == 3, "three exercises: %s %d" % [level.id,pi])
			for ei in easy.get_exercise_count():
				var a := easy.get_exercise(ei)
				var b := normal.get_exercise(ei)
				var name := a.get_format_name()
				formats[name] = int(formats.get(name,0)) + 1
				seen[a.resource_path] = true
				seen[b.resource_path] = true
				if a == b: shared += 1
				else: variants += 1
				_check(a.get_script() == b.get_script() and a.prompt == b.prompt and a.hint == b.hint and a.explanation == b.explanation, "shared content: " + a.resource_path)
				_check(rules.get_exercise_seconds(a,Difficulty.JUNIOR) > rules.get_exercise_seconds(b,Difficulty.SENIOR), "easy more time: " + a.resource_path)
				var voice_id := a.resource_path.get_file().get_basename().trim_suffix("_facil").trim_suffix("_reto")
				_check(ResourceLoader.exists("res://assets/audio/trivias/%s.ogg" % voice_id), "voice asset exists: " + voice_id)
				if a is WaterPathExerciseData:
					var water := WaterPathBoard.new(a)
					var sol := water.find_solution()
					var initial := not water.is_solved()
					for cell: int in sol:
						for turn in 4:
							if water.get_openings(cell) & sol[cell] == sol[cell]: break
							water.rotate_tile(cell)
					_check(initial and not sol.is_empty() and water.is_solved(), "water solution: " + a.resource_path)
				if a is CombinationLockExerciseData:
					var good := true
					for wi in a.wheels.size():
						good = good and a.get_start_index(wi) != a.solution_indices[wi]
					_check(good, "lock initially unsolved: " + a.resource_path)
		_check(ResourceLoader.exists(AudioManager.get_music_track_path(level.music_id)), "zone music reference: " + String(level.id))
	print("BANK formats=", formats, " logical=", shared+variants, " shared=", shared, " variants=", variants, " physical=", seen.size(), " registered=", TriviaExerciseData.VIEW_SCENES.size())
	var repo_count := 0
	var lab_count := 0
	for path: String in FileAccess.get_file_as_string("res://qa_probe/resource_manifest.txt").split("\n", false):
		var resource := load("res://" + path)
		if not resource is TriviaExerciseData: continue
		if path.begins_with("data/lab/"): lab_count += 1
		else: repo_count += 1
		_check(resource.is_valid(), "resource valid: " + path)
		var view := TriviaViewFactory.create_view(resource)
		_check(view != null, "factory: " + path)
		if view != null:
			view.free()
	print("FACTORY real=",repo_count, " lab=",lab_count)

func _historical() -> void:
	var a := EXP.get_level(0)
	var key := ExpeditionProgress.point_key(a,0)
	for difficulty in Difficulty.ALL:
		for bad in [999,-1,1.5,"1",null,1.0e30]:
			var store := ProgressStore.for_difficulty(difficulty,"user://qa26_p01_%s.json")
			var f := FileAccess.open(store.path,FileAccess.WRITE)
			f.store_string(JSON.stringify({"version":6,"points":{key:{"done":bad,"completed":false}}}))
			f.close()
			var loaded := store.load_progress(EXP.levels)
			_check(loaded.get_start_exercise(a,0) == 0 and loaded.record_exercise(a,0,0), "P01 %s %s" % [difficulty,str(bad)])
			_check(store.save(loaded) and store.load_progress(EXP.levels).get_start_exercise(a,0) == 1, "P01 reload %s %s" % [difficulty,str(bad)])
			store.clear()
	var count := CountShareExerciseData.new()
	count.prompt = "Reparte"
	count.basket_names = PackedStringArray(["Uno","Dos"])
	for target in [11,12,0,13,-1]:
		count.basket_targets = PackedInt32Array([target,1])
		_check(count.is_valid() == (target in [11,12]), "P02 target %d" % target)
	var build := SceneBuildExerciseData.new()
	build.prompt = "Arma"
	var tex := PlaceholderTexture2D.new()
	build.base_image = tex
	build.piece_names = PackedStringArray(["A","B","C","D"])
	build.piece_images = [tex,tex,tex,tex]
	build.piece_kinds = PackedStringArray(["a","b","c","d"])
	build.slot_areas = [Rect2(0,0,.2,.2),Rect2(.2,0,.2,.2),Rect2(.4,0,.2,.2)]
	build.slot_kinds = PackedStringArray(["a","b","c"])
	_check(build.is_valid(), "P03 distractor valid")
	build.piece_names.append("E")
	build.piece_images.append(tex)
	build.piece_kinds.append("e")
	_check(build.is_valid(), "P03 five pieces valid")
	build.slot_kinds[0] = "impossible"
	_check(not build.is_valid(), "P03 impossible slot rejected")
	var base := TriviaExerciseData.new()
	base.prompt = "Reto"
	_check(not base.is_valid() and TriviaViewFactory.create_view(base) == null and TriviaViewFactory.create_view(null) == null, "P04 invalid base and null")
	var choice := ChoiceExerciseData.new()
	choice.prompt = "Elige"
	for variant in [PackedStringArray(["","B"]),PackedStringArray(["A"," \t"]),PackedStringArray(["Árbol","B"])]:
		choice.options = variant
		_check(choice.is_valid() == (variant[0] == "Árbol"), "P05 " + str(variant))
	var word := WordOrderExerciseData.new()
	word.prompt = "Ordena"
	for word_text in ["A-2","A B","A2","A🙂","ÁRBOL","NIÑO","PINGÜINO","Jesús"]:
		word.word = word_text
		_check(word.is_valid() == (word_text in ["ÁRBOL","NIÑO","PINGÜINO","Jesús"]), "P06 " + word_text)
	var search := SceneSearchExerciseData.new()
	search.prompt = "Busca"
	search.scene_image = tex
	search.target_names = PackedStringArray(["Grande","Pequeño"])
	var large := Rect2(0,0,1,.4)
	var small := Rect2(.38,.16,.24,.24)
	search.target_areas = [large,large]
	_check(not search.is_valid(),"P07 identical areas")
	search.target_areas = [large,Rect2(.25,.1,.5,.2)]
	_check(not search.is_valid(),"P07 identical centers")
	search.target_areas = [large,small]
	_check(search.is_valid() and ImageFitting.owns_search_point(small.get_center(),small,search.target_areas) and ImageFitting.owns_search_point(Vector2(.1,.2),large,search.target_areas),"P07 overlap ownership")

func _scores() -> void:
	var level := EXP.get_level(0)
	var key := ExpeditionProgress.point_key(level,0)
	for mode in Difficulty.ALL:
		for value in [450,451,999999]:
			var store := ProgressStore.for_difficulty(mode,"user://qa26_m07_%s.json")
			var f := FileAccess.open(store.path,FileAccess.WRITE)
			f.store_string(JSON.stringify({"version":6,"points":{key:{"done":0,"completed":true}},"scores":{"best":{key:value},"runs":{}}}))
			f.close()
			var actual := store.load_progress(EXP.levels)
			_check(actual.is_point_completed(level,0), "M07 preserve completed %s %d" % [mode,value])
			var recorded := actual.get_point_score(level,0)
			_check(recorded <= rules.get_max_points(3) and (value != 450 or recorded == 450), "M07 %s input=%d loaded=%d maximum=450" % [mode,value,recorded])
			store.clear()
	var partial := PointRun.begin(rules,level.get_point_for(0,Difficulty.JUNIOR),Difficulty.JUNIOR,1)
	var corrupt := partial.to_dict()
	corrupt.scores[0].points = 999999
	corrupt.scores[0].bonus = 999999
	var decoded := PointRun.from_dict(corrupt)
	_check(decoded == null or decoded.get_score() <= 150, "M07 partial score accepts %d" % (decoded.get_score() if decoded != null else 0))

func _failed_exit() -> void:
	var level := EXP.get_level(0)
	var key := ExpeditionProgress.point_key(level,0)
	var store := ProgressStore.new("user://qa26_m08.json")
	var progress := ExpeditionProgress.new()
	_check(store.save(progress),"M08 baseline save")
	var session := SESS.instantiate() as PointSession
	add_child(session)
	session.timer_enabled = true
	session.start(level,0,progress,store)
	await _frames()
	var time0 := session.get_run().time_left
	session.get_run().tick(10)
	session.get_run().mistakes = 2
	var exited := [false]
	session.exit_requested.connect(func(): exited[0] = true)
	_check(DirAccess.make_dir_absolute(store.path + ".tmp") == OK,"M08 writing blocked")
	session.leave()
	await _frames()
	var loaded := store.load_progress(EXP.levels).scores.get_run(key)
	var notified := session.save_dialog != null and session.save_dialog.is_open()
	_check(not exited[0] and notified or (loaded != null and loaded.mistakes == 2 and loaded.time_left <= time0-10.0), "M08 exit=%s notice=%s persisted=%s" % [exited[0],notified,loaded != null])
	DirAccess.remove_absolute(store.path + ".tmp")
	store.clear()
	session.queue_free()
	await _frames()
	# The expiration path must also preserve reset on reload.
	progress = ExpeditionProgress.new()
	_check(progress.record_exercise(level,0,0) and store.save(progress), "M08 expire baseline=1")
	session = SESS.instantiate() as PointSession
	add_child(session)
	session.timer_enabled = true
	session.start(level,0,progress,store)
	await _frames()
	_check(DirAccess.make_dir_absolute(store.path + ".tmp") == OK, "M08 expire blocked")
	session._expire()
	await _frames()
	var disk := store.load_progress(EXP.levels)
	notified = session.save_dialog != null and session.save_dialog.is_open()
	_check(notified or disk.get_completed_exercises(level,0) == 0,"M08 expiration disk=%d memory=%d notice=%s" % [disk.get_completed_exercises(level,0),progress.get_completed_exercises(level,0),notified])
	DirAccess.remove_absolute(store.path + ".tmp")
	store.clear()
	session.queue_free()
	await _frames()

func _settings() -> void:
	var path := "user://qa26_settings.json"
	var game := GAME.instantiate() as GameFlow
	game.settings_path = path
	game.progress_path_format = "user://qa26_setup_%s.json"
	add_child(game)
	await _frames()
	_check(game.get_screen_kind() == GameFlow.Screen.SETUP,"M09 first run shows setup")
	_check(DirAccess.make_dir_absolute(path + ".tmp") == OK,"M09 block settings save")
	var options := game.get_screen() as OptionsScreen
	options.primary_pressed.emit()
	await _frames()
	var saved := GameSettings.load_from(path)
	var notice := game.get_dialog().is_open()
	_check(saved.setup_done or (notice and game.get_screen_kind() == GameFlow.Screen.SETUP),"M09 setup exits=%s persisted=%s notice=%s" % [game.get_screen_kind() == GameFlow.Screen.TITLE,saved.setup_done,notice])
	DirAccess.remove_absolute(path + ".tmp")
	game.queue_free()
	await _frames()
	PromptNarrator.stop()
```

</details>

Diagnóstico M10 (`qa_probe/score_diagnostic.gd`, escena equivalente apuntando al script; ejecutar como la sonda anterior con otro XDG):
```gdscript
extends "res://tests/game/score_test.gd"
func _wait_narration() -> void:
	await super()
	if not _round().has_started():
		print("DIAGNOSTIC: no narration completed; start via normal viewport touch")
		await _touch_exercise()
```

Diagnóstico L06 (`qa_probe/audio_shutdown.gd`, escena Node equivalente, ejecutar con `--verbose`, primero sin y luego con user arg `--stop-audio`, XDG nuevo cada vez):
```gdscript
extends Node
func _ready() -> void:
	var game := preload("res://scenes/game/game.tscn").instantiate()
	add_child(game)
	for i in 100:
		await get_tree().process_frame
	print("SHUTDOWN music_playing=", AudioManager.is_music_playing(), " explicit_stop=", "--stop-audio" in OS.get_cmdline_user_args())
	if "--stop-audio" in OS.get_cmdline_user_args():
		for p in AudioManager._music_players:
			p.stop()
		for i in 100:
			await get_tree().process_frame
	get_tree().quit()
```
