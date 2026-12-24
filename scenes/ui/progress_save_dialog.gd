class_name ProgressSaveDialog
extends RefCounted
## Aviso común para un avance que todavía no se ha guardado.

static func open(dialog: InfoDialog, retry: Callable, cancel_text: String,
		cancel: Callable = Callable(), detail: String = "") -> void:
	var message := "No pudimos guardar tu avance. Puedes intentarlo de nuevo sin perder lo que ya guardaste."
	if not detail.is_empty():
		message += " " + detail
	dialog.open_choices("No se pudo guardar", message, [
		InfoDialog.Choice.new("Reintentar", FooterAction.Look.GOLD, retry),
		InfoDialog.Choice.new(cancel_text, FooterAction.Look.NEUTRAL, cancel),
	])
