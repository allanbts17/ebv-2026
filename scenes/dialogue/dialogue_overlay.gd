class_name DialogueOverlay
extends Control
## Ventana de diálogo sobre la pantalla: retratos, nombre, texto que se va escribiendo y voz. Un
## toque en cualquier parte completa el texto; el siguiente pasa de línea. Funciona igual sin voz
## grabada. El aspecto sale de `DialogueStyle` y el contenido de `DialogueSequence`; aquí no se
## decide cuándo aparece ni se guarda si ya se vio (`GameFlow`).

signal line_shown(index: int, line: DialogueLine)
signal dialogue_finished(sequence_id: StringName, was_skipped: bool)

## Tras cada toque atendido se ignoran los demás un instante, para no saltarse una línea.
const INPUT_GUARD_SECONDS := 0.25
const FADE_SECONDS := 0.18
## Respiro al escribir tras el final de una oración.
const SENTENCE_PAUSE_SECONDS := 0.12
const SENTENCE_ENDS := ".!?…"
const NEXT_TEXT := "Siguiente"
const LISTEN_TEXT := "Repetir"
const SPEAKING_TEXT := "Hablando…"
const SIDE_MARGIN := 12.0
const PORTRAIT_INSET := 14.0
## Lo que la ventana tapa del borde inferior de los retratos.
const PORTRAIT_OVERLAP := 26.0
const NAME_INSET := 26.0
## La capa cubre toda la ventana, pero «Saltar» se queda junto a la columna de juego.
const COLUMN_WIDTH := 720.0
const SKIP_MARGIN := 24.0

## Usado cuando ni la línea ni la escena tienen un estilo propio.
@export var default_style: DialogueStyle

## Lectura en voz alta y sonidos activados. Sin ella se ve el diálogo, pero no suena.
var voice_enabled: bool = true
## Modo de lipsync: `CARTOON_VISEMES` (vocales y consonantes precalculadas) o `VOLUME`.
var lip_sync_mode: VoiceLipSync.Mode = VoiceLipSync.Mode.CARTOON_VISEMES:
	set(value):
		lip_sync_mode = value
		_lip_sync.mode = value

var _sequence: DialogueSequence
var _line_index: int = -1
var _style: DialogueStyle
var _voice: AudioStream
var _typed_chars: float = 0.0
var _is_typing: bool = false
var _typing_pause: float = 0.0
var _ignore_input_until_msec: int = 0
var _fade: Tween
var _lip_sync := VoiceLipSync.new()

@onready var _dim: ColorRect = %Dim
@onready var _left_portrait: DialoguePortrait = %LeftPortrait
@onready var _right_portrait: DialoguePortrait = %RightPortrait
@onready var _inside_portrait: DialoguePortrait = %InsidePortrait
@onready var _box: PanelContainer = %Box
@onready var _padding: MarginContainer = %Padding
@onready var _row: HBoxContainer = %Row
@onready var _text_label: RichTextLabel = %TextLabel
@onready var _name_plate: PanelContainer = %NamePlate
@onready var _name_label: Label = %NameLabel
@onready var _listen_button: Button = %ListenButton
@onready var _next_button: Button = %NextButton
@onready var _skip_button: Button = %SkipButton
@onready var _voice_player: AudioStreamPlayer = %VoicePlayer


func _ready() -> void:
	visible = false
	set_process(false)
	_next_button.pressed.connect(_on_advance_requested)
	_skip_button.pressed.connect(_on_skip_pressed)
	_listen_button.pressed.connect(_play_voice)
	_voice_player.finished.connect(_on_voice_finished)
	for button: Button in [_next_button, _skip_button, _listen_button]:
		JuiceFx.attach_button_feel(button)
	for control: Control in [self, _box, _name_plate]:
		control.resized.connect(_layout)
	# El texto conoce su alto un instante después de cambiar; la ventana debe seguirlo.
	_box.minimum_size_changed.connect(_layout)


