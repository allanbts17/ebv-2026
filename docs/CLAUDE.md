# El cofre del tesoro · Instrucciones para Claude Code

El `CLAUDE.md` de la raíz solo importa este archivo para que se cargue al iniciar.

Juego infantil de la Escuela Bíblica de Vacaciones 2026. Los niños son arqueólogos en una expedición de época bíblica que recorre cinco zonas (**El Campamento Base**, **El Valle de las Aguas**, **La Cumbre de Piedra**, **El Oasis Escondido** y **El Santuario**). Cada zona contiene 5 desafíos y cada desafío, 3 retos: un solo banco de 75 retos con **dos modos por edad** (Fácil, con pistas, 5–9 años; Normal, sin pistas, 10–14 años). Completar una zona entrega un **Sello de Valor**; los cinco sellos abren una **Carta Sellada** con el mensaje final (no hay cofre físico).

**Términos.** En la interfaz y la documentación usa «zona» (cada mapa), «desafío» (cada círculo) y «reto» (cada actividad); nunca «nivel», «zona desafío», «punto», «ejercicio» ni «trivia». «Puntos» es solo el puntaje. En el código, los archivos y el guardado se conservan `Level` (zona), `Point` (desafío), `Exercise` y `Trivia` (reto), y `junior` / `senior` (Fácil / Normal).

## Qué leer

Trabaja desde la raíz del repositorio, con rutas relativas. Antes de crear o modificar la interfaz, lee `DESIGN.md` y el índice de prototipos.

| Recurso | Ruta | Rige |
|---|---|---|
| Guía visual | [`DESIGN.md`](../DESIGN.md) | Decisiones visuales, marcas, efectos y pantallas |
| GDD | `docs/El cofre del tesoro - Reglas de trivia.md` | Mecánicas, formatos, modos, puntaje y flujo |
| Planificación | `docs/Planificacion_Trivias_EBV_2026.md` | Guion de los 75 retos y textos de la Carta Sellada |
| Guion de diálogos | `docs/GUION_DIALOGOS.md` | Textos de Sofía y Mateo |
| Pendientes | [`docs/PENDIENTES.md`](PENDIENTES.md) | Lo que falta, en orden; las «Propuestas sin confirmar» requieren la aprobación de Allan |
| Bitácora | `docs/BITACORA.md` | Hitos y decisiones |
| Pantallas | `docs/PLAN_RESPONSIVIDAD.md` | Etapas pendientes de adaptación |
| Exportar y publicar | `docs/Exportacion_Web.md` | Web, PWA y Firebase |
| Prototipos HTML | `docs/design/prototypes/README.md` | Referencia visual; no trasladar literalmente a Godot ni copiar sus controles de revisión o datos ficticios |
| Recursos visuales | `docs/design/recursos-visuales.md` y los README de `assets/` | Procedencia, medidas y licencias |

El juego está completo y publicado en https://ebv-2027.web.app. Usa el skill `alexmeckes/godot-claude-skills` si está disponible.

## Gráficos

- Los recursos de `assets/ui/`, `assets/arca/` y `assets/branding/` están aprobados. No modifiques ni borres los originales de `assets/branding/`.
- Los personajes usan `assets/personajes/{mateo,sofia}/base.webp` y sus rigs, con parpadeo, expresiones y lip sync.
- Muestra los fondos conservando su proporción y calcula las áreas táctiles sobre el rectángulo visible de la imagen. Mantén las escenas desacopladas de las imágenes.

## Reglas técnicas vigentes

