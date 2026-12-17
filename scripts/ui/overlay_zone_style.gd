class_name OverlayZoneStyle
extends RefCounted
## Aspecto de las zonas táctiles que se superponen a una ilustración («Encuentra en la escena»,
## «Arma la escena»), según los prototipos: lugar vacío punteado, lugar disponible en azul,
## hallazgo o acierto con borde verde, error con borde coral y ayuda con contorno azul punteado.
## El relleno es translúcido para que la ilustración se siga viendo.

enum Kind { NONE, EMPTY, TARGETABLE, CORRECT, WRONG, HINT }

const LOOKS := {
	Kind.EMPTY: {"fill": Color(1.0, 0.969, 0.902, 0.2), "edge": Color("986e3a"), "dashed": true,
			"text": Color("765128"), "tag": UiPalette.CREAM},
	Kind.TARGETABLE: {"fill": Color(0.851, 0.953, 1.0, 0.33), "edge": Color("36a5ce"), "dashed": true,
			"text": UiPalette.CARDS.selected.text, "tag": UiPalette.CARDS.selected.fill},
	Kind.CORRECT: {"fill": Color(0.882, 0.953, 0.831, 0.18), "edge": Color("397d32"), "dashed": false,
			"text": UiPalette.CARDS.correct.text, "tag": UiPalette.CARDS.correct.fill},
	Kind.WRONG: {"fill": Color(1.0, 0.882, 0.835, 0.27), "edge": UiPalette.CARDS.wrong.edge, "dashed": false,
			"text": UiPalette.CARDS.wrong.text, "tag": UiPalette.CARDS.wrong.fill},
	Kind.HINT: {"fill": Color(0.851, 0.953, 1.0, 0.22), "edge": UiPalette.FOCUS, "dashed": true,
			"text": UiPalette.CARDS.selected.text, "tag": UiPalette.CARDS.help.fill},
}
const EDGE_WIDTH := 4
const RADIUS := 22


## Viste la zona con el relleno y, si no es punteado, el borde del tipo dado.
static func apply(button: Button, kind: Kind) -> void:
	var face: StyleBox = StyleBoxEmpty.new()
	if kind != Kind.NONE:
		var look: Dictionary = LOOKS[kind]
		var box := StyleBoxFlat.new()
		box.bg_color = look.fill
		box.set_corner_radius_all(RADIUS)
		if not look.dashed:
			box.border_color = look.edge
			box.set_border_width_all(EDGE_WIDTH)
		face = box
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(style_name, face)
	button.queue_redraw()


## Llamar desde `_draw()` de la zona: dibuja el contorno punteado cuando corresponde.
static func draw_outline(canvas: Control, kind: Kind) -> void:
	if kind == Kind.NONE or not LOOKS[kind].dashed:
		return
	DashedOutline.draw(canvas, Rect2(Vector2.ZERO, canvas.size), LOOKS[kind].edge, EDGE_WIDTH, RADIUS)


## Etiqueta breve de estado bajo o sobre la zona («bien», «Toca aquí»).
static func style_tag(tag: PanelContainer, label: Label, kind: Kind) -> void:
	if kind == Kind.NONE:
		return
	var look: Dictionary = LOOKS[kind]
	var box := StyleBoxFlat.new()
	box.bg_color = look.tag
	box.border_color = look.edge
	box.set_border_width_all(2)
	box.set_corner_radius_all(14)
	box.content_margin_left = 10.0
	box.content_margin_right = 10.0
	box.content_margin_top = 2.0
	box.content_margin_bottom = 4.0
	tag.add_theme_stylebox_override("panel", box)
	label.add_theme_color_override("font_color", look.text)


static func text_color(kind: Kind) -> Color:
	return UiPalette.INK if kind == Kind.NONE else LOOKS[kind].text
