# Plan de implementación · Sistema de diálogos y voz (Sofía y Mateo)

> **Estado:** Planificado el 2026-12-23 · **Aprobado por Allan** (Opción 3: sistema propio ligero en GDScript + `Resource`, inspirado en la configurabilidad visual de Dialogic, sin addons externos).
> **Guion asociado:** [`docs/GUION_DIALOGOS.md`](GUION_DIALOGOS.md) (aprobado por Allan el 2026-12-23).
> **Restricciones del proyecto:** Godot 4.8, GDScript tipado, 2D Compatibility, exportación Web y PWA, retrato `720×1280` centrado en ventana ancha, identidad visual de [`DESIGN.md`](../DESIGN.md) y `assets/theme/ebv_theme.tres`.

> **Implementado el 2026-12-23** (pasos 1 a 6). Diferencias con este plan:
> - **Voces y expresiones por nombre de archivo:** basta con dejarlas en `assets/audio/dialogues/` y `assets/personajes/` con los nombres de sus README; `voice_audio` y `portraits` siguen sirviendo para asignarlas a mano.
> - **`rig_scene` en lugar de `blink_portrait`:** los archivos `*-parpadeo.webp` solo contienen los ojos; la figura base usa la animación de la portada.
> - **`StageSide` en lugar de `Side`**, que es un tipo de Godot. Mateo va a la izquierda y Sofía a la derecha, como en la portada.
> - **Presentación de nivel:** no aparece si el nivel ya está completado (avances anteriores a los diálogos).
> - **Modo debug:** al activarlo se pueden ver de nuevo todos.

---

## 1. Objetivo y alcance

Construir un **sistema de diálogos reutilizable, visualmente configurable y liviano** que permita a los dos guías de la portada (**Sofía** y **Mateo**) conversar entre sí y con el jugador en los momentos clave de la expedición:

- Inicio del juego (`intro_juego`).
- Inicio y cierre de cada uno de los 5 niveles (`n1_inicio`…`n5_fin`).
- Final del juego tras revelar la Carta Sellada (`final_juego`).
- Extensible a eventos futuros (`cuaderno_primera_vez`, `carta_desbloqueada`, celebraciones breves, etc.) sin reescribir código.

Cada línea de diálogo debe mostrar **retrato del personaje**, **nombre**, **texto configurable** (con soporte BBCode y efecto máquina de escribir opcional) y **audio de voz sincronizado** (funcional también sin audio mientras se producen las voces).

---

## 2. Arquitectura de datos (`scripts/dialogue/`)

Seguir el patrón POO/SOLID del proyecto: el `Resource` guarda los datos, la escena maneja la presentación e interacción, y `GameFlow` decide cuándo disparar cada secuencia mediante señales tipadas.

### 2.1 `DialogueCharacter` (`Resource`)
Representa a un personaje hablante (Sofía, Mateo u otros futuros).
- `@export var id: StringName` (`&"sofia"`, `&"mateo"`).
- `@export var display_name: String` (`"Sofía"`, `"Mateo"`).
- `@export var default_side: Side` (`LEFT` / `RIGHT`) para que Sofía y Mateo conversen en lados opuestos de forma consistente.
- `@export var name_plate_color: Color` y `@export var name_text_color: Color` (respetando los ratios de contraste de `DESIGN.md`: blanco sobre fondos oscuros, chocolate `#594332` sobre dorado/crema).
- `@export var default_portrait: Texture2D` (inicialmente `res://assets/branding/exploradora-nina-base.webp` y `explorador-nino-base.webp`).
- `@export var blink_portrait: Texture2D` (opcional: reutiliza `*-parpadeo.webp` para dar vida al retrato).
- `@export var portraits: Dictionary` (`StringName` expresión → `Texture2D`, p. ej. `&"alegre"`, `&"asombrado"`, `&"celebrando"`), con *fallback* automático a `default_portrait`.
- Método `get_portrait(expression: StringName) -> Texture2D`.

### 2.2 `DialogueStyle` (`Resource` — configuración visual tipo Dialogic)
Permite diseñar y ajustar la ventana y el texto desde el Inspector de Godot sin modificar código:
- **Ventana y fondo:**
  - `@export var panel_style: StyleBox` (fondo, bordes redondeados, relieve/sombra acorde a `ebv_theme.tres`).
  - `@export var name_plate_style: StyleBox` (cinta o cápsula para el nombre del personaje).
  - `@export var dim_background_color: Color` (velo semitransparente detrás del diálogo).
  - `@export var box_max_width: int = 660` (mantiene proporción legible en pantallas anchas/PC).
  - `@export var box_margin_bottom: int = 36` y `@export var content_padding: Vector2i = Vector2i(28, 22)`.
- **Retrato:**
  - `@export var portrait_layout: PortraitLayout` (`ABOVE_BOX`, `INSIDE_LEFT_RIGHT`, `FLOATING_SIDE`).
  - `@export var portrait_size: Vector2 = Vector2(220, 220)`.
  - `@export var dim_inactive_speaker: bool = true` (si se muestran ambos personajes, atenúa ligeramente al que escucha).
