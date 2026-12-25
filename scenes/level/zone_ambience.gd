class_name ZoneAmbience
extends CPUParticles2D
## Partículas suaves de cada zona sobre su ilustración: hojas en el campamento, destellos en el agua,
## arena en la cumbre, brillos en el oasis y motas de luz que suben en el santuario.

const LOOKS: Dictionary[int, Dictionary] = {
	1: {"shape": JuiceFx.Shape.CONFETTI, "color": Color("a9b95a"), "direction": Vector2(0.4, 1.0), "speed": 34.0, "scale": 0.4, "spin": 60.0},
	2: {"shape": JuiceFx.Shape.STAR, "color": Color("e2fbff"), "direction": Vector2(0.2, -1.0), "speed": 10.0, "scale": 0.55, "spin": 0.0},
	3: {"shape": JuiceFx.Shape.CIRCLE, "color": Color("f3d9a4"), "direction": Vector2(1.0, 0.25), "speed": 48.0, "scale": 0.28, "spin": 0.0},
	4: {"shape": JuiceFx.Shape.STAR, "color": Color("ffe08a"), "direction": Vector2(0.3, -0.4), "speed": 14.0, "scale": 0.5, "spin": 20.0},
	5: {"shape": JuiceFx.Shape.CIRCLE, "color": Color("fff0b0"), "direction": Vector2.UP, "speed": 26.0, "scale": 0.32, "spin": 0.0},
}
const AMOUNT := 16
const LIFETIME := 6.0
const OPACITY := 0.75


func _init(zone_number: int) -> void:
	name = "Ambience"
	var look: Dictionary = LOOKS.get(zone_number, LOOKS[4])
	texture = JuiceFx.get_texture(look.shape)
	amount = AMOUNT
	lifetime = LIFETIME
	preprocess = LIFETIME
	emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	direction = look.direction
	spread = 20.0
	gravity = Vector2.ZERO
	initial_velocity_min = look.speed * 0.5
	initial_velocity_max = look.speed
	angle_max = 180.0 if look.spin > 0.0 else 0.0
	angular_velocity_min = -look.spin
	angular_velocity_max = look.spin
	scale_amount_min = look.scale * 0.5
	scale_amount_max = look.scale
	color = Color(look.color, OPACITY)
	# Aparecen y se apagan poco a poco, sin parpadear.
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.35, 0.65, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	color_ramp = fade


## Reparte las partículas por la ilustración visible.
func cover(area: Rect2) -> void:
	position = area.get_center()
	emission_rect_extents = area.size / 2.0
