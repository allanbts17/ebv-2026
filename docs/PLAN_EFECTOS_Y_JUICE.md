# Plan de implementación · Efectos, Animaciones y *Juice*

> **Estado:** Planificado el 2026-12-25 · Listo para ejecución por **Claude Code**.
> **Objetivo:** Transformar *El Cofre de los Tesoros* en una experiencia **muy *juicy*** (viva, táctil, cálida y celebratoria) mediante animaciones, partículas, shaders, transiciones y arquitectura de audio, manteniendo el estilo vectorial de [`DESIGN.md`](../DESIGN.md) y el rendimiento en Web/PWA y Android.
> **Restricciones técnicas:** Godot 4.8, GDScript tipado, 2D, renderizador `gl_compatibility`, retrato `720×1280` centrado en ventana ancha, POO/SOLID, `FlowTestBase._wait()` en pruebas (máx. 3 ventanas a la vez). Usar siempre la nomenclatura «zona», «desafío» y «reto» en textos visibles.

---

## 0. División de responsabilidades (Claude Code vs. Antigravity)

Claude Code puede implementar **todo el sistema en Godot** (código, escenas, shaders, partículas procedurales, transiciones, integración en los 21 formatos y en todas las pantallas, `AudioManager`, ajustes y pruebas). Las tareas de **producción de assets externos/multimedia** quedan marcadas para **Antigravity**:

| Responsable | Alcance exacto |
|---|---|
| **Claude Code** | Fases 1 a 5 completas: `JuiceFx`, texturas/partículas ligeras procedurales o SVG, shaders de brillo/onda, transiciones en `GameFlow`, animaciones en UI/Mapa/Zonas/Diálogos/Recompensas/Carta Sellada y en los 21 formatos de reto, buses de audio en `default_bus_layout.tres`, `AudioManager` autoload con carga automática por nombre y *fallback* silencioso, controles de audio y «Menos movimiento» en `GameSettings`/`OptionsScreen`, y pruebas automatizadas. |
| **Antigravity** *(marcado como `[ANTIGRAVITY]`)* | 1) Producción/curación de los 35 archivos SFX en `assets/audio/sfx/*.ogg` y registro de licencias.<br>2) Producción/curación de las 3 pistas BGM en bucle en `assets/audio/music/*.ogg` y registro de licencias.<br>3) Arte rasterizado vectorial: parches de parpadeo alineados y 12 expresiones de Sofía y Mateo en `assets/personajes/`.<br>4) Revisión visual final de ritmo y sensaciones en PWA/móvil. |

> **Regla de desacople clave:** Claude Code debe dejar **todas las llamadas de SFX y música cableadas por ID** (p. ej. `AudioManager.play_sfx(&"ui_tap")`). Si el archivo `.ogg` todavía no existe en disco, `AudioManager` simplemente lo ignora sin error ni advertencia ruidosa. Así, en cuanto Antigravity deposite los `.ogg` con los nombres exactos de la Sección 7, todo sonará automáticamente sin tocar código.

---

## 0.1 Ajustes al ejecutarlo (2026-12-25, prevalecen sobre el resto)

- **«Menos movimiento»** está aprobado por Allan y va en «Opciones».
- **Brillo del botón dorado:** es una capa encima del botón, no un shader sobre él: su fondo es una textura de nueve partes y saldría deformado.
- **Sacudidas:** vuelven al giro que tenía el control. Las tarjetas de «¿Quién o qué es?» están giradas a propósito.
- **Entradas:** crecen y se funden, sin deslizarse: dentro de un contenedor la posición la decide él.
- **Transición:** velo crema que se desvanece sobre la pantalla nueva, ya puesta. El cambio sigue siendo inmediato.
- **Música y voz:** la voz del sistema no avisa cuando termina; `AudioManager` consulta si alguien habla.
- **Interruptores:** «Sonidos» silencia todo el audio y «Música» solo la música; comparten fila en «Opciones» y en «Ajustes de audio». No hay uno solo para los efectos.
- **Volumen:** el bus de efectos va a −6 dB, porque los archivos suenan unos 4 dB más fuerte que las voces.

---

## 1. Reglas de diseño y rendimiento (obligatorias)

Antes de implementar cualquier efecto, respetar estas reglas de [`DESIGN.md`](../DESIGN.md) y [`docs/CLAUDE.md`](CLAUDE.md):

