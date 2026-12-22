# Seguimiento acumulado de hallazgos QA · EBV 2026

Actualización: 2026-12-22 (Panamá), ejecución 02 manual. Rama permanente `qa/audit`. SHA de main revisado para **todos** los hallazgos de esta tabla: [`6fc4c8ee02fe7cc43b2fb07f36ad69cb613ada04`](https://github.com/allanbts17/ebv-2026/commit/6fc4c8ee02fe7cc43b2fb07f36ad69cb613ada04).

- [Registro visual en Google Sheets](https://docs.google.com/spreadsheets/d/1Qg976gGnPc9SaqB9i61aPKc8KgDWYZJxxKqX3xbDvOM/edit?usp=drivesdk)
- [Informe técnico más reciente](AUDITORIA_QA_2026-12-22_02.md)
- [Informe inicial](AUDITORIA_QA_2026-12-22.md)

## Resumen

| Severidad | No resuelto | Resuelto | Reabierto | Pendiente de verificación | No aplica | Total |
|---|---:|---:|---:|---:|---:|---:|
| High | 4 | 0 | 0 | 0 | 0 | 4 |
| Medium | 6 | 0 | 0 | 0 | 0 | 6 |
| Low | 3 | 0 | 0 | 0 | 0 | 3 |
| **Total** | **13** | **0** | **0** | **0** | **0** | **0** | **13** |

## Registro de hallazgos

| ID | Severidad | Estado | Hallazgo | Detectado | Última revisión | Resolución | Evidencia de última revisión | Código / referencia | Criterio de cierre |
|---|---|---|---|---|---|---|---|---|---|
| H01 | High | No resuelto | Cuenta y reparte rechaza 11+1 | 2026-12-22 | 2026-12-22 | — | P02: is_valid() = false para [11,1], requisito N4-P1-E2 Difícil. | `scripts/trivia/count_share_exercise_data.gd:7-9,48-59` | Aceptar 11+1, adaptar fichas y completar el reto con y sin ayuda. |
| H02 | High | No resuelto | Arma la escena no admite distractores ni 5 piezas | 2026-12-22 | 2026-12-22 | — | P03: 4 piezas y 3 lugares válidos rechazados; máximo 4. | `scripts/trivia/scene_build_exercise_data.gd:9-10,45-60` | Desacoplar piezas y lugares; probar distractores y cinco piezas. |
| H03 | High | No resuelto | Progreso corrupto puede impedir avance | 2026-12-22 | 2026-12-22 | — | P01: done=999, índice 2, record_exercise=false; no sanea. | `scripts/progress/expedition_progress.gd:59-63,158-199; progress_store.gd:34-46` | Sanear o rechazar datos inválidos; verificar reapertura y desbloqueo. |
| H04 | High | No resuelto | Error de escritura no se comunica al jugador | 2026-12-22 | 2026-12-22 | — | S08: error 7; índice=1, done=1 en memoria; tras recargar done=0. | `scripts/progress/progress_store.gd:49-62; scenes/point/point_session.gd:81-83,107-117` | Gestionar error, reintentar, preservar versión válida y guardar de forma segura. |
| M01 | Medium | No resuelto | Opciones largas desbordan tarjetas | 2026-12-22 | 2026-12-22 | — | S09: tarjeta 676×112, contenido 640×182, interseca insignia. Medición geométrica, no visual. | `scenes/trivia/choice/choice_exercise.gd:68-74; choice_card.gd:59-69` | Ajustar altura y espacio de insignia; validar textos reales en pantalla. |
| M02 | Medium | No resuelto | Zonas de búsqueda superpuestas admitidas | 2026-12-22 | 2026-12-22 | — | P07: dos Rect2 idénticos válidos; bloqueo táctil es riesgo no reproducido. | `scripts/trivia/scene_search_exercise_data.gd:26-36` | Validar solapamiento y separación; probar toques en cada objetivo. |
| M03 | Medium | No resuelto | Recurso base válido sin fábrica compatible | 2026-12-22 | 2026-12-22 | — | P04: recurso genérico con prompt pasa validación; fábrica devuelve null. | `scripts/trivia/trivia_exercise_data.gd:13-18; scenes/trivia/trivia_view_factory.gd:19-45` | Validar formato registrado; manejar recursos inválidos sin iniciar ronda. |
| M04 | Medium | No resuelto | Opciones vacías y caracteres no válidos aceptados | 2026-12-22 | 2026-12-22 | — | P05: respuesta correcta vacía válida; P06: A-2 válido. | `scripts/trivia/choice_exercise_data.gd:31-40; word_order_exercise_data.gd:29-32` | Validar textos y caracteres admitidos, incluyendo tildes. |
| M05 | Medium | No resuelto | Pareo y Elige todas no admiten imágenes requeridas | 2026-12-22 | 2026-12-22 | — | Contrato de datos/vistas sigue siendo textual; planificación Fácil requiere imágenes. | `scripts/trivia/pairing_exercise_data.gd:10-11; select_all_exercise_data.gd:9-14` | Añadir imágenes opcionales y validar las exigidas por guion. |
| M06 | Medium | No resuelto | Suite original no automatizable headless/CI | 2026-12-22 | 2026-12-22 | — | theme_test original: timeout 25 s (124), tras 20 comprobaciones; no workflow. | `tests/flow_test_base.gd:104-107; .github/workflows ausente` | Modo sin captura, runner aislado, CI y prueba visual por separado. |
| L01 | Low | No resuelto | Ruta de estado compartida en laboratorio | 2026-12-22 | 2026-12-22 | — | Inspección: test_progreso.json compartido y borrado al iniciar; no interferencia con XDG aislado. | `tests/lab/lab_flow_test.gd:8,14-17` | Asignar estado y capturas exclusivos a cada prueba. |
| L02 | Low | No resuelto | GameFlow concentra responsabilidades | 2026-12-22 | 2026-12-22 | — | Inspección: archivo 439 líneas; navegación, pausa, diálogos, persistencia y ajustes. | `scenes/game/game_flow.gd` | Extraer colaboradores cuando crezca; conservar pruebas de contrato. |
| L03 | Low | No resuelto | Comentario de PointSession desactualizado | 2026-12-22 | 2026-12-22 | — | Inspección: comentario contradice guardado en salida confirmada (fase 7). | `scenes/point/point_session.gd:3-5,67-78` | Alinear comentario con regla vigente; preservar tests de salida. |

## Historial de auditorías

| Fecha / corrida | SHA main | Regresión (suites / OK / fallos) | Sondas (OK / fallos) | Estático | Nuevos | Resueltos | Reabiertos | Abiertos | Informe |
|---|---|---|---|---:|---:|---:|---:|---:|---|
| 2026-12-22 / 01 inicial | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 13 | 0 | 0 | 13 | [01](AUDITORIA_QA_2026-12-22.md) |
| 2026-12-22 / 02 manual | `6fc4c8e` | 18 / 1427 / 0 | 92 / 7 | 213 | 0 | 0 | 0 | 13 | [02](AUDITORIA_QA_2026-12-22_02.md) |

### Historial de cambios de estado

| Fecha / corrida | IDs | Estado anterior | Estado nuevo | Evidencia |
|---|---|---|---|---|
| 2026-12-22 / 01 | H01–H04, M01–M06, L01–L03 | — | No resuelto | [Primera identificación](AUDITORIA_QA_2026-12-22.md) |
| 2026-12-22 / 02 | H01–H04, M01–M06, L01–L03 | No resuelto | No resuelto | [Reejecución sin cambios de código; persistencia confirmada](AUDITORIA_QA_2026-12-22_02.md) |

## Reglas de seguimiento

- **No resuelto:** defecto o deuda confirmados, sin corrección demostrada.
- **Resuelto:** corrección verificada con la reproducción original y regresión; registrar SHA, evidencia y fecha.
- **Reabierto:** un defecto cerrado reaparece; mantener ID y conservar historial.
- **Pendiente de verificación:** cambio aparente, evidencia insuficiente o entorno no disponible; no contar como cerrado.
- **No aplica:** cambio aprobado de requisitos que elimina el supuesto; documentar motivo y evidencia.
- Severidad: High compromete avance o requisito esencial; Medium afecta validación/usabilidad/cobertura; Low deuda de bajo impacto.
- Añadir hallazgos nuevos con ID estable, nunca reciclar ID ni borrar anteriores. Actualizar última revisión, evidencia y SHA de cada fila. Mantener informes fechados y sincronizar la misma hoja de Drive. Solo documentar en qa/audit; no corregir código ni modificar main en la auditoría.
