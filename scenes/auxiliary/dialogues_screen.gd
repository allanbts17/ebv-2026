class_name DialoguesScreen
extends RewardScreen
## «Diálogos», desde la portada: vuelve a escuchar las escenas de Sofía y Mateo. Una fila para la
## expedición (inicio y final) y otra por zona (llegada y sello). Las que aún no se han visto llevan
## candado. Solo avisa lo que se tocó: `GameFlow` reproduce la escena o explica cómo descubrirla.

signal dialogue_selected(id: StringName)
signal locked_selected(id: StringName)

const PLAY_ICON: Texture2D = preload("res://assets/theme/icons/audio_light.svg")
const PADLOCK_IMAGE: Texture2D = preload("res://assets/ui/rewards/padlock.png")
const BUTTON_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const BUTTON_SIZE := Vector2(184, 96)
const BUTTON_FONT_SIZE := 26
const ICON_WIDTH := 32
const HERO_TITLE := "¡Escúchalos otra vez!"
const VOICE_TEXT := "Elige un momento de la aventura."
const NO_VOICE_TEXT := "La lectura en voz alta está desactivada: podrás leerlos."

var _buttons: Dictionary[StringName, Button] = {}


## `unlocked`: los identificadores de las escenas que ya se pueden repetir.
func show_dialogues(expedition: ExpeditionData, unlocked: Array[StringName], voice_enabled: bool) -> void:
	_set_heading("Sofía y Mateo", "Diálogos", "Volver al inicio")
	_content.add_theme_constant_override(&"separation", 10)
	_add_hero(null, HERO_TITLE, "")
	set_voice_enabled(voice_enabled)
	_add_row(expedition.dialogues, "La expedición",
			{DialogueCatalog.INTRO: "Inicio", DialogueCatalog.FINALE: "Final"}, unlocked)
	for level in expedition.levels:
		_add_row(expedition.dialogues, level.title,
				{DialogueCatalog.level_start_id(level): "Llegada", DialogueCatalog.level_end_id(level): "Sello"}, unlocked)
	_secondary_button.visible = false
	_set_actions("", "Volver al inicio")


func set_voice_enabled(is_enabled: bool) -> void:
	_hero_text.text = VOICE_TEXT if is_enabled else NO_VOICE_TEXT


## Nulo si la expedición no tiene esa escena.
func get_dialogue_button(id: StringName) -> Button:
	return _buttons.get(id)


func get_dialogue_buttons() -> Array[Button]:
	return _buttons.values()


func _add_row(catalog: DialogueCatalog, title: String, moments: Dictionary, unlocked: Array[StringName]) -> void:
	var ids := moments.keys().filter(func(id: StringName) -> bool: return catalog.get_sequence(id) != null)
	if ids.is_empty():
		return
	var panel := _add_panel(RewardPanel.Look.PAPER, title, "")
	for id: StringName in ids:
		panel.add_action(_make_button(id, title, moments[id], unlocked.has(id)))


func _make_button(id: StringName, title: String, moment: String, is_unlocked: bool) -> Button:
	var button := Button.new()
	button.name = String(id)
	button.text = moment
	button.icon = PLAY_ICON if is_unlocked else PADLOCK_IMAGE
	button.theme_type_variation = &"BlueButton" if is_unlocked else &"NeutralButton"
	button.custom_minimum_size = BUTTON_SIZE
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override(&"font", BUTTON_FONT)
	button.add_theme_font_size_override(&"font_size", BUTTON_FONT_SIZE)
	button.add_theme_constant_override(&"icon_max_width", ICON_WIDTH)
	button.accessibility_name = "%s, %s, %s" % [title, moment, "escuchar" if is_unlocked else "bloqueado"]
	button.pressed.connect((dialogue_selected if is_unlocked else locked_selected).emit.bind(id))
	JuiceFx.attach_button_feel(button)
	_buttons[id] = button
	return button