1. **Duraciones cortas y amigables:** micro-interacciones `0.12–0.28 s`, transiciones `0.22–0.32 s`, celebraciones `0.45–0.90 s`. Nada debe bloquear el avance ni impedir leer.
2. **Error siempre amable:** nunca usar parpadeos agresivos ni sacudidas bruscas; usar rotaciones suaves (`±0.05–0.07 rad`) o desplazamientos pequeños (`±6 px`) con tono coral suave.
3. **Respetar las decisiones visuales de Allan (2026-12-24):**
   - Al comprobar opciones, **no añadir textos extra** que empujen el contenido; solo color/gancho y el efecto visual en la tarjeta.
   - En búsquedas y diferencias, mantener el **óvalo fino y translúcido** (`OvalMark`), sin gancho ni mensaje «Aquí no».
   - En «Arma la escena», **sin contornos ni números** en los espacios; al completar, la escena queda limpia.
   - En «Candado antiguo», el texto de las ruedas **no cambia de tamaño** al comprobar.
   - En «Inspector con sello», al acertar la tarjeta siguiente aparece **sin esperar** a que termine la animación de la anterior.
4. **Decorativos y seguros:** ningún efecto puede interceptar toques (`MOUSE_FILTER_IGNORE`), decidir lógica de juego, ni fallar si el nodo padre se libera a mitad de un tween (ligar siempre los `Tween` al nodo afectado con `node.create_tween()` y destruir partículas con `finished.connect(queue_free)`).
5. **Pausa y `TapShield`:** las animaciones dentro de un reto deben respetar la pausa (`PointPause` / `process_mode`) y no interferir con `TapShield` ni con el guardia anti-doble toque (`INPUT_GUARD_SECONDS`).
6. **Rendimiento Web/PWA (`GL Compatibility`):** usar `Tween`, `CPUParticles2D` (nunca `GPUParticles2D` pesados en Compatibility) con 4 texturas compartidas pequeñas (`16×16` o `32×32`) generadas una sola vez en memoria o SVG livianos (círculo suave, estrella de 4 puntas, rectángulo de confeti, gota/nube).
7. **Accesibilidad (`reduce_motion`):** añadir `reduce_motion: bool = false` en `GameSettings` (opcional en «Opciones»). Cuando esté activo, reducir partículas a 0, acortar transiciones a un fade mínimo de `0.10 s` y omitir sacudidas/rebotes exagerados.

---

## 2. Fase 1 · Arquitectura base (`JuiceFx`, Shaders UI y `AudioManager`)

### 2.1 Ampliar `TouchFx` o crear `JuiceFx` (`scripts/ui/juice_fx.gd`)
Mantener `TouchFx` (`scripts/ui/touch_fx.gd`) retrocompatible (puede delegar en `JuiceFx` o ampliarse directamente) añadiendo:

- **Texturas de partículas compartidas en caché** (`ImageTexture` livianas creadas en memoria una vez, sin añadir peso a la descarga):
  - `SHAPE_CIRCLE`: disco suave (polvo, burbujas, chispas).
  - `SHAPE_STAR`: estrella de 4 puntas (destellos dorados, aciertos, sellos).
  - `SHAPE_CONFETTI`: rectángulo pequeño (celebraciones de desafío, zona y carta).
  - `SHAPE_RING`: aro fino (ondas de toque, explosión de burbujas, estampado de sello).