## Escribe el texto poco a poco y mueve la boca de quien habla al ritmo del audio.
func _process(delta: float) -> void:
	if _is_typing:
		_type(delta)
		if int(_typed_chars) >= _text_label.get_total_character_count():
			_complete_text()
		else:
			_text_label.visible_characters = int(_typed_chars)
	if _voice_player.playing and _sequence != null and _line_index >= 0:
		var mouth_frame := _lip_sync.sample(delta, true, _voice_player.get_playback_position())
		get_speaker_portrait().set_mouth_frame(mouth_frame)
	elif not _is_typing:
		set_process(false)


func _type(delta: float) -> void:
	if _typing_pause > 0.0:
		_typing_pause -= delta
		return
	var before := int(_typed_chars)
	_typed_chars += delta * _style.typewriter_chars_per_sec
	var text := _text_label.get_parsed_text()
	for index in range(before, mini(int(_typed_chars), text.length() - 1)):
		if SENTENCE_ENDS.contains(text[index]) and text[index + 1] == " ":
			_typed_chars = index + 1.0
			_typing_pause = SENTENCE_PAUSE_SECONDS
			return


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_on_advance_requested()


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		_on_advance_requested()


func play(sequence: DialogueSequence) -> void:
	stop()
	if sequence == null or not sequence.is_valid():
		push_error("La escena de diálogo no es válida.")
		return
	_sequence = sequence
	_skip_button.visible = sequence.skippable
	_show_cast()
	visible = true
	AudioManager.set_dialogue_open(true)
	modulate.a = 0.0
	_fade = create_tween()
	_fade.tween_property(self, ^"modulate:a", 1.0, FADE_SECONDS)
	_guard_input()
	_show_line(0)


## Cierra sin avisar, al cambiar de pantalla.
func stop() -> void:
	if _fade != null:
		_fade.kill()
	visible = false
	AudioManager.set_dialogue_open(false)
	_is_typing = false
	set_process(false)
	_voice_player.stop()
	_reset_lip_sync()
	_sequence = null
	_line_index = -1


func is_open() -> bool:
	return visible


func is_typing() -> bool:
	return _is_typing


func is_speaking() -> bool:
	return _voice_player.playing


## Los toques cuentan otra vez, pasado el instante tras el último.
func is_accepting_input() -> bool:
	return visible and Time.get_ticks_msec() >= _ignore_input_until_msec


func get_sequence() -> DialogueSequence:
	return _sequence


func get_line_index() -> int:
	return _line_index


func get_text_label() -> RichTextLabel:
	return _text_label


func get_box() -> Control:
	return _box


func get_name_plate() -> Control:
	return _name_plate


func get_speaker_name() -> String:
	return _name_label.text


func get_next_button() -> Button:
	return _next_button


func get_skip_button() -> Button:
	return _skip_button


func get_listen_button() -> Button:
	return _listen_button


func get_lip_sync() -> VoiceLipSync:
	return _lip_sync


## El retrato de quien habla.
func get_speaker_portrait() -> DialoguePortrait:
	if _style.portrait_layout == DialogueStyle.PortraitLayout.INSIDE_LEFT_RIGHT:
		return _inside_portrait
	return _portrait_at(_sequence.lines[_line_index].get_side())


## El retrato del otro lado, visible solo si se muestran los dos personajes.
func get_listener_portrait() -> DialoguePortrait:
	return _right_portrait if get_speaker_portrait() == _left_portrait else _left_portrait


# --- Líneas ---------------------------------------------------------------------

## Pone en cada lado a su primer personaje, para que los dos estén desde el principio.
func _show_cast() -> void:
	for side: DialogueCharacter.StageSide in [DialogueCharacter.StageSide.LEFT, DialogueCharacter.StageSide.RIGHT]:
		for line in _sequence.lines:
			if line.get_side() == side:
				_portrait_at(side).show_character(line.speaker, DialogueCharacter.DEFAULT_EXPRESSION)
				break


