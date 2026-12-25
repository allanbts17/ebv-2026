class_name ScreenSound
extends RefCounted
## Detalles comunes de la cabecera del mapa y de las zonas: el botón de sonido a la derecha y
## los segmentos de avance en verde, como en mapa.html y nivel-1.html.

const SOUND_ON_ICON: Texture2D = preload("res://assets/ui/icons/audio.svg")
const SOUND_OFF_ICON: Texture2D = preload("res://assets/theme/icons/audio_off.svg")
const DESCRIPTION := "Ajustes de audio"
const PROGRESS_FILL := Color("397d32")
const PROGRESS_EDGE := Color("22551f")


static func show_on_header(header: ScreenHeader, is_enabled: bool) -> void:
	header.set_right_action(SOUND_ON_ICON if is_enabled else SOUND_OFF_ICON, DESCRIPTION)


static func show_on_header_extra(header: ScreenHeader, is_enabled: bool) -> void:
	header.set_right_extra_action(SOUND_ON_ICON if is_enabled else SOUND_OFF_ICON, DESCRIPTION)


static func show_on_button(button: Button, is_enabled: bool) -> void:
	button.icon = SOUND_ON_ICON if is_enabled else SOUND_OFF_ICON
	button.tooltip_text = DESCRIPTION
	button.accessibility_name = DESCRIPTION


static func style_progress(header: ScreenHeader) -> void:
	var steps := header.get_steps()
	steps.filled_fill = PROGRESS_FILL
	steps.filled_edge = PROGRESS_EDGE