- **Helpers de animación reutilizables:**
  - `attach_button_feel(button: BaseButton, press_scale := 0.94, release_pop := 1.04) -> void`: conecta `button_down` y `button_up` con *squash & stretch* centrado en `pivot_offset = size / 2.0` + `AudioManager.play_sfx(&"ui_tap")`. Actualizar `pivot_offset` en `resized`.
  - `pop_in(control: Control, delay := 0.0, duration := 0.28) -> Tween`: escala `0.82 -> 1.0` con `TRANS_BACK` + `modulate:a` `0.0 -> 1.0`.
  - `stagger_in(controls: Array[Control], step := 0.05, slide_y := 18.0) -> void`: entrada escalonada suave para tarjetas, filas o botones.
  - `pulse_idle(control: Control, scale_delta := 0.04, period := 1.4) -> Tween`: latido suave en bucle (para medallón actual, botón dorado listo o botón «Ver ayuda» recién habilitado).
  - `shake_gentle(control: Control, amplitude := 0.06) -> void`: sacudida rotacional o en X (respetando `reduce_motion`).
  - `fly_to(ghost: Control, from_global: Vector2, to_global: Vector2, duration := 0.24, arc_height := 28.0) -> Tween`: vuelo en parábola suave (para fichas de palabras, canastas y sellos).
  - `count_up(label: Label, from_val: int, to_val: int, duration := 0.65, format := "%d puntos") -> Tween`: conteo animado de puntaje con ticks de audio suaves.
  - `burst_shaped(layer: Control, at: Vector2, shape: ParticleShape, color: Color, amount := 16) -> void`: partículas con forma real en vez de cuadrados planos.
  - `confetti_rain(layer: Control, duration := 1.4, amount := 42) -> void`: lluvia cálida de confeti multicolor usando la paleta oficial (`#FFD988`, `#36A5CE`, `#65B957`, `#EF7957`, `#FFFDF4`) desde la parte superior de `layer`.
  - `ripple(layer: Control, at: Vector2, color: Color, max_radius := 56.0, duration := 0.32) -> void`: onda expansiva que se desvanece (toques, burbujas, estampado de sello).
  - `add_sheen(control: Control, interval := 3.5) -> void`: barrido diagonal de luz blanca semitransparente usando un shader ligero `scripts/ui/sheen.gdshader` (para el botón dorado principal y la Carta Sellada desbloqueada).

### 2.2 Shader ligero de brillo (`scripts/ui/sheen.gdshader`)
- `shader_type canvas_item;`
- Uniformes: `progress` (`0.0..1.0`), `band_width` (`0.18`), `sheen_alpha` (`0.35`), `angle` (`0.45`).
- Dibuja una franja luminosa diagonal respetando el canal alfa del control (`COLOR.a`). Se anima con un `Tween` periódico.

### 2.3 Sistema de Audio (`default_bus_layout.tres` + `scripts/audio/audio_manager.gd`)
1. **Buses en `default_bus_layout.tres`:**
   - `Master` (bus 0)
   - `Voice` (bus 1, ya existe)
   - `Music` (bus 2, envía a `Master`)
   - `SFX` (bus 3, envía a `Master`)
2. **Autoload `AudioManager` (`scripts/audio/audio_manager.gd`, registrado en `project.godot`):**
   - **Pool de SFX:** 8 `AudioStreamPlayer` en bus `SFX` para reproducir sonidos superpuestos sin cortarse.
   - **API pública:**
     - `play_sfx(id: StringName, pitch_jitter := 0.04, pitch_override := 1.0, volume_db := 0.0) -> void`
     - `play_music(track_id: StringName, fade_seconds := 0.8) -> void`
     - `stop_music(fade_seconds := 0.5) -> void`
     - `set_ducking(active: bool) -> void` (baja bus `Music` unos `-10 dB` en `0.25 s` mientras suena `DialogueOverlay` o `PromptNarrator`, y lo devuelve suavemente al terminar).
     - `apply_settings(settings: GameSettings) -> void` (sincroniza silencio/volúmenes).
   - **Carga por convención y *fallback* silencioso:** busca `res://assets/audio/sfx/<id>.ogg` y `res://assets/audio/music/<track_id>.ogg` usando `ResourceLoader.exists()`. Si no existe, retorna silenciosamente sin error. Cachea los `AudioStream` cargados en un `Dictionary`.
   - **Web/PWA y ciclo de vida:**
     - En web, esperar al primer evento `InputEventMouseButton` / `InputEventScreenTouch` / `InputEventKey` para iniciar la música pendiente (evita bloqueo de autoplay del navegador).
     - En `NOTIFICATION_APPLICATION_FOCUS_OUT` / `NOTIFICATION_APPLICATION_PAUSED`, silenciar temporalmente `Music`; restaurar al volver (`FOCUS_IN` / `RESUMED`).
3. **Ajustes en `GameSettings` y `OptionsScreen`:**
   - Añadir propiedades persistidas en `GameSettings` (retrocompatibles con JSON viejos):
     - `music_enabled: bool = true`
     - `sfx_enabled: bool = true` (sincronizado o complementario a `sound_enabled`, manteniendo el botón maestro de sonido en cabecera para no romper pruebas existentes).
     - `reduce_motion: bool = false`
   - Mostrar los nuevos interruptores en `OptionsScreen` (tanto desde Portada como en «Ajustes de audio» desde Pausa).

