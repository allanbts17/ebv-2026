class_name LanternSearchExerciseData
extends SceneSearchExerciseData
## «Busca en la oscuridad»: «Encuentra en la escena» a oscuras; solo se ve lo que alumbra la lámpara.

## Radio de la luz, en fracción del ancho de la ilustración.
@export_range(0.08, 0.4) var light_radius: float = 0.17
@export_range(0.5, 1.0) var darkness_opacity: float = 0.93


func get_format_name() -> String:
	return "Busca en la oscuridad"


func is_valid() -> bool:
	return super() and light_radius >= 0.08 and light_radius <= 0.4 \
			and darkness_opacity >= 0.5 and darkness_opacity <= 1.0
