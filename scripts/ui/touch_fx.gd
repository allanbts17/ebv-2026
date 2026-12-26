class_name TouchFx
extends RefCounted
## Efectos breves de las pruebas dinámicas: rebote, sacudida, polvo o brillo y texto que sube.
## Los tres primeros son los de `JuiceFx`. Son decorativos: nunca deciden el resultado ni reciben toques. Todos terminan solos y se
## detienen si se borra el control que los lleva.

const FONT: Font = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const GOLD := Color("f5b83d")
const DUST := Color("c99a5b")
const GOOD_TEXT := Color("22551f")
const BAD_TEXT := Color("80301d")


static func bounce(control: Control, strength: float = 0.14) -> void:
	JuiceFx.bounce(control, strength)


static func shake(control: Control) -> void:
	JuiceFx.shake(control)


static func burst(layer: Control, at: Vector2, color: Color = GOLD, amount: int = 14) -> void:
	JuiceFx.burst(layer, at, color, amount, JuiceFx.Shape.CIRCLE if color == DUST else JuiceFx.Shape.STAR)


static func float_text(layer: Control, at: Vector2, text: String, is_good: bool) -> void:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 38)
	label.add_theme_color_override("font_color", GOOD_TEXT if is_good else BAD_TEXT)
	label.add_theme_color_override("font_outline_color", UiPalette.WHITE)
	label.add_theme_constant_override("outline_size", 12)
	layer.add_child(label)
	label.size = label.get_combined_minimum_size()
	var max_x := maxf(layer.size.x - label.size.x, 0.0)
	label.position = Vector2(clampf(at.x - label.size.x / 2.0, 0.0, max_x), maxf(at.y - label.size.y, 60.0))
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 54.0, 0.9).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.35).set_delay(0.55)
	tween.tween_callback(label.queue_free)