---

## 3. Fase 2 · Transiciones globales, UI base y pantallas de navegación

### 3.1 Transiciones en `GameFlow` (`scenes/game/game_flow.gd` y `scenes/game/game.tscn`)
- Añadir un `ColorRect` de transición (`%TransitionOverlay`, color crema `#FFF6DE`, `MOUSE_FILTER_IGNORE`, encima de `%ScreenHost` y debajo de `%TapShield`).
- En `_replace_screen()`, en lugar de cortar en seco:
  - Hacer un fade-in rápido (`0.12 s`) → cambiar pantalla → fade-out (`0.18 s`).
  - **Importante para pruebas:** exponer una propiedad `instant_transitions: bool = false` (o activar instantáneo en modo headless/tests si alguna prueba verifica el cambio en el mismo frame) y asegurarse de que `_screen` se actualice de forma determinista para no romper `tests/game/`. Si alguna prueba asume reemplazo inmediato en el mismo frame, aplicar la transición como **fade-out del telón sobre la nueva pantalla ya instanciada** (captura visual o velo crema que aparece al instante en alpha `0.85` y se desvanece a `0.0` en `0.22 s`, + ligero deslizamiento vertical `14 px -> 0` de la nueva pantalla). Esto mantiene el reemplazo síncrono (cero riesgo de romper tests) y se siente muy fluido.

### 3.2 Componentes UI reutilizables (`scenes/ui/`)
- **`FooterAction` (`scenes/ui/footer_action.gd`):** integrar `JuiceFx.attach_button_feel()` y `JuiceFx.add_sheen()` cuando su estilo es `Look.GOLD` y está habilitado.
- **`MarkerButton` (`scenes/ui/marker_button.gd`) y `MedalBadge` (`scenes/ui/medal_badge.gd`):**
  - Mejorar el hundimiento a un *squash & stretch* suave con `Tween`.
  - Cuando `MedalBadge.Look` es `CURRENT` o `AVAILABLE`, añadir un **halo pulsante suave** detrás del medallón (`_process` o `Tween` en bucle) para destacar el siguiente paso.
  - Al tocar un marcador bloqueado: `JuiceFx.shake_gentle()` + `AudioManager.play_sfx(&"ui_locked")`.
- **`StepProgress` (`scenes/ui/step_progress.gd`):** al aumentar el número de segmentos llenos, animar el segmento recién completado con un *pop* de escala y un brillo breve.
- **`SandClock` (`scenes/ui/sand_clock.gd`):**
  - En estado de alerta (`_is_warning`), además del color pulsante, añadir un pulso de escala suave (`1.0 -> 1.07`) y reproducir `AudioManager.play_sfx(&"clock_tick")` una vez por segundo en los últimos 5 segundos.
  - Animar 2–3 puntos/granos cayendo por el cuello del reloj mientras `_ratio` baja.
- **`InfoDialog` (`scenes/ui/info_dialog.gd`):** animar la apertura del panel con `pop_in` + fade del fondo oscuro (`0.18 s`) + `AudioManager.play_sfx(&"ui_open")`; al cerrar, `AudioManager.play_sfx(&"ui_close")`.
- **`SettingSwitch` (`scenes/auxiliary/setting_switch.gd`):** rebote suave al cambiar de estado + `AudioManager.play_sfx(&"ui_switch")`.

### 3.3 Portada, Mapa General y Vistas de Zona
- **`TitleScreen` (`scenes/title/title_screen.gd`):**
  - Partículas ambientales sutiles de polvo dorado cálido flotando sobre el fondo (`CPUParticles2D`, 12–16 partículas lentas, `MOUSE_FILTER_IGNORE`).
  - Entrada escalonada de `_play_button`, `_help_button`, `_options_button`.
  - `JuiceFx.add_sheen(_play_button)` + música `AudioManager.play_music(&"bgm_menu")`.
- **`WorldMap` (`scenes/map/world_map.gd`):**
  - Entrada escalonada sutil de los 5 `LevelMarker`.
  - Si `letter_ready` es `true`, añadir pulso + brillo dorado en `_letter_button`.
  - Si se acaba de desbloquear una zona (se puede pasar o detectar comparando el último estado visto), reproducir una ráfaga de chispas doradas sobre el nuevo medallón disponible.
