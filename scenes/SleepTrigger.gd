extends Area2D

@export var sleep_action: String = "ui_accept" # action to press (default: ui_accept -> Space/Enter)
@export var prompt_label_path: NodePath = NodePath("")

var _player_inside: bool = false

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))
	_show_prompt(false)

func _on_body_entered(body: Node) -> void:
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
			if not result.allowed:
				_show_blocked_popup(result.get("message", ""))
				return
		# Call TimeManager (autoload) to advance the day
		if typeof(TimeManager) != TYPE_NIL and TimeManager != null and TimeManager.has_method("sleep_and_advance"):
			TimeManager.sleep_and_advance()
		else:
			push_warning("[SleepTrigger] TimeManager not available or missing sleep_and_advance()")
		# Prevent immediate retrigger until player exits and re-enters
		_player_inside = false
		_show_prompt(false)

func _show_blocked_popup(message: String) -> void:
	var root = get_tree().get_root()
	if root.get_node_or_null("SleepBlockedPopup") != null:
		return
	var layer := CanvasLayer.new()
	layer.name = "SleepBlockedPopup"
	var panel := Panel.new()
	panel.anchor_left = 0.25
	panel.anchor_right = 0.75
	panel.anchor_top = 0.35
	panel.anchor_bottom = 0.5
	panel.modulate = Color(1, 1, 1, 0)
	var lbl := Label.new()
	lbl.name = "BlockedLabel"
	lbl.text = message
	lbl.horizontal_alignment = 1
	lbl.vertical_alignment = 1
	lbl.autowrap_mode = 2
	lbl.anchor_left = 0.0
	lbl.anchor_right = 1.0
	lbl.anchor_top = 0.0
	lbl.anchor_bottom = 1.0
	panel.add_child(lbl)
	layer.add_child(panel)
	root.add_child(layer)
	var tw = panel.create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.15)
	await get_tree().create_timer(2.0).timeout
	if not is_instance_valid(layer):
		return
	var tw_out = panel.create_tween()
	tw_out.tween_property(panel, "modulate:a", 0.0, 0.3)
	await tw_out.finished
	if is_instance_valid(layer):
		layer.queue_free()

func _show_prompt(visible: bool) -> void:
	if prompt_label_path != NodePath(""):
		var node = get_node_or_null(prompt_label_path)
		if node != null:
			if node is CanvasItem:
				node.visible = visible
			elif node.has_method("set_visible"):
				node.call("set_visible", visible)
