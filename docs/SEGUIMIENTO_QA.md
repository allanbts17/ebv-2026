# Seguimiento acumulado de hallazgos QA · EBV 2026

Actualización: 2026-12-25 (Panamá), ejecución 05 manual. Rama permanente `qa/audit`. SHA de main revisado: [`02c3b03540710c6b204712c94984ba022c0563bc`](https://github.com/allanbts17/ebv-2026/commit/02c3b03540710c6b204712c94984ba022c0563bc); SHA anterior: `786c6fc420ae5086a3e2dc968812abe0e3cda172`. SHA ejecutado en CI: [`181c790fe89b3320b9401c61dc9771dd39e2582f`](https://github.com/allanbts17/ebv-2026/commit/181c790fe89b3320b9401c61dc9771dd39e2582f). Regresión local y CI, sondas independientes y cargas estáticas completadas; validación gráfica/dispositivos pendiente.

- [Registro visual en Google Sheets](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit?usp=drivesdk)
- [Informe técnico más reciente](AUDITORIA_QA_2026-12-25.md)
- [Informe anterior (24 dic)](AUDITORIA_QA_2026-12-24.md)
- [Informe anterior (23 dic)](AUDITORIA_QA_2026-12-23.md)
- [Informe anterior](AUDITORIA_QA_2026-12-22_02.md)
- [Informe inicial](AUDITORIA_QA_2026-12-22.md)

## Resumen

| Severidad | No resuelto | Resuelto | Reabierto | Pendiente de verificación | No aplica | Total |
|---|---:|---:|---:|---:|---:|---:|
| High | 0 | 4 | 0 | 0 | 0 | 4 |
| Medium | 2 | 5 | 0 | 0 | 1 | 8 |
| Low | 1 | 4 | 0 | 0 | 0 | 5 |
| **Total** | **3** | **13** | **0** | **0** | **1** | **17** |

## Registro de hallazgos

| ID | Severidad | Estado | Hallazgo | Detectado | Última revisión | Resolución | Evidencia de última revisión | Código / referencia | Criterio de cierre |
|---|---|---|---|---|---|---|---|---|---|
| H01 | High | Resuelto | Cuenta y reparte rechaza 11+1 | 2026-12-22 | 2026-12-25 | 2026-12-23 | P02 independiente: reparto 11+1 válido, 12 válido y 0/13/-1 rechazados; estado de canastas correcto. count_share_flow_test 73 OK. El guion unificado ya no exige el antiguo 11+1, pero la capacidad sigue verificada. | `scripts/trivia/count_share_exercise_data.gd:9,49-59; tests/lab/count_share_flow_test.gd` | Aceptar 11+1, adaptar fichas y completar el reto con y sin ayuda. |
| H02 | High | Resuelto | Arma la escena no admite distractores ni 5 piezas | 2026-12-22 | 2026-12-25 | 2026-12-23 | P03 independiente: cuatro piezas con distractor y cinco piezas válidas; destino imposible rechazado. scene_build_flow_test 87 OK; cinco zonas reales completadas en ambas modalidades. | `scripts/trivia/scene_build_exercise_data.gd:7-11,50-69; tests/lab/scene_build_flow_test.gd` | Desacoplar piezas y lugares; probar distractores y cinco piezas. |
| H03 | High | Resuelto | Progreso corrupto puede impedir avance | 2026-12-22 | 2026-12-25 | 2026-12-24 | P01 independiente: done=999, negativo, fraccionario, texto, nulo y desbordamiento descartados en ambos modos; avance posterior y reapertura. progress_integrity_test 52 OK. | `tests/game/progress_integrity_test.gd:20-61; scripts/progress/expedition_progress.gd:310-350` | Sanear o rechazar datos inválidos; verificar reapertura y desbloqueo. |
| H04 | High | Resuelto | Error de escritura no se comunica al jugador | 2026-12-22 | 2026-12-25 | 2026-12-24 | Reproducción original de acierto/avance: progress_integrity_test 52 OK y score_test 79 OK; fallo inducido de commit conserva memoria/disco y reintento correcto. Nuevo caso de salida sin acierto se registra aparte como M08. | `tests/game/progress_integrity_test.gd; tests/game/score_test.gd:210-223; scenes/point/point_session.gd:124-164` | Gestionar error, reintentar, preservar versión válida y guardar de forma segura. |
| M01 | Medium | Resuelto | Opciones largas desbordan tarjetas | 2026-12-22 | 2026-12-25 | 2026-12-23 | choice_flow_test 82 OK, incluidas tarjetas largas en vertical/ancho con error y acierto; 5 suites de contenido real (1605 OK). Render físico no evaluado. | `tests/lab/choice_flow_test.gd:97-160; tests/content/expedition_content_test.gd:129-160` | Ajustar altura y espacio de insignia; validar textos reales en pantalla. |
| M02 | Medium | Resuelto | Zonas de búsqueda superpuestas admitidas | 2026-12-22 | 2026-12-25 | 2026-12-24 | P07 independiente: rectángulos idénticos y centros coincidentes rechazados, solape intencional con prioridad pequeña y región grande alcanzable. trivia_validation_test 41 OK y contenido real validado. | `scripts/trivia/scene_search_exercise_data.gd:30-47; tests/game/trivia_validation_test.gd; tests/content/expedition_content_test.gd:161-190` | Validar solapamiento y separación; probar toques en cada objetivo. |
| M03 | Medium | Resuelto | Recurso base válido sin fábrica compatible | 2026-12-22 | 2026-12-25 | 2026-12-24 | P04 independiente: recurso base y nulo rechazados; 83 recursos reales y 44 ejemplos de laboratorio válidos con fábrica; trivia_validation_test 41 OK, expedición inválida no permite avanzar. | `scripts/trivia/trivia_exercise_data.gd:6-47; scenes/trivia/trivia_view_factory.gd; tests/game/trivia_validation_test.gd` | Validar formato registrado; manejar recursos inválidos sin iniciar ronda. |
| M04 | Medium | Resuelto | Opciones vacías y caracteres no válidos aceptados | 2026-12-22 | 2026-12-25 | 2026-12-24 | P05/P06 independientes: opciones vacías y espacios, palabras con signos/cifras rechazados; tildes y ñ admitidas. trivia_validation_test 41 OK. | `tests/game/trivia_validation_test.gd:18-36; scripts/trivia/word_order_exercise_data.gd:29-35` | Validar textos y caracteres admitidos, incluyendo tildes. |
| M05 | Medium | No aplica | Pareo y Elige todas no admiten imágenes requeridas | 2026-12-22 | 2026-12-25 | — | No aplica: GDD vigente excluye Pareo y Elige todas de los 75 retos reales; docs/CLAUDE.md define ambos solo texto. Fábrica y suites de laboratorio siguen disponibles. | `docs/CLAUDE.md:44; docs/El cofre del tesoro - Reglas de trivia.md (formatos); tests/lab/pairing_flow_test.gd; tests/lab/select_all_flow_test.gd` | Añadir imágenes opcionales y validar las exigidas por guion. |
| M06 | Medium | Resuelto | Suite original no automatizable headless/CI | 2026-12-22 | 2026-12-25 | 2026-12-24 | Godot 4.8 local y CI: 35/35 suites, 3835 OK en cada ejecución, exit 0. Importación inicial con errores de caché, segunda limpia; runner aislado y artefacto godot-qa-logs 17828132373. | `.github/workflows/qa.yml; tools/run_qa.py; tests/flow_test_base.gd:27-42` | Modo sin captura, runner aislado, CI y prueba visual por separado. |
| M07 | Medium | No resuelto | Puntaje guardado imposible se acepta como récord | 2026-12-25 | 2026-12-25 | — | Sonda JSON con primer desafío completado y best=999999: carga 999999, máximo del desafío 450. Total inválido y récord inalcanzable en juego normal; sin modificar avance legítimo. | `scripts/scoring/score_book.gd:6,18-22,46-70,78-81; scripts/progress/expedition_progress.gd:221-224,310-337; scripts/scoring/scoring_rules.gd:78-79` | Validar máximo por desafío y reglas de puntaje al cargar/registrar, preservar retos completados; probar valores 450/451/999999 y puntuaciones parciales corruptas. |
| M08 | Medium | No resuelto | Fallo de guardado al salir de reto no resuelto pierde tiempo y errores | 2026-12-25 | 2026-12-25 | — | Sonda PointSession: 10 s, 2 errores, .tmp bloqueado, leave() emite salida, no abre diálogo y recarga sin intento. Persistencia del nuevo sistema de puntos; no es el antiguo caso de acierto H04. | `scenes/point/point_session.gd:120-135,167-173; docs/El cofre del tesoro - Reglas de trivia.md:25` | Avisar y permitir reintentar o salir explícitamente sin guardar; conservar tiempo/errores al reabrir y probar fallo de escritura y expiración. |
| L01 | Low | Resuelto | Ruta de estado compartida en laboratorio | 2026-12-22 | 2026-12-25 | 2026-12-23 | LabFlowTest mantiene rutas por prueba; runner comprueba user:// aislado. 19 suites de laboratorio, 1282 OK sin colisiones observadas. | `tests/lab/lab_flow_test.gd:14-21; tools/run_qa.py; tests/flow_test_base.gd:27-42` | Asignar estado y capturas exclusivos a cada prueba. |
| L02 | Low | Resuelto | GameFlow concentra responsabilidades | 2026-12-22 | 2026-12-25 | 2026-12-24 | GameProfile gestiona ajustes, persistencia, sellos/carta y diálogo; GameFlow 509 líneas, coordinación. game_flow_test 266 OK, difficulty_test 72 y dialogue_test 64. | `scripts/progress/game_profile.gd; scenes/game/game_flow.gd:1-14; tests/game/game_flow_test.gd` | Extraer colaboradores cuando crezca; conservar pruebas de contrato. |
| L03 | Low | Resuelto | Comentario de PointSession desactualizado | 2026-12-22 | 2026-12-25 | 2026-12-24 | Comentario PointSession describe Continuar y confirmar salida con acierto; progress_integrity_test 52 OK, point_flow_test 72 OK. | `scenes/point/point_session.gd:3-8,118-135; tests/game/progress_integrity_test.gd; tests/lab/point_flow_test.gd` | Alinear comentario con regla vigente; preservar tests de salida. |
| L04 | Low | Resuelto | Planificación maestra no distingue migración futura de contenido implementado | 2026-12-24 | 2026-12-25 | 2026-12-25 | Planificación, GDD, CLAUDE, README y bitácora coinciden con banco operativo. Sondas: 75 retos lógicos, 67 compartidos y 8 variantes (83 archivos), 9 dinámicos × 5 = 45; 5 suites de contenido pasan en ambos modos. Cobertura documental de dispositivos se registra aparte L05. | `docs/Planificacion_Trivias_EBV_2026.md:1-20; data/expedicion/README.md:1-9; docs/BITACORA.md:360-367; tests/content/expedition_content_test.gd:37-80` | Etiquetar versión planificada y vigente, con aprobación y momento de migración, y mantener alineadas pruebas/documentos. |
| L05 | Low | No resuelto | Checklist de revisión de pantallas/dispositivos conserva 12 formatos | 2026-12-25 | 2026-12-25 | — | PENDIENTES líneas 93 y 136 piden todos los 12 formatos, pero se cuentan 17 activos y 21 registrados. La sección dinámica sí reconoce los 9 nuevos; no se evidencia omisión de pruebas automatizadas. | `docs/PENDIENTES.md:35,39-45,93,136; docs/BITACORA.md:491; scripts/trivia/trivia_exercise_data.gd:6-28` | Aclarar 17 activos (8 clásicos + 9 dinámicos) y 4 clásicos solo disponibles/laboratorio; adaptar checklist de pantallas y dispositivos. |

## Historial de auditorías

| Fecha / corrida | SHA main | Regresión (suites / OK / fallos) | Sondas (OK / fallos) | Estático | Nuevos | Resueltos | Reabiertos | Abiertos | Informe |
|---|---|---|---|---:|---:|---:|---:|---:|---|
| 2026-12-22 / 01 inicial | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 13 | 0 | 0 | 13 | [01](AUDITORIA_QA_2026-12-22.md) |
| 2026-12-22 / 02 manual | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 0 | 0 | 0 | 13 | [02](AUDITORIA_QA_2026-12-22_02.md) |
| 2026-12-23 / 03 manual | `916f93c` | 23 / 2884 / 0 | 385 / 6 | 376 | 0 | 4 | 0 | 8 | [03](AUDITORIA_QA_2026-12-23.md) |
| 2026-12-24 / 04 manual CI | `786c6fc` | 32 / 3446 / 0 | No ejecutadas por separado | Parcial | 1 | 8 | 0 | 1 | [04](AUDITORIA_QA_2026-12-24.md) |
| 2026-12-25 / 05 manual local + CI | `02c3b03` | 35 / 3835 / 0 | 498 / 2 | 451 | 3 | 1 | 0 | 3 | [05](AUDITORIA_QA_2026-12-25.md) |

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

## Reglas de seguimiento

- **No resuelto:** defecto o deuda confirmados, sin corrección demostrada.
- **Resuelto:** corrección verificada con la reproducción original y regresión; registrar SHA, evidencia y fecha.
- **Reabierto:** un defecto cerrado reaparece; mantener ID y conservar historial.
- **Pendiente de verificación:** cambio aparente, evidencia insuficiente o entorno no disponible; no contar como cerrado.
- **No aplica:** cambio aprobado de requisitos que elimina el supuesto; documentar motivo y evidencia.
- Severidad: High compromete avance o requisito esencial; Medium afecta validación/usabilidad/cobertura; Low deuda de bajo impacto.
- Añadir hallazgos nuevos con ID estable, nunca reciclar ID ni borrar anteriores. Actualizar última revisión, evidencia y SHA de cada fila. Mantener informes fechados y sincronizar la misma hoja de Drive. Solo documentar en qa/audit; no corregir código ni modificar main en la auditoría.