- **`LevelView` (`scenes/level/level_view.gd`):**
  - **Capa ambiental por zona** (`CPUParticles2D` muy sutil sobre `_board`, `MOUSE_FILTER_IGNORE`), configurada según `level.number`:
    - Zona 1 (Campamento Base): hojas/polen cálido cayendo lento.
    - Zona 2 (Valle de las Aguas): destellos turquesa/blancos suaves cerca del río.
    - Zona 3 (Cumbre de Piedra): motas de polvo arena moviéndose en diagonal suave.
    - Zona 4 (Oasis Escondido): brillos dorados suaves flotando.
    - Zona 5 (El Santuario): motas de luz cálida ascendiendo lentamente.
  - Animar entrada escalonada de los `PointMarker` y destello al regresar con un desafío recién desbloqueado.
  - Música `AudioManager.play_music(&"bgm_explore")`.

### 3.4 Diálogos de Sofía y Mateo (`scenes/dialogue/dialogue_overlay.gd` y `dialogue_portrait.gd`)
- Conectar con `AudioManager.set_ducking(true)` al abrir/hablar y `set_ducking(false)` al cerrar.
- En `dialogue_portrait.gd`: cuando un personaje pasa a ser el hablante activo, hacer un pequeño *hop* vertical (`-12 px` → `0` con `TRANS_BACK`, `0.24 s`) además del escalado/atenuación actual.
- Añadir un pequeño indicador animado (triángulo/flecha rebotando suavemente en la esquina de la caja de texto) cuando la línea terminó de escribirse.
- Pausas expresivas leves en el efecto máquina de escribir al pasar por `.`, `!`, `?` (`+0.12 s`).
- `[ANTIGRAVITY]` Parches vectoriales de parpadeo y 12 expresiones de Sofía y Mateo en `assets/personajes/` (el código actual ya los carga automáticamente por nombre de archivo).

---

## 4. Fase 3 · Pantallas de Recompensa, Puntaje y Carta Sellada (Clímax)

### 4.1 `CelebrationArt` (`scenes/rewards/celebration_art.gd`)
- Pasar de dibujo estático a vivo usando `_process(delta)` (pausado si `reduce_motion` está activo):
  - Rotar suavemente rayos dorados sutiles detrás del resplandor.
  - Hacer respirar el radio del resplandor (`±6 %`).
  - Parpadear cada destello de `SPARKS` con fase distinta (escala sinusoidal `0.65..1.15`).
  - Al aparecer (`_ready()`), hacer un *pop* elástico de la imagen principal.

### 4.2 `StarRow` (`scenes/ui/star_row.gd`)
- Añadir método `play_reveal(delay_start := 0.25) -> void`:
  - Muestra inicialmente todas las estrellas vacías y revela cada estrella ganada una por una (`0.22 s` entre estrellas), con escala `1.8 -> 1.0` (`TRANS_BACK`), `JuiceFx.burst_shaped(..., SHAPE_STAR, GOLD)` y sonido ascendente (`star_1`, `star_2`, `star_3`).
  - Mantener `filled` inmediato cuando no se llama `play_reveal()` (para no alterar filas compactas en el mapa o zonas).

### 4.3 `PointCompleteScreen` (`scenes/rewards/point_complete_screen.gd`)
- Al mostrarse:
  - Llamar `_stars.play_reveal()`.
  - Animar el puntaje total con `JuiceFx.count_up()` + entrada escalonada de `ScoreRows`.
  - Si `result.is_record()`, añadir brillo/pulso dorado al aviso de «¡Nuevo récord!» + `AudioManager.play_sfx(&"new_record")`.
  - Lanzar `JuiceFx.confetti_rain(self)` y `AudioManager.play_sfx(&"point_complete")`.

### 4.4 `LevelCompleteScreen` (`scenes/rewards/level_complete_screen.gd`)
- **Animación de estampado del Sello de Valor:**
  - `_seal` inicia en escala `2.2` y `modulate:a = 0.0`, cae a `1.0` en `0.32 s` (`TRANS_EXPO` / `EASE_IN`), al impactar dispara: micro-sacudida del contenedor, `JuiceFx.ripple()` dorado, `JuiceFx.burst_shaped(..., SHAPE_STAR, GOLD, 24)`, `JuiceFx.confetti_rain(self)` y `AudioManager.play_sfx(&"seal_stamp")`.

