# El cofre del tesoro · Instrucciones para Claude Code

Este archivo y `docs/BITACORA.md` son la versión vigente. El `CLAUDE.md` de la raíz solo lo importa para que Claude Code lo cargue al iniciar.

Juego infantil de la Escuela Bíblica de Vacaciones 2026. Los niños son arqueólogos en una expedición de época bíblica que recorre cinco niveles (**El Campamento Base**, **El Valle de las Aguas**, **La Cumbre de Piedra**, **El Oasis Escondido** y **El Santuario**). Cada nivel contiene 5 puntos y cada punto combina 3 ejercicios de trivia, con **dos dificultades por rango de edad** (Fácil 5–9 años y Difícil 10–14 años). Completar un nivel entrega un **Sello de Valor** para el cuaderno. Al reunir los cinco sellos, el jugador desbloquea una **Carta Sellada** que revela el mensaje final (no se abre un cofre físico al final). En la interfaz usa «nivel», «punto» y «ejercicio».

## Dónde trabajar y qué leer

Antes de crear o modificar la interfaz, lee [`DESIGN.md`](../DESIGN.md) y el [índice de prototipos HTML aprobados](design/prototypes/README.md). `DESIGN.md` rige las decisiones visuales; el GDD rige las mecánicas y el flujo; y `docs/Planificacion_Trivias_EBV_2026.md` contiene el guion completo de los 150 ejercicios (Fácil y Difícil) y los textos de la Carta Sellada. No confundas los prototipos HTML con una implementación de Godot: los controles de revisión y datos ficticios no deben formar parte de la UI final.

Trabaja desde la raíz del checkout del repositorio `ebv-2026`, donde está `project.godot`. En la PC original es `D:\Documentos\Godot_Proyects\Custom_Games\ebv-2026`. En una sesión remota usa siempre las rutas relativas del checkout y no presupongas acceso a OneDrive.

| Recurso | Ruta | Uso |
|---|---|---|
| Copia del GDD en el repositorio | `docs/El cofre del tesoro - Reglas de trivia.md` | Reglas oficiales de los **12 formatos**, 2 dificultades, pista opcional, las 5 zonas definitivas y el desenlace de la **Carta Sellada**. |
| Planificación completa de trivias | `docs/Planificacion_Trivias_EBV_2026.md` | Banco completo de los **150 ejercicios** (5 niveles × 5 puntos × 3 ejercicios × 2 dificultades), control anti-repetición, frases de los 5 sellos y mensaje final de la Carta. |
| Informe de continuidad | `docs/Informe de continuidad EBV 2026.md` | Resumen ejecutivo del estado del proyecto para retomar sesiones. |
| Pendientes | `docs/PENDIENTES.md` | Lista vigente de lo que falta, en orden de trabajo. |
| Guion de diálogos | `docs/GUION_DIALOGOS.md` | Guion de intervenciones de Emma y Lucca (inicio, 5 niveles, final y eventos extra). |
| Plan del sistema de diálogos | `docs/PLAN_SISTEMA_DIALOGOS.md` | Especificación técnica paso a paso del sistema propio de diálogos (`Resource` + `DialogueOverlay` + bus `Voice`) para implementar en Godot 4.8. |
| Bitácora | `docs/BITACORA.md` | Registra hitos, decisiones de alcance y pruebas. |
| Proyecto Godot | Raíz del checkout (`project.godot`) | Código, escenas, pruebas y recursos. |
| Guía visual | `DESIGN.md` | Identidad visual y especificaciones de las pantallas aprobadas. |
| Prototipos HTML | `docs/design/prototypes/` | Referencia de composición, estados e interacciones; no trasladar literalmente a Godot. |
| Recursos visuales | `assets/ui/README.md`, `assets/mapa/`, `assets/arca/`, `assets/branding/` | Recursos locales, paleta, tipografías, licencias y arte. |

Usa el skill instalado `alexmeckes/godot-claude-skills` si está disponible en tu entorno (`godot-code-gen`, `godot-scene-design`, `godot-interactive`).

## Gráficos y uso en Godot

- Los recursos de `assets/ui/`, `assets/arca/` y `assets/branding/` están aprobados para producción.
- **`assets/mapa/`:** Contiene las 6 ilustraciones actuales de los mapas en WebP, temporales y pendientes de actualizar (`mapa-general.webp`, `mapa-campamento-base.webp`, `mapa-valle-aguas.webp`, `mapa-cumbre-piedra.webp`, `mapa-oasis-escondido.webp`, `mapa-santuario.webp`) correspondientes a las cinco zonas (*El Campamento Base, El Valle de las Aguas, La Cumbre de Piedra, El Oasis Escondido y El Santuario*). Mantén las escenas desacopladas de los archivos de imagen.
- Muestra siempre los fondos conservando su proporción y calcula las áreas táctiles sobre el rectángulo visible de la imagen tras escalarla.

