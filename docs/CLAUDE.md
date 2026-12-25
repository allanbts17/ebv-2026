# El cofre del tesoro · Instrucciones para Claude Code

Este archivo y `docs/BITACORA.md` son la versión vigente. El `CLAUDE.md` de la raíz solo lo importa para que Claude Code lo cargue al iniciar.

Juego infantil de la Escuela Bíblica de Vacaciones 2026. Los niños son arqueólogos en una expedición de época bíblica que recorre cinco zonas (**El Campamento Base**, **El Valle de las Aguas**, **La Cumbre de Piedra**, **El Oasis Escondido** y **El Santuario**). Cada zona contiene 5 desafíos y cada desafío combina 3 retos. Hay un solo banco de 75 retos y **dos modos por rango de edad** (Fácil, con pistas, 5–9 años; Normal, sin pistas, 10–14 años). Completar una zona entrega un **Sello de Valor** para el cuaderno. Al reunir los cinco sellos, el jugador desbloquea una **Carta Sellada** que revela el mensaje final (no se abre un cofre físico al final). En la interfaz y la documentación usa «zona» (cada uno de los 5 mapas), «desafío» (cada círculo del mapa) y «reto» (cada actividad), nunca «nivel», «zona desafío», «punto», «ejercicio» ni «trivia»; «puntos» es solo el puntaje. En el código, los archivos y el guardado se conservan `Level` (zona), `Point` (desafío), `Exercise` y `Trivia` (reto). En la bitácora, las entradas anteriores al 2026-12-24 usan los nombres viejos. Los modos son «Fácil» y «Normal».

## Dónde trabajar y qué leer

Antes de crear o modificar la interfaz, lee [`DESIGN.md`](../DESIGN.md) y el [índice de prototipos HTML aprobados](design/prototypes/README.md). `DESIGN.md` rige las decisiones visuales; el GDD rige las mecánicas y el flujo; y `docs/Planificacion_Trivias_EBV_2026.md` contiene el guion completo de los 75 retos y los textos de la Carta Sellada. No confundas los prototipos HTML con una implementación de Godot: los controles de revisión y datos ficticios no deben formar parte de la UI final.

Trabaja desde la raíz del checkout del repositorio `ebv-2026`, donde está `project.godot`. En la PC original es `D:\Documentos\Godot_Proyects\Custom_Games\ebv-2026`. En una sesión remota usa siempre las rutas relativas del checkout y no presupongas acceso a OneDrive.

| Recurso | Ruta | Uso |
|---|---|---|
| Copia del GDD en el repositorio | `docs/El cofre del tesoro - Reglas de trivia.md` | Reglas oficiales del juego: formatos, dificultades, zonas y desenlace. |
| Planificación completa de los retos | `docs/Planificacion_Trivias_EBV_2026.md` | Guion de los 75 retos y textos de la Carta Sellada. |
| Informe de continuidad | `docs/Informe de continuidad EBV 2026.md` | Resumen del proyecto para retomar sesiones. |
| Pendientes | `docs/PENDIENTES.md` | Lo que falta, en orden de trabajo. |
| Guion de diálogos | `docs/GUION_DIALOGOS.md` | Textos de Sofía y Mateo. |
| Plan del sistema de diálogos | `docs/PLAN_SISTEMA_DIALOGOS.md` | Especificación original del sistema, ya implementado. |
| Bitácora | `docs/BITACORA.md` | Hitos, decisiones y pruebas. |
| Proyecto Godot | Raíz del checkout (`project.godot`) | Código, escenas, pruebas y recursos. |
| Guía visual | `DESIGN.md` | Identidad visual y pantallas aprobadas. |
| Prototipos HTML | `docs/design/prototypes/` | Referencia visual; no trasladar literalmente a Godot. |
| Recursos visuales | `assets/ui/README.md`, `assets/mapa/`, `assets/arca/`, `assets/branding/` | Recursos, paleta, tipografías, licencias y arte. |

Usa el skill instalado `alexmeckes/godot-claude-skills` si está disponible en tu entorno (`godot-code-gen`, `godot-scene-design`, `godot-interactive`).

## Gráficos y uso en Godot

- Los recursos de `assets/ui/`, `assets/arca/` y `assets/branding/` están aprobados para producción.
- **`assets/mapa/`:** seis mapas WebP. los seis fondos están migrados a la estética vectorial de detalle intermedio en la rama de revisión. Oasis Escondido es el piloto aprobado; la aprobación visual individual del resto está pendiente. Ver `docs/design/mapas-vectoriales.md`. Consulta las etapas de `DESIGN.md` antes de cambiar recursos. Mantén escenas desacopladas de imágenes.
- **Personajes:** conservar `assets/branding/` y la portada original. Usar `assets/personajes/{mateo,sofia}/base.webp` en diálogos; sus rigs mantienen respiración y gestos, y requieren nuevos parches vectoriales para el parpadeo.
- Muestra siempre los fondos conservando su proporción y calcula las áreas táctiles sobre el rectángulo visible de la imagen tras escalarla.

## Estado y próximo trabajo

El juego está completo y publicado en https://ebv-2027.web.app. Lo que falta, en orden, está en [`docs/PENDIENTES.md`](PENDIENTES.md); sus «Propuestas sin confirmar» requieren la aprobación de Allan.

## Reglas técnicas vigentes