### 4.5 `LevelUnlockedScreen` y `SealsReadyScreen`
- **`LevelUnlockedScreen`:** *pop* radiante de la nueva zona + chispas + `AudioManager.play_sfx(&"zone_unlock")`.
- **`SealsReadyScreen`:** iluminar los 5 sellos de `SealCollection` en secuencia (`0.12 s` entre cada uno) con pequeños destellos + `JuiceFx.add_sheen()` en el botón «¡Abrir la carta!» + `AudioManager.play_music(&"bgm_finale")`.

### 4.6 `SealedLetterScreen`, `LetterMessageScreen` y `ExpeditionSummaryScreen`
- **`SealedLetterScreen` (`scenes/letter/sealed_letter_screen.gd`):**
  - Al tocar un sello: *pop* + `AudioManager.play_sfx(&"ui_tap")`.
  - Al encajar un sello correcto: `JuiceFx.burst_shaped` + `JuiceFx.ripple` dorado en la frase + `AudioManager.play_sfx(&"seal_stamp")`.
  - En error: `JuiceFx.shake_gentle()` en la frase + `AudioManager.play_sfx(&"answer_wrong")`.
  - Al encajar el **5.º sello**: durante `OPEN_DELAY_SECONDS`, lanzar una **ola dorada secuencial** que hace rebotar e iluminar las 5 frases de arriba a abajo + chispas + `AudioManager.play_sfx(&"letter_unlock")`.
- **`LetterMessageScreen` (`scenes/letter/letter_message_screen.gd`):**
  - En `play_unfold()`: acompañar el despliegue del pergamino con `AudioManager.play_sfx(&"letter_unfold")`, aparición escalonada con *pop* de los 5 `SealBadge` superiores y destellos dorados alrededor de la tarjeta.
- **`ExpeditionSummaryScreen` (`scenes/letter/expedition_summary_screen.gd`):**
  - Lluvia cálida de confeti (`JuiceFx.confetti_rain`) + entrada escalonada de los 5 temas + `AudioManager.play_sfx(&"expedition_complete")`.

---

## 5. Fase 4 · Efectos compartidos y específicos en los 21 Formatos de Reto

### 5.1 Plantilla común (`TriviaRound` y `TriviaFeedback`)
- **`TriviaRound` (`scenes/trivia/trivia_round.gd`):**
  - Al iniciar un reto (`start()`), hacer entrada suave de `_exercise_holder` (`fade + slide 12 px`, `0.20 s`).
  - Al acertar (`_on_answered(true)`): `AudioManager.play_sfx(&"answer_correct")` + ráfaga de chispas doradas/verdes sobre `_feedback` + *pop* y brillo en `_primary_button` («Continuar»).
  - Al fallar (`_on_answered(false)`): `AudioManager.play_sfx(&"answer_wrong")` + `JuiceFx.shake_gentle(_feedback)`.
  - Cuando `_help_button` pasa de deshabilitado a habilitado: `JuiceFx.bounce(_help_button)` + `JuiceFx.pulse_idle(_help_button)` + `AudioManager.play_sfx(&"help_ready")`.
  - Al pulsar «Ver ayuda»: `AudioManager.play_sfx(&"help_used")`.
- **`TriviaFeedback` (`scenes/trivia/trivia_feedback.gd`):**
  - Al cambiar de estado (`CORRECT` / `WRONG`), animar un ligero *pop* de escala (`0.96 -> 1.0`, `0.18 s`).

### 5.2 Efectos por formato (los 21 formatos registrados)

