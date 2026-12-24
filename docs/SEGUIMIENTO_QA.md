# Seguimiento acumulado de hallazgos QA · EBV 2026

Actualización: 2026-12-24 (Panamá), ejecución 04 manual mediante GitHub Actions. Rama permanente `qa/audit`. SHA de main revisado: [`786c6fc420ae5086a3e2dc968812abe0e3cda172`](https://github.com/allanbts17/ebv-2026/commit/786c6fc420ae5086a3e2dc968812abe0e3cda172); SHA anterior: `916f93c1876118a40e83e99f3dfb2a043e620f6f`. SHA ejecutado en CI: [`230fbc2dc074bf8f26ad026d03a148c22a295ed4`](https://github.com/allanbts17/ebv-2026/commit/230fbc2dc074bf8f26ad026d03a148c22a295ed4). Regresión completa; auditoría integral parcial (sondas independientes y análisis estático exhaustivo pendientes).

- [Registro visual en Google Sheets](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit?usp=drivesdk)
- [Informe técnico más reciente](AUDITORIA_QA_2026-12-24.md)
- [Informe anterior (23 dic)](AUDITORIA_QA_2026-12-23.md)
- [Informe anterior](AUDITORIA_QA_2026-12-22_02.md)
- [Informe inicial](AUDITORIA_QA_2026-12-22.md)

## Resumen

| Severidad | No resuelto | Resuelto | Reabierto | Pendiente de verificación | No aplica | Total |
|---|---:|---:|---:|---:|---:|---:|
| High | 0 | 4 | 0 | 0 | 0 | 4 |
| Medium | 0 | 5 | 0 | 0 | 1 | 6 |
| Low | 1 | 3 | 0 | 0 | 0 | 4 |
| **Total** | **1** | **12** | **0** | **0** | **1** | **14** |

## Registro de hallazgos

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

## Historial de auditorías

| Fecha / corrida | SHA main | Regresión (suites / OK / fallos) | Sondas (OK / fallos) | Estático | Nuevos | Resueltos | Reabiertos | Abiertos | Informe |
|---|---|---|---|---:|---:|---:|---:|---:|---|
| 2026-12-22 / 01 inicial | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 13 | 0 | 0 | 13 | [01](AUDITORIA_QA_2026-12-22.md) |
| 2026-12-22 / 02 manual | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 0 | 0 | 0 | 13 | [02](AUDITORIA_QA_2026-12-22_02.md) |
| 2026-12-23 / 03 manual | `916f93c` | 23 / 2884 / 0 | 385 / 6 | 376 | 0 | 4 | 0 | 8 | [03](AUDITORIA_QA_2026-12-23.md) |
| 2026-12-24 / 04 manual CI | `786c6fc` | 32 / 3446 / 0 | No ejecutadas por separado | Parcial | 1 | 8 | 0 | 1 | [04](AUDITORIA_QA_2026-12-24.md) |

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

## Reglas de seguimiento

- **No resuelto:** defecto o deuda confirmados, sin corrección demostrada.
- **Resuelto:** corrección verificada con la reproducción original y regresión; registrar SHA, evidencia y fecha.
- **Reabierto:** un defecto cerrado reaparece; mantener ID y conservar historial.
- **Pendiente de verificación:** cambio aparente, evidencia insuficiente o entorno no disponible; no contar como cerrado.
- **No aplica:** cambio aprobado de requisitos que elimina el supuesto; documentar motivo y evidencia.
- Severidad: High compromete avance o requisito esencial; Medium afecta validación/usabilidad/cobertura; Low deuda de bajo impacto.
- Añadir hallazgos nuevos con ID estable, nunca reciclar ID ni borrar anteriores. Actualizar última revisión, evidencia y SHA de cada fila. Mantener informes fechados y sincronizar la misma hoja de Drive. Solo documentar en qa/audit; no corregir código ni modificar main en la auditoría.
