extends Button
## «Saltar» del modo debug: da por resuelto el ejercicio y pasa al siguiente. Va dentro de una
## `PointSession`; en PC también responde a la tecla N.


func _ready() -> void:
	var session := get_parent() as PointSession
	pressed.connect(func() -> void: session.get_round().completed.emit(false))