- **Tipografía y ritmo:**
  - `@export var text_font: Font` (`Baloo 2` por defecto) y `@export var text_font_size: int = 30`.
  - `@export var name_font: Font` (`Lilita One` por defecto) y `@export var name_font_size: int = 28`.
  - `@export var text_color: Color` (`#594332` por defecto sobre tarjeta crema `#FFFDF4`).
  - `@export var line_separation: int = 6`.
  - `@export var typewriter_chars_per_sec: float = 42.0` (`0` = texto instantáneo).
  - `@export var auto_advance_after_voice: bool = false` (por defecto espera toque del niño para no apurarlo).

### 2.3 `DialogueLine` (`Resource`)
Una intervención individual dentro de una escena:
- `@export var speaker: DialogueCharacter`
- `@export var expression: StringName = &"default"`
- `@export var side_override: SideOverride = SideOverride.AUTO` (`AUTO`, `LEFT`, `RIGHT`)
- `@export_multiline var text: String = ""` *(admite BBCode básico como `[b]Reverencia[/b]`)*
- `@export var voice_audio: AudioStream` *(opcional; si es `null`, la línea funciona solo con texto)*
- `@export var style_override: DialogueStyle` *(opcional, para resaltar una línea especial)*

### 2.4 `DialogueSequence` (`Resource`)
Una escena completa guardada en `data/dialogos/<id>.tres`:
- `@export var id: StringName` (coincide con los IDs de `docs/GUION_DIALOGOS.md`: `&"intro_juego"`, `&"n1_inicio"`, `&"n1_fin"`, …, `&"final_juego"`).
- `@export var style: DialogueStyle` *(si es `null`, usa el estilo por defecto de `DialogueOverlay`)*.
- `@export var skippable: bool = true`
- `@export var lines: Array[DialogueLine] = []`
- Método `is_valid() -> bool`.

### 2.5 `DialogueCatalog` (`Resource`, opcional o integrado en `ExpeditionData`)
Centraliza la tabla `id -> DialogueSequence` para que `GameFlow` solo pida `play_dialogue(&"n1_inicio")` sin acoplar rutas de archivos en código.

---

## 3. Escena visual y comportamiento (`scenes/dialogue/`)

### `DialogueOverlay` (`Control`, `dialogue_overlay.tscn` + `dialogue_overlay.gd`)
Se monta en `scenes/game/game.tscn` como capa superpuesta (encima de `%ScreenHost`, coordinada con `%InfoDialog` y `%TapShield`).

- **Señales tipadas:**
  - `line_shown(index: int, line: DialogueLine)`
  - `dialogue_finished(sequence_id: StringName, was_skipped: bool)`
- **API pública:**
  - `play(sequence: DialogueSequence) -> void`
  - `stop() -> void`
  - `is_open() -> bool`
- **Interacción pensada para niños (táctil y teclado):**
  - **Primer toque** mientras el texto aún se escribe: completa la línea al instante (sin cortar el audio si sigue sonando).
  - **Siguiente toque / botón «Siguiente»** (en la última línea cambia a **«¡Vamos!»** o **«Continuar»**): detiene el audio actual y pasa a la siguiente línea, o cierra y emite `dialogue_finished`.
  - **Guardia anti-doble toque** (`INPUT_GUARD_SECONDS := 0.25`, igual que `TriviaRound`) para evitar saltar dos líneas por un doble toque accidental.
  - **Botón «Repetir audio»:** visible cuando la línea tiene `voice_audio != null` y `GameSettings.voice_enabled` está activo; incluye indicador visual mientras habla.
  - **Botón «Saltar»:** discreto en esquina superior (si `sequence.skippable == true`), útil al rejugar o en pruebas.
- **Audio de voz:**
  - Reproductor `AudioStreamPlayer` interno asignado al bus **`Voice`** (crear bus `Voice` en `default_bus_layout.tres`, enrutado a `Master`).
  - Respeta `GameSettings.voice_enabled`: si la lectura en voz alta está desactivada, no reproduce el clip pero muestra el diálogo normalmente.
  - Se detiene al pausar, saltar o cambiar de pantalla.
- **Adaptación de pantalla:**
  - Usa `Control` + contenedores (`MarginContainer`, `PanelContainer`, `RichTextLabel`), `box_max_width` centrado en pantallas anchas y zonas táctiles ≥ 48 dp.

---

## 4. Integración con `GameFlow` y progreso

### 4.1 Persistencia de diálogos ya vistos (`ExpeditionProgress`)
- Añadir en `ExpeditionProgress` un campo `seen_dialogues: PackedStringArray = PackedStringArray()` (recordar la regla de `CLAUDE.md`: inicializar siempre con `PackedStringArray()`, nunca `[]`).
- Métodos: `has_seen_dialogue(id: StringName) -> bool` y `mark_dialogue_seen(id: StringName) -> bool`.
- Persistirlo en `ProgressStore` dentro del JSON de cada dificultad (retrocompatible: si un archivo viejo no trae la clave, se asume vacío).
- En «Modo debug» (o al reiniciar progreso), permitir volver a disparar diálogos para pruebas.

