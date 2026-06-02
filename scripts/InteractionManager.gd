extends Node

var current_interactable: Node = null

func _ready() -> void:
	set_process_input(true)
	name = "InteractionManager"
	print("[InteractionManager] listo en:", get_path())

func set_current(node: Node) -> void:
	current_interactable = node
	print("[InteractionManager] current set to:", node)

func clear_current(node: Node) -> void:
	if current_interactable == node:
		current_interactable = null
		print("[InteractionManager] cleared current")

func _input(_event) -> void:
	# Do not process interactions while a minijuego is active
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_active") and gs.minigame_active:
		# skip processing to avoid consuming input meant for minijuego
		return
	# Use global Input check to be robust across input event types
	if Input.is_action_just_pressed("ui_accept"):
		if current_interactable != null and current_interactable.has_method("interact"):
			current_interactable.interact()
			print("[InteractionManager] invoked interact on:", current_interactable)