- **Modos:** identificadores y textos en `Difficulty`; `Difficulty.shows_guides()` decide los apoyos (pista escrita, señales, símbolos de la carta). El avance se guarda separado por modo. `senior_points` repite los retos de `points`, salvo los 8 con variante `_facil`/`_reto` (rompecabezas y diferencias), y debe tener tantos desafíos como `points`. El selector va en «Opciones» y en la configuración inicial, nunca en la portada ni en la pausa.
- **Contenido:** los 75 retos están en `data/expedicion/` (ver su README); una corrección se hace ahí y en la planificación. Las citas entre comillas usan el texto exacto de la Reina-Valera 1960. `tests/content/` prueba los retos; `tests/game/` usa `data/expedicion_prueba/`.
- **Carga bajo demanda:** los retos, los mapas de zona y las pantallas se cargan al abrirlos, no al arrancar; ver «Peso y arranque» en `docs/Exportacion_Web.md`. Al arrancar solo se comprueba que los retos existan; `PointData.prepare()` los valida al abrir el desafío. Usa `get_exercise()` y `get_background()`, no las propiedades.
- **Peso de la PWA:** lo que se agregue o cambie debe mantener ligeros la descarga y el arranque. Límites y formatos en «Peso y arranque» de `docs/Exportacion_Web.md`. (1) Revisa el `.import` de cada imagen nueva: Godot la importa sin pérdida y hay que pasarla a `compress/mode=1`. (2) Las voces y la música nuevas van en el formato indicado ahí. (3) Las imágenes grandes y las pantallas no se cargan con `preload` ni `ExtResource` desde la portada o `GameFlow`; se abren por su ruta. (4) Lo que el jugador no ve se agrega a `exclude_filter` en los dos perfiles de `export_presets.cfg`. (5) Si agregas recursos, exporta la PWA y compara su peso; no subas el límite para que quepa sin la aprobación de Allan.
- **Formatos:** cada uno es un `*ExerciseData` en `scripts/trivia/`, una vista que hereda de `TriviaExerciseView` en `scenes/trivia/` y una línea en `TriviaExerciseData.VIEW_SCENES`; sin registro, el reto no es válido. Uno nuevo se valida primero en el laboratorio, necesita su tiempo en `reglas.tres` y se juega con un solo dedo. `hint` puede quedar vacío. «Pareo» y «Elige todas las que encajan» llevan solo texto. Un formato que termina solo devuelve `true` en `finishes_by_itself()`. Las búsquedas marcan con `OvalMark`. En «Excavación», `has_round_images` recorta en círculo las ilustraciones con fondo propio.
- **Pruebas dinámicas:** los 9 formatos dinámicos aparecen una vez en cada zona. Sus apoyos dependen de `TriviaExerciseView.with_clues` (activo en Fácil), no de los datos. La pausa detiene el reto con `process_mode`. Ejemplos en `TriviaLab.new_samples`.
- **Carta Sellada:** textos en `data/carta/carta_sellada.tres`, reglas en `scripts/letter/`, pantallas en `scenes/letter/`.
- **Pausa y avisos:** `PointPause` abre la pausa encima del desafío, sin cerrarlo; lo comparten `GameFlow` y el laboratorio. El laboratorio juega con `PointSession`: no le des una ronda propia. Los avisos con varias acciones usan `InfoDialog.open_choices()`.
- **Doble toque:** todo cambio de pantalla, reto o aviso pasa por `TapShield`, y las acciones repetibles tienen su guardia. Nunca debe avanzar dos veces ni saltarse una explicación.
- **Guardado:** retos, sellos y carta se confirman en pantalla solo después de guardar; si falla, se avisa y se puede reintentar. Al cargar, el avance se valida contra los retos reales. Los archivos de versiones anteriores deben seguir leyéndose, y los `id` de zonas y diálogos no cambian. El modo debug y el laboratorio guardan aparte. El avance y los ajustes se escriben siempre con `SafeFile`. La configuración inicial sale mientras `GameSettings.setup_done` sea falso; quien ya tenía ajustes o avance no la ve. «Borrar avance» guarda un avance vacío (`GameProfile.reset_progress`), no quita el archivo.
- **Tiempo y puntaje:** reglas en `data/puntuacion/reglas.tres` (`ScoringRules`); código en `scripts/scoring/`. `PointSession` lleva el intento (`PointRun`) y el avance guarda los puntajes (`ScoreBook`). Fácil siempre da más tiempo que Normal. El puntaje nunca bloquea zonas, sellos ni carta.
- **Diálogos:** código en `scripts/dialogue/` y `scenes/dialogue/`, textos en `data/dialogos/`. Voces y expresiones se conectan solas por su nombre. Si cambia un texto, actualiza el guion y el `.tres`, y regenera su voz (`tools/generar_voces.py`) y su lip sync (`tools/generar_lipsync.py`). «Diálogos», en la portada (`DialoguesScreen`), repite las escenas vistas en cualquiera de los dos modos (`GameProfile.get_unlocked_dialogues`) y no cambia el avance.
- **Efectos:** `JuiceFx` (`scripts/ui/`) reúne toques, entradas, sacudidas, partículas y brillos; respeta «Menos movimiento» y es decorativo. No animes a mano la escala de un control que ya lo usa. Liga cada `Tween` al nodo que anima. Límites en `DESIGN.md`, sección 6.
- **Pantallas anchas:** lo jugable va dentro de `Column` (720 unidades); lo que cubre la pantalla (diálogos, avisos, velo, `TapShield`) va fuera, a todo el ancho y con su contenido centrado. `PaperBackdrop` pinta los lados.
- **Letra y botones:** todo cambio de interfaz, textos o retos respeta los mínimos de `DESIGN.md` (secciones 4 y 6) y pasa `tests/ui/readable_text_test.tscn`. No bajes un tamaño para que algo quepa ni cambies esa prueba sin la aprobación de Allan. Una pantalla o un aviso nuevo se agrega a ella; los botones de ícono usan `IconTouchButton`.
- **Audio:** `AudioManager.play_sfx(&"id")` y `play_music(&"id")` buscan `assets/audio/sfx|music/<id>.ogg`; sin el archivo no suena nada ni da error. «Sonidos» controla solo el bus `SFX`; «Música», solo `Music`; «Lectura en voz alta», solo `Voice` y `PromptNarrator`. El botón de bocina abre el modal compacto `AudioSettingsModal` (no aparece en `OptionsScreen`). La música baja mientras alguien habla. Registra origen y licencia en `assets/audio/LICENSES.txt`.
- **Exportar y publicar:** `tools/exportar_web.ps1` o `/publicar`.

