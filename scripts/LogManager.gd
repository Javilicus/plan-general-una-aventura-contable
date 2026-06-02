extends Node

@export var enabled := true

func _ready() -> void:
	if enabled:
		print("[LogManager] ready")

func log_info(msg: String) -> void:
	if enabled:
		print("[INFO] " + str(msg))

func log_error(msg: String) -> void:
	if enabled:
		push_error("[ERROR] " + str(msg))

func log_debug(msg: String) -> void:
	if enabled:
		print("[DEBUG] " + str(msg))
