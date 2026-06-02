extends Area2D

# Sleep trigger: when the Player enters the area and presses the configured action, advance the day.
# Usage in Godot:
# - Add an Area2D node named "SleepTrigger" to the main map scene
# - Add a CollisionShape2D child and assign a shape (Rect2/Convex/etc) covering the bed/door area
# - Attach this script to the Area2D
# - Optionally add a Label and set prompt_label_path to show a "Press Space to sleep" prompt
# - Ensure InputMap has action "ui_accept" bound to Space (default) or change sleep_action to your action name

@export var sleep_action: String = "ui_accept" # action to press (default: ui_accept -> Space/Enter)
@export var prompt_label_path: NodePath = NodePath("")

var _player_inside: bool = false

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))
	_show_prompt(false)

func _on_body_entered(body: Node) -> void:
	# Consider CharacterBody2D or node named "Player"
	if body is CharacterBody2D or (body is Node and body.name == "Player"):
		_player_inside = true
		_show_prompt(true)

func _on_body_exited(body: Node) -> void:
	if body is CharacterBody2D or (body is Node and body.name == "Player"):
		_player_inside = false
		_show_prompt(false)

func _process(delta: float) -> void:
	if _player_inside and Input.is_action_just_pressed(sleep_action):
		var gs = get_node_or_null("/root/GameState")
		if gs and gs.has_method("can_sleep"):
			var result = gs.can_sleep()
			if not result.get("allowed", true):
				var msg = result.get("message", "")
				if msg != "":
					var popup = AcceptDialog.new()
					popup.dialog_text = msg
					popup.title = "No puedes dormir aún"
					popup.ok_button_text = "Entendido"
					popup.min_size = Vector2(400, 100)
					add_child(popup)
					popup.popup_centered()
				return
		if typeof(TimeManager) != TYPE_NIL and TimeManager != null and TimeManager.has_method("sleep_and_advance"):
			TimeManager.sleep_and_advance()
		else:
			push_warning("[SleepTrigger] TimeManager not available or missing sleep_and_advance()")
		_player_inside = false
		_show_prompt(false)

func _show_prompt(visible: bool) -> void:
	if prompt_label_path != NodePath(""):
		var node = get_node_or_null(prompt_label_path)
		if node != null and node.has_method("set_visible"):
			node.visible = visible
		elif node != null and node is CanvasItem:
			node.visible = visible