### 4.2 Puntos de disparo en `GameFlow`
1. **`intro_juego`:** la primera vez que se entra a `show_map()` desde la portada.
2. **`n1_inicio` … `n5_inicio`:** la primera vez que se abre `show_level(level_index)` para ese nivel.
3. **`n1_fin` … `n5_fin`:** en `show_level_complete()`, al entregar el Sello de Valor del nivel (o justo encima de la pantalla de nivel completado).
4. **`final_juego`:** al concluir `show_letter_message()` / entrar a `SUMMARY` tras revelar la Carta Sellada.

*(Si un diálogo todavía no está creado en el catálogo o ya fue visto, `GameFlow` continúa normalmente sin bloquear el flujo ni romper las pruebas existentes).*

---

## 5. Conexión futura con narraciones y audios (ElevenLabs)

- **Bus `Voice` compartido:** El mismo bus `Voice` usado por `DialogueOverlay` servirá después cuando se reemplace el TTS provisional de `PromptNarrator` por audios pre-generados de las 150 consignas y la Carta Sellada.
- **Convención de archivos de audio (cuando se generen):**
  - Diálogos: `res://assets/audio/dialogues/<sequence_id>_<nn>_<speaker>.ogg` (p. ej. `intro_juego_01_sofia.ogg`, `intro_juego_02_mateo.ogg`).
  - Consignas: `res://assets/audio/narration/<exercise_id>.ogg`.
- **Voces ya creadas en ElevenLabs** (clave en `.env`, ignorada en `.gitignore`):
  - **Sofía:** `IGmG6mZrUhcmIvTWKzOt`
  - **Mateo:** `FEfe5XY3TEf192kvoMQ2`
- **Orden estricto (según `docs/PENDIENTES.md`):** primero revisar y aprobar el texto de `docs/GUION_DIALOGOS.md` y el contenido de los 150 ejercicios; **después** generar los `.ogg` en lote para no desperdiciar créditos ni regrabar.

---

## 6. Fases de implementación (checklist para Claude Code)

Ejecutar en este orden y registrar cada hito en `docs/BITACORA.md`:

- [x] **Paso 1 · Recursos y bus de audio:** Crear `DialogueCharacter`, `DialogueStyle`, `DialogueLine`, `DialogueSequence` en `scripts/dialogue/`, el estilo base `data/dialogos/estilo_dialogo_default.tres`, los perfiles `sofia.tres` y `mateo.tres` (usando los retratos de `assets/branding/`), y añadir el bus `Voice` en `default_bus_layout.tres`.
- [x] **Paso 2 · Escena `DialogueOverlay`:** Construir `scenes/dialogue/dialogue_overlay.tscn` y `dialogue_overlay.gd` aplicando `DialogueStyle`, `ebv_theme.tres`, retratos izquierda/derecha, máquina de escribir, anti-doble toque, botón «Repetir audio», botón «Saltar» y soporte de `AudioStreamPlayer` en bus `Voice`.
- [ ] *(Hecho; Allan eligió la disposición «Los dos» y falta su prueba en el juego)* **Paso 3 · Laboratorio visual (`scenes/lab/dialogue_lab.tscn`):** Escena de prueba aislada con 1 o 2 diálogos de muestra para que **Allan revise y apruebe** diseño de ventana, tipografía, tamaño del retrato, contraste y ritmo en vertical (`720×1280`) y ventana ancha.
- [x] **Paso 4 · Recursos del guion:** Cargar las 12 secuencias de `docs/GUION_DIALOGOS.md` en `data/dialogos/*.tres` (con texto aprobado por Allan; `voice_audio` vacío hasta la fase de grabación).
- [x] **Paso 5 · Integración con `GameFlow` y `ExpeditionProgress`:** Conectar `DialogueOverlay` en `game.tscn`, guardar `seen_dialogues` en `ProgressStore` y disparar `intro_juego`, `n1_inicio`…`n5_fin` y `final_juego` sin romper `game_flow_test`, `sealed_letter_test`, `difficulty_test` ni `auxiliary_test`.
- [x] **Paso 6 · Pruebas automatizadas (`tests/game/dialogue_test.gd`):** Verificar secuencia completa, toque para completar máquina de escribir, avance, anti-doble toque, saltar, cambio de retrato/expresión, respeto de `GameSettings.voice_enabled`, persistencia de `seen_dialogues` y layout vertical/ancho.
- [ ] *(Audios generados y conectados por su nombre; falta comprobarlos sin conexión en Web/PWA)* **Paso 7 · Generación e integración de audios (cuando Allan apruebe el guion final):** Script Python en `tools/` que genere los `.ogg` con Sofía y Mateo (ElevenLabs `eleven_flash_v2_5`), los enlace en los `.tres` y verifique reproducción offline en Web/PWA.
