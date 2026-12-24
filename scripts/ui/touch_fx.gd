class_name TouchFx
extends RefCounted
## Efectos breves de las pruebas dinámicas: rebote, sacudida, polvo o brillo y texto que sube.
## Son decorativos: nunca deciden el resultado ni reciben toques. Todos terminan solos y se
## detienen si se borra el control que los lleva.

const FONT: Font = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const GOLD := Color("f5b83d")
const DUST := Color("c99a5b")
const GOOD_TEXT := Color("22551f")
const BAD_TEXT := Color("80301d")


static func bounce(control: Control, strength: float = 0.14) -> void:
	control.pivot_offset = control.size / 2.0
	control.scale = Vector2.ONE * (1.0 + strength)
	var tween := control.create_tween()
	tween.tween_property(control, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Sacude con la rotación, para no pelear con quien mueve la posición del control.
static func shake(control: Control) -> void:
	control.pivot_offset = control.size / 2.0
	var tween := control.create_tween()
	for angle: float in [0.07, -0.07, 0.045, -0.03, 0.0]:
		tween.tween_property(control, "rotation", angle, 0.06)


static func burst(layer: Control, at: Vector2, color: Color = GOLD, amount: int = 14) -> void:
	var particles := CPUParticles2D.new()
	particles.position = at
	particles.amount = amount
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.lifetime = 0.55
	particles.direction = Vector2.UP
	particles.spread = 180.0
	particles.gravity = Vector2(0.0, 420.0)
	particles.initial_velocity_min = 90.0
	particles.initial_velocity_max = 240.0
	particles.scale_amount_min = 4.0
	particles.scale_amount_max = 10.0
	particles.color = color
	particles.finished.connect(particles.queue_free)
	layer.add_child(particles)
	particles.emitting = true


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