func _show_line(line_index: int) -> void:
	var is_first := _line_index == -1
	_line_index = line_index
	var line := _sequence.lines[line_index]
	_apply_style(_style_for(line))
	_show_speaker(line, not is_first)
	_text_label.text = line.text
	_typed_chars = 0.0
	_typing_pause = 0.0
	JuiceFx.stop_pulse(_next_button)
	_is_typing = _style.typewriter_chars_per_sec > 0.0
	_text_label.visible_characters = 0 if _is_typing else -1
	_next_button.text = _sequence.closing_text if line_index == _sequence.lines.size() - 1 else NEXT_TEXT
	_voice = _sequence.get_voice(line_index)
	_listen_button.visible = _voice != null and voice_enabled
	_play_voice()
	_sync_process_state()
	_layout()
	line_shown.emit(line_index, line)


func _show_speaker(line: DialogueLine, animate: bool) -> void:
	_name_label.text = line.speaker.display_name
	_name_label.add_theme_color_override(&"font_color", line.speaker.name_text_color)
	var plate := _style.name_plate_style
	if plate is StyleBoxFlat:
		plate = plate.duplicate()
		(plate as StyleBoxFlat).bg_color = line.speaker.name_plate_color
	if plate != null:
		_name_plate.add_theme_stylebox_override(&"panel", plate)
	var is_inside := _style.portrait_layout == DialogueStyle.PortraitLayout.INSIDE_LEFT_RIGHT
	var shows_both := _style.portrait_layout == DialogueStyle.PortraitLayout.ABOVE_BOX
	_inside_portrait.visible = is_inside
	if is_inside:
		_inside_portrait.show_character(line.speaker, line.expression)
		_row.move_child(_inside_portrait, 0 if line.get_side() == DialogueCharacter.StageSide.LEFT else 1)
	var speaker := _portrait_at(line.get_side())
	speaker.show_character(line.speaker, line.expression)
	for portrait: DialoguePortrait in [_left_portrait, _right_portrait]:
		portrait.visible = portrait.get_character() != null and not is_inside and (shows_both or portrait == speaker) \
				and _has_line_at(DialogueCharacter.StageSide.LEFT if portrait == _left_portrait else DialogueCharacter.StageSide.RIGHT)
		portrait.set_active(portrait == speaker or not _style.dim_inactive_speaker, animate)
	_reset_lip_sync()


func _complete_text() -> void:
	_is_typing = false
	_text_label.visible_characters = -1
	# El texto está completo: invita a seguir.
	JuiceFx.pulse(_next_button, 0.03)
	_sync_process_state()


func _on_advance_requested() -> void:
	if not is_accepting_input():
		return
	_guard_input()
	if _is_typing:
		_complete_text()
	else:
		_go_to_next_line()


func _go_to_next_line() -> void:
	_voice_player.stop()
	if _line_index + 1 < _sequence.lines.size():
		_show_line(_line_index + 1)
	else:
		_finish(false)


func _on_skip_pressed() -> void:
	if is_accepting_input():
		_finish(true)


func _finish(was_skipped: bool) -> void:
	var sequence_id := _sequence.id
	stop()
	dialogue_finished.emit(sequence_id, was_skipped)


func _guard_input() -> void:
	_ignore_input_until_msec = Time.get_ticks_msec() + ceili(INPUT_GUARD_SECONDS * 1000.0)


# --- Voz ------------------------------------------------------------------------

func _play_voice() -> void:
	_voice_player.stop()
	_reset_lip_sync()
	if _voice != null and voice_enabled:
		var clip_id := _voice.resource_path.get_file().get_basename() if not _voice.resource_path.is_empty() else ""
		_lip_sync.mode = lip_sync_mode
		_lip_sync.set_clip(clip_id)
		_voice_player.stream = _voice
		_voice_player.play()
	_listen_button.text = SPEAKING_TEXT if _voice_player.playing else LISTEN_TEXT
	_sync_process_state()


func _on_voice_finished() -> void:
	_reset_lip_sync()
	_sync_process_state()
	_listen_button.text = LISTEN_TEXT
	if visible and _style.auto_advance_after_voice:
		_go_to_next_line()