## Estado actual y orden de implementación

Las Fases 1 a 7 (base visual, las 10 trivias originales, punto jugable, portada con rig 2D, mapa, niveles, recompensas, cuaderno, desenlace y pantallas auxiliares) ya están implementadas y verificadas (cuatro pruebas en `tests/game/`: `game_flow_test`, `sealed_letter_test`, `difficulty_test` y `auxiliary_test`, más `theme_test` y las 13 del laboratorio según `docs/BITACORA.md`). También están implementados los formatos #11 y #12, la pista opcional, «¿Quién o qué es?», las dos dificultades y la Carta Sellada.

### Próximo trabajo (en este orden)

1. **[HECHO, 2026-12-21] Nuevos tipos de trivia #11 y #12 + pruebas en el laboratorio:**
   - Implementar **«¿Qué harías tú?»** (`WhatWouldYouDoExerciseData` o variante de `ChoiceExerciseData` con tarjeta/viñeta de situación cotidiana + 2 o 3 acciones).
   - Implementar **«Encuentra las diferencias»** (`SpotDifferenceExerciseData` y su vista reutilizando la lógica táctil de `SceneSearchExerciseData`, mostrando dos ilustraciones —arriba/abajo en vertical o lado a lado en ancho— y contador de 3 o 5 diferencias).
   - Registrar ambos formatos en `TriviaViewFactory`, crear datos de prueba ficticios en `data/lab/`, añadirlos a `scenes/lab/trivia_lab.tscn` y escribir sus **pruebas automatizadas completas** (acierto, error, pista opcional, segundo intento, ayuda, reinicio, doble toque y verificación de layout vertical y ancho).
2. **[HECHO, 2026-12-21] Pista opcional (`hint` vacío) y ampliación de «¿Quién o qué es?»:**
   - **[HECHO, 2026-12-21]** Actualizar `TriviaFeedback.show_error()` para que cuando `hint` esté vacío (`""`) no quede un texto en blanco ni un salto de línea sobrante, mostrando un mensaje breve de ánimo por defecto.
   - **[HECHO, 2026-12-21]** Actualizar `WhoIsExerciseData.get_format_name()` a `«¿Quién o qué es?»` (soportando retratos de personajes, objetos y lugares).
3. **[HECHO, 2026-12-21] Sistema de dos dificultades (Fácil 5–9 años / Difícil 10–14 años):**
   - Añadir `difficulty: StringName = &"junior"` (`&"junior"` / `&"senior"`) en `GameSettings` (`user://ajustes.json`).
   - Extender `LevelData` con `senior_points: Array[PointData]` (con *fallback* a `points` si está vacío) y métodos `get_points_for(difficulty)` / `get_point_for(index, difficulty)`, manteniendo el mismo mapa y posiciones.
   - Guardar el progreso **separado por dificultad** en `ProgressStore` (`user://progreso_junior.json` y `user://progreso_senior.json`) y exponer el selector de dificultad en «Opciones» (nunca directamente en la portada).
   - Los identificadores y textos viven en `Difficulty`; `ExpeditionProgress.difficulty` dice qué ejercicios cuenta. `senior_points` debe tener tantos puntos como `points`.
4. **[HECHO, 2026-12-21] Adaptación del desenlace a la Carta Sellada (Los 5 Sellos de Valor):**
   - Reemplazar la mecánica provisional de abrir un cofre físico por la **Carta Sellada**: los 5 niveles entregan los 5 Sellos de Valor (*Reverencia, Perdón, Amor y Respeto, Servicio, Confianza*), que el niño coloca en las 5 frases de la carta sobre Jesús para desbloquear y revelar el mensaje final (ver `docs/Planificacion_Trivias_EBV_2026.md`).
   - Textos en `data/carta/carta_sellada.tres`; reglas en `scripts/letter/`; pantallas en `scenes/letter/`.