- **Modos Fácil y Normal:** identificadores y textos en `Difficulty`; `Difficulty.shows_guides()` decide los apoyos (lectura automática, pista escrita, señales, símbolos de la carta). El avance se guarda separado por modo. `senior_points` repite los retos de `points`, salvo los 8 con variante `_facil`/`_reto` (rompecabezas y diferencias), y debe tener tantos desafíos como `points`. El selector va en «Opciones», nunca en la portada.
- **Contenido:** los 75 retos están en `data/expedicion/` (ver su README). `tests/content/` los prueba; `tests/game/` usa `data/expedicion_prueba/`.
- **Formatos:** se registran en `TriviaExerciseData.VIEW_SCENES`; sin registro, el reto no es válido. «Pareo» y «Elige todas las que encajan» llevan solo texto. `hint` puede quedar vacío. Al comprobar, las opciones cambian solo de color y gancho, sin textos que empujen el contenido; el mensaje va en el panel de abajo. Las búsquedas marcan con `OvalMark`. Un formato que termina solo devuelve `true` en `finishes_by_itself()`. En «Excavación», `has_round_images` recorta en círculo las ilustraciones con fondo propio.
- **Pruebas dinámicas:** los 9 formatos nuevos aparecen una vez en cada zona. Sus apoyos dependen de `TriviaExerciseView.with_clues` (activo en Fácil), no de los datos. La pausa detiene el reto con `process_mode`. Ejemplos en el laboratorio (`TriviaLab.new_samples`) y diseño en `docs/PLAN_NUEVAS_PRUEBAS.md`.
- **Carta Sellada:** textos en `data/carta/carta_sellada.tres`, reglas en `scripts/letter/`, pantallas en `scenes/letter/`.
- **Pausa y avisos:** `PointPause` abre la pausa encima del desafío, sin cerrarlo; lo comparten `GameFlow` y el laboratorio. El laboratorio juega con `PointSession`: no le des una ronda propia. Los avisos con varias acciones usan `InfoDialog.open_choices()`.
- **Tiempo y puntaje:** reglas en `data/puntuacion/reglas.tres` (`ScoringRules`), que debe tener el tiempo de cada formato nuevo; código en `scripts/scoring/`. `PointSession` lleva el intento (`PointRun`) y el avance guarda los puntajes (`ScoreBook`). `SandClock` y `StarRow` son dibujos provisionales. El puntaje nunca bloquea zonas, sellos ni carta.
- **Diálogos:** código en `scripts/dialogue/` y `scenes/dialogue/`, textos en `data/dialogos/`. Voces y expresiones se conectan solas por su nombre. Si cambia un texto, actualiza el guion y el `.tres`.
- **Efectos:** `JuiceFx` (`scripts/ui/`) reúne toques, entradas, sacudidas, partículas y brillos; respeta «Menos movimiento» y es decorativo. No animes a mano la escala de un control que ya lo usa. Plan en `docs/PLAN_EFECTOS_Y_JUICE.md`.
- **Pantallas anchas:** lo jugable va dentro de `Column` (720 unidades); lo que cubre la pantalla (diálogos, avisos, velo, `TapShield`) va fuera, a todo el ancho y con su contenido centrado. `PaperBackdrop` pinta los lados. Plan en `docs/PLAN_RESPONSIVIDAD.md`.
- **Audio:** `AudioManager.play_sfx(&"id")` y `play_music(&"id")` buscan `assets/audio/sfx|music/<id>.ogg`; sin el archivo no suena nada ni da error.
- **Exportar y publicar:** `tools/exportar_web.ps1` o `/publicar`. Ver [`docs/Exportacion_Web.md`](Exportacion_Web.md).
- **Pruebas sin sonido:** antes que nada, quita el sonido: Allan trabaja en otras cosas mientras tanto. Abre siempre Godot con `--audio-driver Dummy` (pruebas, laboratorio, capturas o el juego) y el navegador con `--mute-audio`. No cambies para eso los ajustes de sonido del juego ni el volumen de la PC. Ese parámetro no calla la lectura en voz alta, que usa la voz del sistema. Solo se prueba con sonido si Allan lo pide.
- **Pruebas:** máximo tres ventanas a la vez. En pruebas nuevas, espera con `FlowTestBase._wait()`, no con `create_timer()`.

## Código y verificación

- Usa Godot 4.8, GDScript tipado, 2D y renderizador Compatibility. Diseña para retrato en móvil y centra el área de juego en ventana ancha.
- Aplica POO y SOLID: la escena maneja la interacción, el `Resource` guarda los datos, el controlador gestiona la secuencia y el progreso, y la comunicación usa señales tipadas.
- En los `Resource`, inicializa las listas empaquetadas con `PackedStringArray()` / `PackedInt32Array()`, nunca con `[]`: en el editor funciona, pero en el juego exportado llegan vacías.
- Prueba cada reto nuevo por su entrada normal: acierto, error (con y sin pista), reintento, ayuda tras 2 errores, reinicio y protección contra doble toque.
- Para revisar cualquier reto sin desbloquearlo, activa «Modo debug» en «Opciones». Solo aparece con `GameSettings.DEBUG_OPTION`; ponlo en `false` antes de compartir el juego. Con él activado, «Opciones» ofrece también «Laboratorios» (`scenes/debug/labs_screen.gd`): retos y diálogos.
- Actualiza `docs/BITACORA.md` al cerrar cada hito.
