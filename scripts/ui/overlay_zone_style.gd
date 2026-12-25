class_name OverlayZoneStyle
extends RefCounted
## Aspecto de los lugares de «Arma la escena» sobre la ilustración: acierto con borde verde, error con
## borde coral y ayuda con contorno azul punteado. El relleno es translúcido para que la ilustración se
## siga viendo.

enum Kind { NONE, CORRECT, WRONG, HINT }

const LOOKS := {
	Kind.CORRECT: {"fill": Color(0.882, 0.953, 0.831, 0.18), "edge": Color("397d32"), "dashed": false},
	Kind.WRONG: {"fill": Color(1.0, 0.882, 0.835, 0.27), "edge": UiPalette.CARDS.wrong.edge, "dashed": false},
	Kind.HINT: {"fill": Color(0.851, 0.953, 1.0, 0.22), "edge": UiPalette.FOCUS, "dashed": true},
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