| Grupo | Formatos (`scenes/trivia/...`) | Efectos visuales y sonoros a añadir |
|---|---|---|
| **Selección única y retrato** | `choice_exercise`, `what_would_you_do_exercise`, `who_is_exercise` | Entrada escalonada de `ChoiceCard` (en `who_is`, entrada tipo cartas lanzadas con leve rotación); `attach_button_feel` en cada tarjeta; al acertar, `JuiceFx.bounce` + `burst_shaped(SHAPE_STAR)` sobre la tarjeta correcta; al fallar, `shake_gentle` en la tarjeta elegida. |
| **Selección múltiple** | `select_all_exercise` | *Pop* elástico al seleccionar/deseleccionar (`ui_tap`); al comprobar y acertar, ola secuencial de brillo sobre todas las tarjetas correctas; en error, sacudida suave solo en las incorrectas. |
| **Orden y completado** | `fill_blank_exercise`, `word_order_exercise`, `story_order_exercise` | Deslizamiento/vuelo suave (`fly_to`) de la ficha hacia la casilla y al devolverla + `piece_snap`; rebote al encajar; al acertar la secuencia completa, **ola secuencial** de rebote + estrella de brillo de izquierda a derecha (o arriba a abajo). |
| **Pareo** | `pairing_exercise` | Al seleccionar un elemento: pulso suave; al emparejar correctamente: línea/destello fugaz conectando ambos `PairingItem` + rebote simultáneo + `burst_shaped(SHAPE_STAR)` + `pair_match`; en error, `shake_gentle` en ambos. |
| **Cuenta y reparte** | `count_share_exercise` | Vuelo en parábola (`fly_to`) del objeto hacia/desde `CountBasket` + *squash & stretch* de la canasta + `basket_catch`; al acertar, rebote festivo de todas las canastas con chispas. |
| **Búsquedas y diferencias** | `scene_search_exercise`, `spot_difference_exercise` | En `OvalMark` (`scripts/ui/oval_mark.gd`): animar el progreso del trazo (`0.0 -> 1.0` en `0.26 s`) para que el óvalo fino y translúcido se dibuje alrededor del hallazgo + `burst_shaped(SHAPE_STAR)` + `discovery_found`; *pop* en la casilla de `FoundSlots`; al tocar zona vacía, `ripple` muy sutil (alpha `0.25`) sin texto ni sonido brusco. |
| **Arma la escena** | `scene_build_exercise` | Al arrastrar pieza: escala `1.06` + sombra suave desplazada; al soltar en su lugar: encaje suave + polvo/chispas + `piece_snap`; al devolver a bandeja: retorno elástico; al completar, barrido de luz cálida sobre la escena limpia (sin marcas). |
| **Rompecabezas** | `jigsaw_exercise` | Elevación con sombra al arrastrar; al encajar: mantener `burst` con `SHAPE_STAR` + flash breve + `piece_snap`; al completar, barrido de brillo sobre la imagen terminada. |
| **Revienta burbujas** | `bubble_exercise` | Reemplazar partículas cuadradas por `SHAPE_RING` + gotitas (`SHAPE_CIRCLE`) al reventar + `bubble_pop` con pitch ligeramente ascendente en racha (`1.0 + streak * 0.06`, tope `1.35`); bamboleo sinusoidal suave en el movimiento de burbujas. |
| **Atrapa en la canasta** | `catch_exercise` | Estela ligera de 3–4 puntos detrás de objetos buenos; *squash & stretch* horizontal/vertical en `_basket` al atrapar + `basket_catch`; destello dorado extra al encadenar 3+ aciertos seguidos. |
| **Candado antiguo** | `combination_lock_exercise` | En `LockWheel`: ligero overshoot elástico al girar (`TRANS_BACK`) + `lock_click`; al abrirse `_body`, destello metálico + `burst_shaped(SHAPE_STAR, GOLD, 26)` + micro-sacudida + `lock_open`. *(Sin cambiar tamaño del texto de las ruedas).* |
| **Excavación de arena** | `excavation_exercise` | Partículas de polvo redondeado (`SHAPE_CIRCLE`, color arena) al despejar + `sand_brush`; al revelar cada reliquia: `burst_shaped(SHAPE_STAR)` + `ripple` dorado + `discovery_found`. |
| **Busca en la oscuridad** | `lantern_search_exercise` | Respiración muy sutil del radio de luz en el shader; motas de polvo iluminadas dentro del cono; al descubrir objetivo, `discovery_found` + anillo de chispas; al encontrar todos, expansión suave del radio de luz revelando la escena completa. |
| **Memorama** | `memory_exercise` | Giro de `MemoryCard` más elástico + `card_flip`; al hacer par: pulso sincronizado en ambas cartas + `burst_shaped(SHAPE_STAR)` + `pair_match`. |
| **Inspector con sello** | `stamp_sort_exercise` | Al golpear el sello: micro-sacudida de la tarjeta + `ripple` de tinta + `stamp_hit`; salida rápida en arco sin bloquear la entrada inmediata de la siguiente tarjeta. |
| **Flujo de agua** | `water_path_exercise` | Rebote suave al rotar `PathTile` + `tile_rotate`; sonido continuo suave `water_flow` mientras avanza la corriente; al llegar el agua a `PathGoal`, salpicadura + `burst_shaped(SHAPE_STAR)` + animación de florecimiento más expresiva + `plant_bloom`. |