func _reset_lip_sync() -> void:
	_lip_sync.reset()
	for portrait: DialoguePortrait in [_left_portrait, _right_portrait, _inside_portrait]:
		if portrait != null:
			portrait.set_mouth_frame(-1)


func _sync_process_state() -> void:
	set_process(_is_typing or _voice_player.playing)


# --- Aspecto --------------------------------------------------------------------

func _style_for(line: DialogueLine) -> DialogueStyle:
	if line.style_override != null:
		return line.style_override
	if _sequence.style != null:
		return _sequence.style
	return default_style if default_style != null else DialogueStyle.new()


func _apply_style(style: DialogueStyle) -> void:
	_style = style
	_dim.color = style.dim_background_color
	if style.panel_style != null:
		_box.add_theme_stylebox_override(&"panel", style.panel_style)
	for side: String in ["left", "right"]:
		_padding.add_theme_constant_override("margin_" + side, style.content_padding.x)
	for side: String in ["top", "bottom"]:
		_padding.add_theme_constant_override("margin_" + side, style.content_padding.y)
	_set_font(_text_label, &"normal_font", style.text_font)
	_set_font(_text_label, &"bold_font", style.text_bold_font)
	_set_font(_name_label, &"font", style.name_font)
	_text_label.add_theme_font_size_override(&"normal_font_size", style.text_font_size)
	_text_label.add_theme_font_size_override(&"bold_font_size", style.text_font_size)
	_text_label.add_theme_color_override(&"default_color", style.text_color)
	_text_label.add_theme_constant_override(&"line_separation", style.line_separation)
	_name_label.add_theme_font_size_override(&"font_size", style.name_font_size)
	var line_height := _text_label.get_theme_font(&"normal_font").get_height(style.text_font_size)
	_text_label.custom_minimum_size.y = line_height * style.text_min_lines + style.line_separation * (style.text_min_lines - 1)
	_inside_portrait.custom_minimum_size = style.portrait_size


func _set_font(control: Control, font_name: StringName, font: Font) -> void:
	if font != null:
		control.add_theme_font_override(font_name, font)
	else:
		control.remove_theme_font_override(font_name)


## La ventana crece hacia arriba desde su margen inferior; los retratos y el nombre la siguen.
func _layout() -> void:
	if _style == null:
		return
	var width := minf(_style.box_max_width, size.x - SIDE_MARGIN * 2.0)
	_box.offset_left = -width / 2.0
	_box.offset_right = width / 2.0
	_box.offset_bottom = -_style.box_margin_bottom
	_box.offset_top = -_style.box_margin_bottom - _box.get_combined_minimum_size().y
	var box := _box.get_rect()
	var portrait_size := _style.portrait_size.min(Vector2(width / 2.0, box.position.y + PORTRAIT_OVERLAP))
	var portrait_top := box.position.y + PORTRAIT_OVERLAP - portrait_size.y
	_left_portrait.size = portrait_size
	_left_portrait.position = Vector2(box.position.x + PORTRAIT_INSET, portrait_top)
	_right_portrait.size = portrait_size
	_right_portrait.position = Vector2(box.end.x - PORTRAIT_INSET - portrait_size.x, portrait_top)
	_name_plate.size = _name_plate.get_combined_minimum_size()
	var column_end := (size.x + minf(size.x, COLUMN_WIDTH)) / 2.0
	_skip_button.position.x = column_end - SKIP_MARGIN - _skip_button.size.x
	var is_left := _sequence == null or _sequence.lines[_line_index].get_side() == DialogueCharacter.StageSide.LEFT
	_name_plate.position = Vector2(
			box.position.x + NAME_INSET if is_left else box.end.x - NAME_INSET - _name_plate.size.x,
			box.position.y - _name_plate.size.y / 2.0)


func _portrait_at(side: DialogueCharacter.StageSide) -> DialoguePortrait:
	return _left_portrait if side == DialogueCharacter.StageSide.LEFT else _right_portrait


func _has_line_at(side: DialogueCharacter.StageSide) -> bool:
	return _sequence.lines.any(func(line: DialogueLine) -> bool: return line.get_side() == side)
