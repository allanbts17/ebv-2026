class_name OptionsScreen
extends RewardScreen
## «Opciones» desde la portada (dificultad y audio) y «Ajustes de audio» desde la pausa de un
## ejercicio (auxiliares.html). En la pausa no se ofrece la dificultad: cambiarla cambiaría el
## avance del punto que se está jugando. Solo avisa lo que se tocó; `GameFlow` guarda los ajustes.

signal difficulty_selected(difficulty: StringName)
signal voice_toggled
signal timer_toggled
signal debug_toggled

const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const HERO_SIZE := Vector2(150, 150)

var _difficulty_selector: DifficultySelector
var _sound_switch: SettingSwitch
var _voice_switch: SettingSwitch
## «Jugar sin tiempo»: encendido, no hay reloj.
var _untimed_switch: SettingSwitch
var _debug_switch: SettingSwitch


func show_options(settings: GameSettings, with_difficulty: bool) -> void:
	_set_heading("El cofre de los tesoros", "Opciones" if with_difficulty else "Ajustes de audio",
			"Volver al inicio" if with_difficulty else "Volver a la pausa")
	var compass := TextureRect.new()
	compass.texture = COMPASS_IMAGE
	compass.custom_minimum_size = HERO_SIZE
	compass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	compass.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# En «Opciones» los ajustes ocupan el sitio de la brújula para caber sin desplazarse.
	compass.visible = not with_difficulty
	_add_hero(compass, "Juega a tu manera",
			"Escoge cómo quieres jugar." if with_difficulty else "Escoge cómo quieres escuchar el juego.")
	if with_difficulty:
		_difficulty_selector = DifficultySelector.new()
		_difficulty_selector.name = "DifficultySelector"
		_difficulty_selector.show_selected(settings.difficulty)
		_difficulty_selector.difficulty_selected.connect(difficulty_selected.emit)
		_add_panel(RewardPanel.Look.PAPER, "Dificultad", "Cada una guarda su propio avance.").add_body(_difficulty_selector)
	_sound_switch = _add_switch("Sonidos del juego", "Efectos y celebraciones.", settings.sound_enabled)
	_sound_switch.pressed.connect(sound_toggled.emit)
	_voice_switch = _add_switch("Lectura en voz alta", "Escucha las consignas cuando lo necesites.", settings.voice_enabled)
	_voice_switch.pressed.connect(voice_toggled.emit)
	if with_difficulty:
		_untimed_switch = _add_switch("Jugar sin tiempo", "Sin reloj ni premio por rapidez.", not settings.timer_enabled)
		_untimed_switch.pressed.connect(timer_toggled.emit)
	# «Modo debug» ocupa el lugar de la nota final para que todo siga cabiendo sin desplazarse.
	if with_difficulty and GameSettings.DEBUG_OPTION:
		_debug_switch = _add_switch("Modo debug", "Abre todos los ejercicios.", settings.debug_enabled)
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


func set_voice_enabled(is_enabled: bool) -> void:
	_voice_switch.is_on = is_enabled


func set_timer_enabled(is_enabled: bool) -> void:
	_untimed_switch.is_on = not is_enabled


func set_debug_enabled(is_enabled: bool) -> void:
	_debug_switch.is_on = is_enabled
	_show_labs_action(is_enabled)


## Nulo en «Ajustes de audio».
func get_difficulty_selector() -> DifficultySelector:
	return _difficulty_selector


func get_sound_switch() -> SettingSwitch:
	return _sound_switch


func get_voice_switch() -> SettingSwitch:
	return _voice_switch


## Nulo en «Ajustes de audio».
func get_untimed_switch() -> SettingSwitch:
	return _untimed_switch


## Nulo si no se ofrece el modo debug.
func get_debug_switch() -> SettingSwitch:
	return _debug_switch


## «Laboratorios», solo con el modo debug activado.
func _show_labs_action(is_debug: bool) -> void:
	_secondary_button.visible = is_debug and LabsScreen.is_available()


func _add_switch(title: String, text: String, is_on: bool) -> SettingSwitch:
	var setting := SettingSwitch.new(title)
	setting.is_on = is_on
	_add_panel(RewardPanel.Look.PAPER, title, text).add_action(setting)
	return setting
