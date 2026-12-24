class_name DialogueStyle
extends Resource
## Aspecto y ritmo de la ventana de diálogo, editables desde el Inspector. Las fuentes vacías usan
## las del tema.

enum PortraitLayout {
	## Los dos personajes de pie sobre la ventana; el que escucha se atenúa.
	ABOVE_BOX,
	## Solo quien habla, dentro de la ventana y junto al texto.
	INSIDE_LEFT_RIGHT,
	## Solo quien habla, de pie sobre la ventana, en su lado.
	FLOATING_SIDE,
}

@export_group("Ventana")
@export var panel_style: StyleBox
## Si es `StyleBoxFlat`, toma el color de cada personaje.
@export var name_plate_style: StyleBox
@export var dim_background_color: Color = Color(0.1882, 0.149, 0.0863, 0.45)
@export var box_max_width: int = 660
@export var box_margin_bottom: int = 36
@export var content_padding: Vector2i = Vector2i(28, 22)

@export_group("Retrato")
@export var portrait_layout: PortraitLayout = PortraitLayout.ABOVE_BOX
## Espacio de cada retrato. Una figura de cuerpo entero se muestra hasta donde quepa, desde arriba.
@export var portrait_size: Vector2 = Vector2(300, 400)
@export var dim_inactive_speaker: bool = true

@export_group("Texto")
@export var text_font: Font
@export var text_bold_font: Font
@export var text_font_size: int = 30
@export var name_font: Font
@export var name_font_size: int = 28
@export var text_color: Color = Color("594332")
@export var line_separation: int = -6
## Alto reservado para el texto, en líneas, para que la ventana no cambie de tamaño en cada frase.
@export_range(1, 8) var text_min_lines: int = 5

@export_group("Ritmo")
## 0 muestra el texto al instante.
@export var typewriter_chars_per_sec: float = 42.0
## Pasa solo a la siguiente línea cuando termina la voz.
@export var auto_advance_after_voice: bool = false
