class_name HelpScreen
extends RewardScreen
## «Cómo jugar» (auxiliares.html): la misión y los cuatro pasos de la expedición. El desenlace
## es el de la Carta Sellada, que reemplaza al cofre del prototipo. Al final, cómo repetir los diálogos. Pie: «¡A explorar!».

## Se carga al abrir la pantalla: con `preload` retrasaría el arranque del juego.
const LOGO_PATH := "res://assets/branding/logo-exploradores.webp"
const POINT_IMAGE: Texture2D = preload("res://assets/ui/markers/medal-open-blank.svg")
const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")
const SCROLL_IMAGE: Texture2D = preload("res://assets/ui/rewards/scroll.png")
const DIALOGUE_IMAGE: Texture2D = preload("res://assets/ui/icons/dialogue.svg")
const LOGO_SIZE := Vector2(300, 240)
## Con el recuadro de los diálogos, para que todo quepa sin desplazarse.
const COMPACT_LOGO_SIZE := Vector2(300, 170)


func show_steps(map_image: Texture2D, has_dialogues: bool) -> void:
	_set_heading("El cofre de los tesoros", "Cómo jugar", "Volver al inicio")
	_content.add_theme_constant_override(&"separation", 12 if has_dialogues else 16)
	var logo := TextureRect.new()
	logo.name = "Logo"
	logo.texture = load(LOGO_PATH) as Texture2D
	logo.custom_minimum_size = COMPACT_LOGO_SIZE if has_dialogues else LOGO_SIZE
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var multiply := CanvasItemMaterial.new()
	multiply.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	logo.material = multiply
	_add_hero(logo, "¡Hola, explorador!", "Tu misión es abrir la Carta Sellada.")
	_add_panel(RewardPanel.Look.PAPER, "Explora el mapa", "Entra a una zona y toca un desafío disponible.",
			_square_of(map_image))
	_add_panel(RewardPanel.Look.PAPER, "Resuelve los retos", "Gana estrellas antes de que se acabe la arena.", POINT_IMAGE)
	_add_panel(RewardPanel.Look.PAPER, "Gana los sellos", "Completa cada zona para guardar su sello.", BOOK_IMAGE)
	_add_panel(RewardPanel.Look.PAPER, "Abre la Carta Sellada", "Reúne los cinco sellos y descubre su mensaje.", SCROLL_IMAGE)
	if has_dialogues:
		_add_panel(RewardPanel.Look.BLUE, "Escucha a Sofía y Mateo", "Tócalos en el inicio para repetir sus diálogos.", DIALOGUE_IMAGE)
	_secondary_button.visible = false
	_set_actions("", "¡A explorar!")


## El centro del mapa, cuadrado para que se reconozca en pequeño.
static func _square_of(image: Texture2D) -> AtlasTexture:
	var side := minf(image.get_width(), image.get_height())
	var square := AtlasTexture.new()
	square.atlas = image
	square.region = Rect2((image.get_size() - Vector2(side, side)) / 2.0, Vector2(side, side))
	return square