---

## 6. Fase 5 · Pruebas automatizadas y QA

1. **Pruebas unitarias y de flujo (`tests/`):**
   - Crear `tests/ui/juice_fx_test.gd` (y `.tscn`) verificando que:
     - Todas las funciones de `JuiceFx` funcionan sin errores, respetan `reduce_motion`, no interceptan eventos de ratón (`MOUSE_FILTER_IGNORE`) y limpian nodos/partículas al liberarse el padre.
     - `AudioManager` maneja IDs inexistentes sin errores, aplica `ducking`, respeta `music_enabled` / `sfx_enabled` y persiste `reduce_motion` en `GameSettings`.
   - Ejecutar la suite existente (`tools/run_qa.py` o pruebas en `tests/game/` y `tests/lab/`) para confirmar **cero regresiones** en:
     - `TapShield` y guardia anti-doble toque.
     - Pausa durante retos dinámicos y durante animaciones.
     - Exportación Web/PWA sin errores de consola.
2. **Documentación:**
   - Actualizar `docs/BITACORA.md` al cerrar cada fase.
   - Marcar las casillas completadas en `docs/PENDIENTES.md`.

---

## 7. Catálogo de Audio para `[ANTIGRAVITY]` (Convención de nombres exacta)

Claude Code debe usar **exactamente estos IDs** en las llamadas a `AudioManager.play_sfx()` y `AudioManager.play_music()`. Antigravity producirá o curará los `.ogg` (mono para SFX, estéreo ligero 96–112 kbps para BGM, optimizados para PWA) y documentará sus licencias en `assets/audio/LICENSES.txt`:

### 7.1 SFX (`assets/audio/sfx/<id>.ogg`)
- **UI (6):** `ui_tap`, `ui_locked`, `ui_open`, `ui_close`, `ui_switch`, `page_turn`
- **Retos generales (5):** `answer_correct`, `answer_wrong`, `help_ready`, `help_used`, `clock_tick`
- **Mecánicas específicas (13):** `bubble_pop`, `basket_catch`, `lock_click`, `lock_open`, `sand_brush`, `discovery_found`, `card_flip`, `pair_match`, `stamp_hit`, `piece_snap`, `tile_rotate`, `water_flow`, `plant_bloom`
- **Recompensas y clímax (11):** `star_1`, `star_2`, `star_3`, `score_tick`, `new_record`, `point_complete`, `seal_stamp`, `zone_unlock`, `letter_unlock`, `letter_unfold`, `expedition_complete`

### 7.2 Música de fondo (`assets/audio/music/<id>.ogg`, en bucle limpio)
- `bgm_menu`: Portada y Mapa general (aventura cálida, alegre, acústica).
- `bgm_explore`: Vistas de zona y Retos (curiosa, ligera, sin frecuencias que compitan con las voces de Sofía y Mateo).
- `bgm_finale`: «¡Los cinco sellos!», Carta Sellada, Mensaje Final y Resumen de Expedición (emotiva y celebratoria).

---

## 8. Orden recomendado de ejecución para Claude Code

1. **Fase 1:** `JuiceFx` + `sheen.gdshader` + buses en `default_bus_layout.tres` + `AudioManager` + nuevos campos en `GameSettings`/`OptionsScreen`.
2. **Fase 2:** Transición en `GameFlow` + `FooterAction`/`MarkerButton`/`MedalBadge`/`StepProgress`/`SandClock`/`InfoDialog` + Portada, Mapa, Vistas de Zona (partículas por zona) y `DialogueOverlay`.
3. **Fase 3:** `CelebrationArt`, `StarRow`, `PointCompleteScreen`, `LevelCompleteScreen`, `LevelUnlockedScreen`, `SealsReadyScreen`, `SealedLetterScreen`, `LetterMessageScreen` y `ExpeditionSummaryScreen`.
4. **Fase 4:** `TriviaRound`, `TriviaFeedback`, `OvalMark` animado y los 21 formatos de reto (empezando por los clásicos que hoy están estáticos, luego exploración/armado y finalmente el pulido de los dinámicos).
5. **Fase 5:** Pruebas automatizadas (`tests/ui/juice_fx_test.gd` + regresión de `tests/game/` y `tests/lab/`), revisión de `DESIGN.md` y registro en `docs/BITACORA.md`.
