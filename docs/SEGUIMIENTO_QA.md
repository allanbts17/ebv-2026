# Seguimiento acumulado de hallazgos QA · EBV 2026

Actualización: 2026-12-27 (Panamá), ejecución 07 manual solicitada tras corrida automática incompleta. Rama permanente `qa/audit`. SHA de main revisado: [`233ecc13c1d854ad6e88cdbd2941a8d2b0e75244`](https://github.com/allanbts17/ebv-2026/commit/233ecc13c1d854ad6e88cdbd2941a8d2b0e75244); SHA anterior: `00c621d10b116c7e70106639055d9cb9466c57f5`. SHA probado local y CI: [`19d31e887a75d55a7c28cdb96d5de1de8ce9789c`](https://github.com/allanbts17/ebv-2026/commit/19d31e887a75d55a7c28cdb96d5de1de8ce9789c). Regresión **40/40, 4338 OK/0 fallos**; 653/667 sondas independientes correctas (14 fallos); 478 cargas estáticas. Dos recorridos completos excluidos expresamente; render/dispositivos/exportación pendientes.

- [Registro visual en Google Sheets](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit?usp=drivesdk)
- [Informe técnico más reciente](AUDITORIA_QA_2026-12-27.md)
- [Informe anterior (26 dic)](AUDITORIA_QA_2026-12-26.md)
- [Informe anterior (25 dic)](AUDITORIA_QA_2026-12-25.md)
- [Informe anterior (24 dic)](AUDITORIA_QA_2026-12-24.md)
- [Informe anterior (23 dic)](AUDITORIA_QA_2026-12-23.md)
- [Informe anterior](AUDITORIA_QA_2026-12-22_02.md)
- [Informe inicial](AUDITORIA_QA_2026-12-22.md)

## Resumen

| Severidad | No resuelto | Resuelto | Reabierto | Pendiente de verificación | No aplica | Total |
|---|---:|---:|---:|---:|---:|---:|
| High | 0 | 4 | 0 | 0 | 0 | 4 |
| Medium | 4 | 6 | 0 | 0 | 1 | 11 |
| Low | 2 | 5 | 0 | 0 | 0 | 7 |
| **Total** | **6** | **15** | **0** | **0** | **1** | **22** |

## Registro de hallazgos

| ID | Severidad | Estado | Hallazgo | Detectado | Última revisión | Resolución | Evidencia de última revisión | Código / referencia | Criterio de cierre |
|---|---|---|---|---|---|---|---|---|---|
| H01 | High | Resuelto | Cuenta y reparte rechaza 11+1 | 2026-12-22 | 2026-12-27 | 2026-12-23 | P02: 11+1 y 12 válidos; 0/13/-1 rechazados; CountBaskets conserva 11+1, bandeja y devolución. count_share_flow_test 73 OK. | `scripts/trivia/count_share_exercise_data.gd:9,49-59; scripts/trivia/count_baskets.gd; tests/lab/count_share_flow_test.gd` | Aceptar 11+1, adaptar fichas y completar el reto con y sin ayuda. |
| H02 | High | Resuelto | Arma la escena no admite distractores ni 5 piezas | 2026-12-22 | 2026-12-27 | 2026-12-23 | P03: cuatro piezas con distractor y cinco piezas válidas; destino imposible rechazado. scene_build_flow_test 87 OK; cinco zonas completadas en ambos modos. | `scripts/trivia/scene_build_exercise_data.gd:7-11,50-69; tests/lab/scene_build_flow_test.gd` | Desacoplar piezas y lugares; probar distractores y cinco piezas. |
| H03 | High | Resuelto | Progreso corrupto puede impedir avance | 2026-12-22 | 2026-12-27 | 2026-12-24 | P01: seis variantes de done corrupto en ambos modos, reanudación, guardado y recarga correctos (24 checks). progress_integrity_test 52 OK. | `tests/game/progress_integrity_test.gd:20-61; scripts/progress/expedition_progress.gd:310-350` | Sanear o rechazar datos inválidos; verificar reapertura y desbloqueo. |
| H04 | High | Resuelto | Error de escritura no se comunica al jugador | 2026-12-22 | 2026-12-27 | 2026-12-24 | progress_integrity_test 52 OK (fallo de commit con acierto, salida, sello y carta; reintento y preservación del archivo). M08 es un caso distinto sin acierto/expiración. | `tests/game/progress_integrity_test.gd; scenes/point/point_session.gd:137-174` | Gestionar error, reintentar, preservar versión válida y guardar de forma segura. |
| M01 | Medium | Resuelto | Opciones largas desbordan tarjetas | 2026-12-22 | 2026-12-27 | 2026-12-23 | choice_flow_test 82 OK; comprobaciones de tarjetas largas y geometría; 5 suites de contenido real 1605 OK; responsive_test 64 OK. Render físico no evaluado. | `tests/lab/choice_flow_test.gd; tests/content/expedition_content_test.gd; tests/ui/responsive_test.gd` | Ajustar altura y espacio de insignia; validar textos reales en pantalla. |
| M02 | Medium | Resuelto | Zonas de búsqueda superpuestas admitidas | 2026-12-22 | 2026-12-27 | 2026-12-24 | P07: áreas idénticas y centros iguales rechazados; solape intencional y propiedad del toque correctos. trivia_validation_test 39 OK. | `scripts/trivia/scene_search_exercise_data.gd:30-47; tests/game/trivia_validation_test.gd` | Validar solapamiento y separación; probar toques en cada objetivo. |
| M03 | Medium | Resuelto | Recurso base válido sin fábrica compatible | 2026-12-22 | 2026-12-27 | 2026-12-24 | P04: base y nulo rechazados. 83 recursos reales y 44 de laboratorio válidos e instanciados; trivia_validation_test 39 OK y expedición inválida no permite avanzar. | `scripts/trivia/trivia_exercise_data.gd:6-47; scenes/trivia/trivia_view_factory.gd; tests/game/trivia_validation_test.gd` | Validar formato registrado; manejar recursos inválidos sin iniciar ronda. |
| M04 | Medium | Resuelto | Opciones vacías y caracteres no válidos aceptados | 2026-12-22 | 2026-12-27 | 2026-12-24 | P05/P06: opciones vacías/espacios y palabras con dígitos, signos o emoji rechazadas; tildes/ñ válidas. trivia_validation_test 39 OK. | `tests/game/trivia_validation_test.gd:18-36; scripts/trivia/word_order_exercise_data.gd:29-35` | Validar textos y caracteres admitidos, incluyendo tildes. |
| M05 | Medium | No aplica | Pareo y Elige todas no admiten imágenes requeridas | 2026-12-22 | 2026-12-27 | — | No aplica: 75 retos reales, 17 formatos activos, sin Pareo ni Elige todas; instrucciones vigentes los limitan a textos. pairing_flow_test 52 OK, select_all_flow_test 62 OK. | `docs/CLAUDE.md (Formatos); data/expedicion/README.md; tests/lab/pairing_flow_test.gd; tests/lab/select_all_flow_test.gd` | Añadir imágenes opcionales y validar las exigidas por guion. |
| M06 | Medium | Resuelto | Suite original no automatizable headless/CI | 2026-12-22 | 2026-12-27 | 2026-12-24 | Importación y runner headless: 40/40 suites, 4338 OK/0 fallos local y CI; logs de las 40 suites del artefacto 17988453323 verificados. Capturas se omiten nativamente; 2 recorridos completos excluidos por instrucción expresa. | `.github/workflows/qa.yml; tools/run_qa.py:30-47,66-81,85-112; tests/flow_test_base.gd:140-143` | Modo sin captura, runner aislado, CI y prueba visual por separado. |
| M07 | Medium | No resuelto | Puntaje guardado imposible se acepta como récord | 2026-12-25 | 2026-12-27 | — | Reproducido ambos modos: 450 válido; 451 y 999999 aceptados como récord; progreso válido intacto. Parcial 999999+999999 acepta 1999998. Cinco fallos del arnés anterior repetidos. | `scripts/scoring/score_book.gd:60-81; scripts/scoring/exercise_score.gd:31-42; scripts/progress/expedition_progress.gd:310-337; scripts/scoring/scoring_rules.gd:78-79` | Validar máximo por desafío y reglas de puntaje al cargar/registrar, preservar retos completados; probar valores 450/451/999999 y puntuaciones parciales corruptas. |
| M08 | Medium | No resuelto | Fallo de guardado al salir de reto no resuelto pierde tiempo y errores | 2026-12-25 | 2026-12-27 | — | Reproducido con .tmp bloqueado: 10 s/2 errores, salida sin aviso ni datos persistidos; expiración de 1 reto deja disco=1/memoria=0 sin aviso. Dos fallos dirigidos repetidos. | `scenes/point/point_session.gd:137-152,184-209; docs/El cofre del tesoro - Reglas de trivia.md:25-27` | Avisar y permitir reintentar o salir explícitamente sin guardar; conservar tiempo/errores al reabrir y probar fallo de escritura y expiración. |
| M09 | Medium | No resuelto | Configuración inicial se cierra aunque fallen los ajustes | 2026-12-26 | 2026-12-27 | — | Reproducido: ajustes .tmp bloqueado, ¡Listo! confirma y lleva a portada, setup_done=false en disco y ningún aviso. setup_reset_test 41 OK en condiciones normales. | `scripts/progress/game_profile.gd:24-26,64-72; scenes/game/game_flow.gd:118-129; scripts/settings/game_settings.gd:70-79` | Propagar fallo de guardado, no confirmar sin persistir o pedir salida explícita; verificar reintento y reapertura, incluidas preferencias. |
| M10 | Medium | Resuelto | Regresión score_test presupone narración disponible y falla sin TTS | 2026-12-26 | 2026-12-27 | 2026-12-27 | Corregido en de2e423: _wait_clock_start espera narración y escudo, toca el reto si no empezó. Suite original local y CI 84/84, exit 0 sin errores; 4338 OK en batería. Reloj con lectura simulada y sin lectura probados. | `tests/game/score_test.gd:96-138,141-149,189-212,226-237; scenes/trivia/trivia_round.gd:144-158,198-212; scripts/ui/prompt_narrator.gd:20-37` | Hacer fixture determinista en ausencia de voz; arrancar reloj por toque si no hubo narración, cubrir ambos caminos y exigir suite original verde en CI. |
| M11 | Medium | No resuelto | Reloj acepta tiempos corruptos y puede quedarse bloqueado | 2026-12-27 | 2026-12-27 | — | Sonda real en ambos modos: tiempo 1e20 s con 0 reintentos aceptado; reloj muestra -9223372036854775808 s y tick(1) no descuenta. Controles legítimos 170/110 s OK. 6 fallos, repetidos aisladamente. | `scripts/scoring/point_run.gd:37-43,89-112; scenes/point/point_session.gd:62-67; scenes/ui/sand_clock.gd:56-64; scripts/scoring/scoring_rules.gd:117-122` | Rechazar o normalizar tiempos incompatibles con reto/modo/reintentos; mantener avance válido, tiempo legítimo y reloj finito/decreciente. Probar 1e20 y límites de precisión. |
| L01 | Low | Resuelto | Ruta de estado compartida en laboratorio | 2026-12-22 | 2026-12-27 | 2026-12-23 | 19 suites de laboratorio ejecutadas con directorios de usuario individuales: 1283 OK, 0 fallos; guardia de aislamiento y rutas por prueba vigentes. | `tests/lab/lab_flow_test.gd; tools/run_qa.py:30-47; tests/flow_test_base.gd:27-42` | Asignar estado y capturas exclusivos a cada prueba. |
| L02 | Low | Resuelto | GameFlow concentra responsabilidades | 2026-12-22 | 2026-12-27 | 2026-12-24 | GameProfile 144 líneas (preferencias, persistencia); PointPause y vistas separadas; GameFlow 727 líneas, coordina pantallas/señales. game_flow_test 271, difficulty_test 72, dialogue_test 59 OK. Vigilar crecimiento sin reabrir por tamaño. | `scripts/progress/game_profile.gd; scenes/game/game_flow.gd:1-14; scenes/point/point_pause.gd; tests/game/game_flow_test.gd` | Extraer colaboradores cuando crezca; conservar pruebas de contrato. |
| L03 | Low | Resuelto | Comentario de PointSession desactualizado | 2026-12-22 | 2026-12-27 | 2026-12-24 | Comentario PointSession 3-8 y 135-136 distingue acierto/Continuar/salida; progress_integrity_test 52 y point_flow_test 72 OK. | `scenes/point/point_session.gd:3-8,135-152; tests/game/progress_integrity_test.gd; tests/lab/point_flow_test.gd` | Alinear comentario con regla vigente; preservar tests de salida. |
| L04 | Low | Resuelto | Planificación maestra no distingue migración futura de contenido implementado | 2026-12-24 | 2026-12-27 | 2026-12-25 | Banco vigente sigue unificado: 75 lógicos, 67 compartidos y 8 variantes=83 recursos; 45 dinámicos, 30 clásicos. Planificación y README coinciden; 5 suites de contenido 1605 OK. | `docs/Planificacion_Trivias_EBV_2026.md; data/expedicion/README.md:1-9; docs/CLAUDE.md; tests/content/expedition_content_test.gd` | Etiquetar versión planificada y vigente, con aprobación y momento de migración, y mantener alineadas pruebas/documentos. |
| L05 | Low | Resuelto | Checklist de revisión de pantallas/dispositivos conserva 12 formatos | 2026-12-25 | 2026-12-27 | 2026-12-26 | PENDIENTES ahora dice «17 en uso» (línea 18) y pide todos los formatos (45, 71), sin limitar a 12; 17 activos, 21 registrados corroborados con banco. Pruebas físicas siguen pendientes. | `docs/PENDIENTES.md:18-25,39-45,69-73; scripts/trivia/trivia_exercise_data.gd:6-28` | Aclarar 17 activos (8 clásicos + 9 dinámicos) y 4 clásicos solo disponibles/laboratorio; adaptar checklist de pantallas y dispositivos. |
| L06 | Low | No resuelto | Referencias de audio activas al cerrar el juego en Godot Dummy | 2026-12-26 | 2026-12-27 | — | Tres arranques exit 0 con 4 instancias Ogg y 1 recurso en uso. Cierre explícito con música activa: 2/3 repiten aviso; con stop y espera: 0/1. Intermitente en Dummy, no demuestra fuga sostenida. | `scripts/audio/audio_manager.gd:44-58,76-86,120-156; scenes/game/game_flow.gd:433-437` | Comprobar limpieza de streams/playback/tweens al salir, distinguir comportamiento del motor; repetir arranque/cierre sin avisos y medir en dispositivo. |
| L07 | Low | No resuelto | Comentario indica un comando de recorrido que el runner rechaza | 2026-12-27 | 2026-12-27 | — | Comando de la línea 11 con --suite recorrido_facil_test --suite recorrido_normal_test termina exit 2 antes de iniciar Godot: falta --journey. README correcto. | `tests/journey/full_journey_test.gd:11; tools/run_qa.py:56-58,66-74; tests/README.md:24-31` | Corregir el ejemplo con --journey y conservar la exclusión predeterminada; verificar selección por argumentos cuando Allan solicite el recorrido. |

## Historial de auditorías

| Fecha / corrida | SHA main | Regresión (suites / OK / fallos) | Sondas (OK / fallos) | Estático | Nuevos | Resueltos | Reabiertos | Abiertos | Informe |
|---|---|---|---|---:|---:|---:|---:|---:|---|
| 2026-12-22 / 01 inicial | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 13 | 0 | 0 | 13 | [01](AUDITORIA_QA_2026-12-22.md) |
| 2026-12-22 / 02 manual | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 0 | 0 | 0 | 13 | [02](AUDITORIA_QA_2026-12-22_02.md) |
| 2026-12-23 / 03 manual | `916f93c` | 23 / 2884 / 0 | 385 / 6 | 376 | 0 | 4 | 0 | 8 | [03](AUDITORIA_QA_2026-12-23.md) |
| 2026-12-24 / 04 manual CI | `786c6fc` | 32 / 3446 / 0 | No ejecutadas por separado | Parcial | 1 | 8 | 0 | 1 | [04](AUDITORIA_QA_2026-12-24.md) |
| 2026-12-25 / 05 manual local + CI | `02c3b03` | 35 / 3835 / 0 | 498 / 2 | 451 | 3 | 1 | 0 | 3 | [05](AUDITORIA_QA_2026-12-25.md) |
| 2026-12-26 / 06 manual local + CI | `00c621d` | 39/40 / 4319 / 13 | 645 / 8 | 473 | 3 | 1 | 0 | 5 | [06](AUDITORIA_QA_2026-12-26.md) |
| 2026-12-27 / 07 manual local + CI | `233ecc1` | 40/40 / 4338 / 0 | 653 / 14 | 478 | 2 | 1 | 0 | 6 | [07](AUDITORIA_QA_2026-12-27.md) |

### Historial de cambios de estado

| Fecha / corrida | IDs | Estado anterior | Estado nuevo | Evidencia |
|---|---|---|---|---|
| 2026-12-22 / 01 | H01–H04, M01–M06, L01–L03 | — | No resuelto | [Primera identificación](AUDITORIA_QA_2026-12-22.md) |
| 2026-12-22 / 02 | H01–H04, M01–M06, L01–L03 | No resuelto | No resuelto | [Reejecución sin cambios de código; persistencia confirmada](AUDITORIA_QA_2026-12-22_02.md) |
| 2026-12-23 / 03 | H01, H02, M01, L01 | No resuelto | Resuelto | [Reproducciones y regresión correctas](AUDITORIA_QA_2026-12-23.md) |
| 2026-12-23 / 03 | M05 | No resuelto | No aplica | [Guion vigente ahora exige solo texto](AUDITORIA_QA_2026-12-23.md) |
| 2026-12-23 / 03 | H03, H04, M02–M04, M06, L02, L03 | No resuelto | No resuelto | [Persistencia confirmada](AUDITORIA_QA_2026-12-23.md) |
| 2026-12-24 / 04 | H03, H04, M02–M04, M06, L02, L03 | No resuelto | Resuelto | [Pruebas específicas y regresión](AUDITORIA_QA_2026-12-24.md) |
| 2026-12-24 / 04 | L04 | — | No resuelto | [Discrepancia documental, no fallo funcional](AUDITORIA_QA_2026-12-24.md) |
| 2026-12-25 / 05 | L04 | No resuelto | Resuelto | [Banco unificado real y documentación alineada](AUDITORIA_QA_2026-12-25.md) |
| 2026-12-25 / 05 | M07, M08, L05 | — | No resuelto | [Dos reproducciones independientes y discrepancia documental](AUDITORIA_QA_2026-12-25.md) |
| 2026-12-26 / 06 | L05 | No resuelto | Resuelto | [Checklist corregido y 17 formatos corroborados](AUDITORIA_QA_2026-12-26.md) |
| 2026-12-26 / 06 | M07, M08 | No resuelto | No resuelto | [Reproducciones ampliadas](AUDITORIA_QA_2026-12-26.md) |
| 2026-12-26 / 06 | M09, M10, L06 | — | No resuelto | [Fallo de configuración, regresión y riesgo de limpieza](AUDITORIA_QA_2026-12-26.md) |
| 2026-12-27 / 07 | M10 | No resuelto | Resuelto | [Suite original 84/84 local y CI; corrección de2e423](AUDITORIA_QA_2026-12-27.md) |
| 2026-12-27 / 07 | M07, M08, M09, L06 | No resuelto | No resuelto | [Reproducción independiente; audio intermitente](AUDITORIA_QA_2026-12-27.md) |
| 2026-12-27 / 07 | M11, L07 | — | No resuelto | [Reloj corrupto y comando incorrecto](AUDITORIA_QA_2026-12-27.md) |

## Reglas de seguimiento

- **No resuelto:** defecto o deuda confirmados, sin corrección demostrada.
- **Resuelto:** corrección verificada con la reproducción original y regresión; registrar SHA, evidencia y fecha.
- **Reabierto:** un defecto cerrado reaparece; mantener ID y conservar historial.
- **Pendiente de verificación:** cambio aparente, evidencia insuficiente o entorno no disponible; no contar como cerrado.
- **No aplica:** cambio aprobado de requisitos que elimina el supuesto; documentar motivo y evidencia.
- Severidad: High compromete avance o requisito esencial; Medium afecta validación/usabilidad/cobertura; Low deuda de bajo impacto.
- Añadir hallazgos nuevos con ID estable, nunca reciclar ID ni borrar anteriores. Actualizar última revisión, evidencia y SHA de cada fila. Mantener informes fechados y sincronizar la misma hoja de Drive. Solo documentar en qa/audit; no corregir código ni modificar main en la auditoría.
