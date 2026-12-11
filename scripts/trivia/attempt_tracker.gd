class_name AttemptTracker
extends RefCounted
## Cuenta los intentos fallidos de un ejercicio y decide cuándo se ofrece «Ver ayuda».

const FAILURES_BEFORE_HELP := 2

var failures: int = 0


func register_failure() -> void:
	failures += 1


func is_help_available() -> bool:
	return failures >= FAILURES_BEFORE_HELP


func reset() -> void:
	failures = 0
