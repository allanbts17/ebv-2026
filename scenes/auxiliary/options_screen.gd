class_name OptionsScreen
extends RewardScreen
## «Opciones» desde la portada (dificultad y audio) y «Ajustes de audio» desde la pausa de un
## reto (auxiliares.html). En la pausa no se ofrece la dificultad: cambiarla cambiaría el
## avance del desafío que se está jugando. Solo avisa lo que se tocó; `GameFlow` guarda los ajustes.

signal difficulty_selected(difficulty: StringName)
signal music_toggled
signal voice_toggled
signal timer_toggled
signal reduce_motion_toggled
signal debug_toggled

const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const HERO_SIZE := Vector2(150, 150)

var _difficulty_selector: DifficultySelector
var _sound_switch: SettingSwitch
var _music_switch: SettingSwitch
var _voice_switch: SettingSwitch
## «Jugar sin tiempo»: encendido, no hay reloj.
var _untimed_switch: SettingSwitch
var _reduce_motion_switch: SettingSwitch
var _debug_switch: SettingSwitch


func show_options(settings: GameSettings, with_difficulty: bool) -> void:
	_set_heading("El cofre de los tesoros", "Opciones" if with_difficulty else "Ajustes de audio",
			"Volver al inicio" if with_difficulty else "Volver a la pausa")
	# En «Opciones» los ajustes ocupan el sitio de la ilustración y su título para caber sin desplazarse.
	if not with_difficulty:
		var compass := TextureRect.new()
		compass.texture = COMPASS_IMAGE
		compass.custom_minimum_size = HERO_SIZE
		compass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		compass.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_add_hero(compass, "Juega a tu manera", "Escoge cómo quieres escuchar el juego.")
	else:
		_difficulty_selector = DifficultySelector.new()
		_difficulty_selector.name = "DifficultySelector"
		_difficulty_selector.show_selected(settings.difficulty)
		_difficulty_selector.difficulty_selected.connect(difficulty_selected.emit)
		_add_panel(RewardPanel.Look.PAPER, "Dificultad", "Cada una guarda su propio avance.").add_body(_difficulty_selector)
	_add_sound_row(settings)
	_voice_switch = _add_switch("Lectura en voz alta", "Escucha las consignas cuando lo necesites.", settings.voice_enabled)
	_voice_switch.pressed.connect(voice_toggled.emit)
	if with_difficulty:
		_untimed_switch = _add_switch("Jugar sin tiempo", "Sin reloj ni premio por rapidez.", not settings.timer_enabled)
		_untimed_switch.pressed.connect(timer_toggled.emit)
		_reduce_motion_switch = _add_switch("Menos movimiento", "Animaciones más tranquilas.", settings.reduce_motion)
		_reduce_motion_switch.pressed.connect(reduce_motion_toggled.emit)
	# «Modo debug» ocupa el lugar de la nota final para que todo siga cabiendo sin desplazarse.
	if with_difficulty and GameSettings.DEBUG_OPTION:
		_debug_switch = _add_switch("Modo debug", "Abre todos los retos.", settings.debug_enabled)
		_debug_switch.pressed.connect(debug_toggled.emit)
	else:
		_add_panel(RewardPanel.Look.BLUE, "Siempre puedes leer", "El audio es opcional y puedes jugar con o sin sonido.")
	_set_actions("Laboratorios", "Listo")
	_show_labs_action(_debug_switch != null and settings.debug_enabled)


## El botón de sonido de la cabecera y el interruptor son el mismo ajuste.
func set_sound_enabled(is_enabled: bool) -> void:
	super(is_enabled)
	if _sound_switch != null:
		_sound_switch.is_on = is_enabled


func set_music_enabled(is_enabled: bool) -> void:
	_music_switch.is_on = is_enabled


func set_voice_enabled(is_enabled: bool) -> void:
	_voice_switch.is_on = is_enabled


func set_timer_enabled(is_enabled: bool) -> void:
	_untimed_switch.is_on = not is_enabled


func set_reduce_motion(is_enabled: bool) -> void:
	_reduce_motion_switch.is_on = is_enabled


func set_debug_enabled(is_enabled: bool) -> void:
	_debug_switch.is_on = is_enabled
	_show_labs_action(is_enabled)


## Nulo en «Ajustes de audio».
func get_difficulty_selector() -> DifficultySelector:
	return _difficulty_selector


func get_sound_switch() -> SettingSwitch:
	return _sound_switch


func get_music_switch() -> SettingSwitch:
	return _music_switch


func get_voice_switch() -> SettingSwitch:
	return _voice_switch


## Nulo en «Ajustes de audio».
func get_untimed_switch() -> SettingSwitch:
	return _untimed_switch


## Nulo en «Ajustes de audio».
func get_reduce_motion_switch() -> SettingSwitch:
	return _reduce_motion_switch


## Nulo si no se ofrece el modo debug.
func get_debug_switch() -> SettingSwitch:
	return _debug_switch


## «Laboratorios», solo con el modo debug activado.
func _show_labs_action(is_debug: bool) -> void:
	_secondary_button.visible = is_debug and LabsScreen.is_available()


## «Sonidos» (todo el audio) y «Música» comparten fila para que la pantalla quepa sin desplazarse.
func _add_sound_row(settings: GameSettings) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 16)
	_content.add_child(row)
	_sound_switch = _add_switch("Sonidos", "", settings.sound_enabled)
	_sound_switch.pressed.connect(sound_toggled.emit)
	_music_switch = _add_switch("Música", "", settings.music_enabled)
	_music_switch.pressed.connect(music_toggled.emit)
	for panel: Control in _content.get_children().slice(-2):
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.reparent(row, false)


func _add_switch(title: String, text: String, is_on: bool) -> SettingSwitch:
	var setting := SettingSwitch.new(title)
	setting.is_on = is_on
	_add_panel(RewardPanel.Look.PAPER, title, text).add_action(setting)
	return setting