5. **[HECHO, 2026-12-22] Fase 7 · Pantallas auxiliares (`auxiliares.html`):**
   - Instrucciones, pausa, salida con avance conservado, punto bloqueado, repetición, ajustes de audio y selector de dificultad, en `scenes/auxiliary/`.
   - `GameFlow` abre la pausa y sus ajustes de audio encima del punto, sin cerrarlo. Los avisos con varias acciones usan `InfoDialog.open_choices()`.
6. **[HECHO, 2026-12-22] Carga de la expedición real:**
   - 150 ejercicios en `data/expedicion/` (ver su README), abiertos por `scenes/game/game.tscn` y probados en `tests/content/`. Las pruebas de `tests/game/` siguen usando `data/expedicion_prueba/`.
7. **[HECHO, 2026-12-23] Exportación Web y PWA:**
   - `tools/exportar_web.ps1` genera `build/web/` y `build/pwa/` (instalable y sin conexión). Ver `docs/Exportacion_Web.md`.
8. **(PRÓXIMO) Revisión, pulido, sistema de diálogos, audio y prueba en dispositivos:**
   - Lista completa y orden en [`docs/PENDIENTES.md`](PENDIENTES.md). Sus «Propuestas sin confirmar» requieren la aprobación de Allan.
   - **Sistema de diálogos de Emma y Lucca [IMPLEMENTADO, 2026-12-23]:** código en `scripts/dialogue/` y `scenes/dialogue/`, textos en `data/dialogos/`, laboratorio en `scenes/lab/dialogue_lab.tscn`. Guion y disposición «Los dos» aprobados. Faltan 12 expresiones y 27 voces, que Allan entregará y se conectan solas por su nombre (`assets/personajes/README.md`, `assets/audio/dialogues/README.md`). Si cambia un texto, actualizar el guion y el `.tres`. Especificación en [`docs/PLAN_SISTEMA_DIALOGOS.md`](PLAN_SISTEMA_DIALOGOS.md) y el guion en [`docs/GUION_DIALOGOS.md`](GUION_DIALOGOS.md).
   - Publicada en https://ebv-2027.web.app (Firebase, proyecto `ebv-2027`).

### Notas de trabajo

- **Ilustraciones de los 42 ejercicios gráficos (`assets/trivias/`):** **73 / 73 (100 % completo e integrado)**, todas importadas a 512 px (WebP 0.85) y verificadas (`diferencias/`: 9/9 en `1152×864`, `escenas/`: 8/8, bases de `arma/`: 4/4, piezas de `arma/`: 16/16 con transparencia real, `tarjetas/`: 36/36; `assets/arca/` se reutiliza intacto en N1 y N2). Los 4 ejercicios de Nivel 5 ya apuntan a `assets/trivias/` y los 8 provisionales fueron retirados de `assets/provisional/`. Inventario en `assets/trivias/README.md`.
- **«Pareo» y «Elige todas las que encajan» solo con texto:** ambos formatos usan tarjetas de texto en Fácil y Difícil; en «Escoge la mejor opción» la imagen es opcional donde aporte (`N3-P3-E3` semáforo y `N5-P1-E2` maná). Actualizado en el GDD y la planificación.
- **Pruebas simultáneas:** ejecutar como máximo tres ventanas a la vez. Las fallas de «Cuenta y reparte» venían de esperas por fotogramas, ya corregidas con `FlowTestBase._wait()` (tiempo real); úsalo en pruebas nuevas en lugar de `create_timer()`. Un «Pareo» de Nivel 5 falló una vez sin causa confirmada.

## Código y verificación

- Usa Godot 4.8, GDScript tipado, 2D y renderizador Compatibility. Diseña para retrato en móvil y centra el área de juego en ventana ancha.
- Aplica POO y SOLID: la escena maneja la interacción, el `Resource` guarda los datos, el controlador gestiona la secuencia y el progreso, y la comunicación usa señales tipadas.
- En los `Resource`, inicializa las listas empaquetadas con `PackedStringArray()` / `PackedInt32Array()`, nunca con `[]`: en el editor funciona, pero en el juego exportado llegan vacías.
- Prueba cada trivia nueva por su entrada normal: acierto, error (con y sin pista), reintento, ayuda tras 2 errores, reinicio y protección contra doble toque.
- Para revisar cualquier ejercicio sin desbloquearlo, activa «Modo debug» en «Opciones». Solo aparece con `GameSettings.DEBUG_OPTION`; ponlo en `false` antes de compartir el juego. Con él activado, «Opciones» ofrece también «Laboratorios» (`scenes/debug/labs_screen.gd`): trivias y diálogos.
- Actualiza `docs/BITACORA.md` al cerrar cada hito.