### Errores ya vividos

- En los `Resource`, inicializa las listas empaquetadas con `PackedStringArray()` / `PackedInt32Array()`, nunca con `[]`: en el editor funciona, pero en el juego exportado llegan vacías.
- `Button` no consulta `_get_minimum_size()` de un script: copia el tamaño del contenido a `custom_minimum_size`.
- Un `Container` pone en cero la rotación de sus hijos y decide su posición: lo inclinado va dentro de un `Control` simple, y los vuelos desplazan solo el dibujo (`offset_transform`).
- Si dos zonas táctiles se solapan, gana la más pequeña; el centro más cercano solo desempata zonas iguales.
- Un shader sobre un botón de nueve partes sale deformado: pon el efecto en una capa encima.

## Pruebas

- **Sin sonido, antes que nada:** Allan trabaja en otras cosas mientras tanto. Abre siempre Godot con `--audio-driver Dummy` (pruebas, laboratorio, capturas o el juego) y el navegador con `--mute-audio`. No cambies para eso los ajustes de sonido del juego ni el volumen de la PC. Ese parámetro no calla la lectura en voz alta, que usa la voz del sistema. Solo se prueba con sonido si Allan lo pide.
- **Recorrido completo, solo a pedido:** `tests/journey/` se ejecuta únicamente cuando Allan pide de forma expresa el recorrido completo, o en GitHub al subir una rama `journey/…` (ver `tests/README.md`). No subas una rama con ese prefijo sin que él lo pida. No entra en «haz pruebas», «prueba todo», la batería completa ni la revisión de un cambio.
- Máximo tres ventanas a la vez. En pruebas nuevas, espera con `FlowTestBase._wait()`, no con `create_timer()`, y usa un archivo de avance propio. Ver `tests/README.md`.
- Prueba cada reto nuevo por su entrada normal: acierto, error (con y sin pista), reintento, ayuda tras 2 errores, reinicio y protección contra doble toque.
- Para revisar cualquier reto sin desbloquearlo, activa «Modo debug» en «Opciones», que ofrece también «Laboratorios» (`scenes/debug/labs_screen.gd`). Solo aparece con `GameSettings.DEBUG_OPTION` en `true`; ahora está en `false` por decisión de Allan y así debe compartirse el juego.

## Código y documentación

- **Ramas nuevas:** el nombre va en inglés, en minúsculas y con guiones, tras su prefijo (`feat/readable-text-sizes`, `fix/…`). Las existentes no se renombran.
- Usa Godot 4.8, GDScript tipado, 2D y renderizador Compatibility. Diseña para retrato en móvil y centra el área de juego en ventana ancha.
- Aplica POO y SOLID: la escena maneja la interacción, el `Resource` guarda los datos, el controlador gestiona la secuencia y el progreso, y la comunicación usa señales tipadas.
- Al cerrar un hito, añade una entrada breve al final de `docs/BITACORA.md` (resultado, decisiones de Allan y verificación) y borra de `docs/PENDIENTES.md` lo terminado. Publicar no es un hito: no lleva entrada.
- Cada regla vive en un solo documento; los demás lo enlazan. Cuando un plan se ejecuta, pasa sus reglas al documento que corresponda y bórralo.
