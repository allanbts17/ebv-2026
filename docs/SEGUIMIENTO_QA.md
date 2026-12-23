# Seguimiento acumulado de hallazgos QA · EBV 2026

Actualización: 2026-12-23 (Panamá), ejecución 03 manual. Rama permanente `qa/audit`. SHA de main revisado para **todos** los hallazgos: [`916f93c1876118a40e83e99f3dfb2a043e620f6f`](https://github.com/allanbts17/ebv-2026/commit/916f93c1876118a40e83e99f3dfb2a043e620f6f). SHA anterior: `6fc4c8ee02fe7cc43b2fb07f36ad69cb613ada04`.

- [Registro visual en Google Sheets](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit?usp=drivesdk)
- [Informe técnico más reciente](AUDITORIA_QA_2026-12-23.md)
- [Informe anterior](AUDITORIA_QA_2026-12-22_02.md)
- [Informe inicial](AUDITORIA_QA_2026-12-22.md)

## Resumen

| Severidad | No resuelto | Resuelto | Reabierto | Pendiente de verificación | No aplica | Total |
|---|---:|---:|---:|---:|---:|---:|
| High | 2 | 2 | 0 | 0 | 0 | 4 |
| Medium | 4 | 1 | 0 | 0 | 1 | 6 |
| Low | 2 | 1 | 0 | 0 | 0 | 3 |
| **Total** | **8** | **4** | **0** | **0** | **1** | **13** |

## Registro de hallazgos

| ID | Severidad | Estado | Hallazgo | Detectado | Última revisión | Resolución | Evidencia de última revisión | Código / referencia | Criterio de cierre |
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

## Historial de auditorías

| Fecha / corrida | SHA main | Regresión (suites / OK / fallos) | Sondas (OK / fallos) | Estático | Nuevos | Resueltos | Reabiertos | Abiertos | Informe |
|---|---|---|---|---:|---:|---:|---:|---:|---|
| 2026-12-22 / 01 inicial | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 13 | 0 | 0 | 13 | [01](AUDITORIA_QA_2026-12-22.md) |
| 2026-12-22 / 02 manual | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 0 | 0 | 0 | 13 | [02](AUDITORIA_QA_2026-12-22_02.md) |
| 2026-12-23 / 03 manual | `916f93c` | 23 / 2884 / 0 | 385 / 6 | 376 | 0 | 4 | 0 | 8 | [03](AUDITORIA_QA_2026-12-23.md) |

### Historial de cambios de estado

| Fecha / corrida | IDs | Estado anterior | Estado nuevo | Evidencia |
|---|---|---|---|---|
| 2026-12-22 / 01 | H01–H04, M01–M06, L01–L03 | — | No resuelto | [Primera identificación](AUDITORIA_QA_2026-12-22.md) |
| 2026-12-22 / 02 | H01–H04, M01–M06, L01–L03 | No resuelto | No resuelto | [Reejecución sin cambios de código; persistencia confirmada](AUDITORIA_QA_2026-12-22_02.md) |
| 2026-12-23 / 03 | H01, H02, M01, L01 | No resuelto | Resuelto | [Reproducciones y regresión correctas](AUDITORIA_QA_2026-12-23.md) |
| 2026-12-23 / 03 | M05 | No resuelto | No aplica | [Guion vigente ahora exige solo texto](AUDITORIA_QA_2026-12-23.md) |
| 2026-12-23 / 03 | H03, H04, M02–M04, M06, L02, L03 | No resuelto | No resuelto | [Persistencia confirmada](AUDITORIA_QA_2026-12-23.md) |

## Reglas de seguimiento

- **No resuelto:** defecto o deuda confirmados, sin corrección demostrada.
- **Resuelto:** corrección verificada con la reproducción original y regresión; registrar SHA, evidencia y fecha.
- **Reabierto:** un defecto cerrado reaparece; mantener ID y conservar historial.
- **Pendiente de verificación:** cambio aparente, evidencia insuficiente o entorno no disponible; no contar como cerrado.
- **No aplica:** cambio aprobado de requisitos que elimina el supuesto; documentar motivo y evidencia.
- Severidad: High compromete avance o requisito esencial; Medium afecta validación/usabilidad/cobertura; Low deuda de bajo impacto.
- Añadir hallazgos nuevos con ID estable, nunca reciclar ID ni borrar anteriores. Actualizar última revisión, evidencia y SHA de cada fila. Mantener informes fechados y sincronizar la misma hoja de Drive. Solo documentar en qa/audit; no corregir código ni modificar main en la auditoría.
