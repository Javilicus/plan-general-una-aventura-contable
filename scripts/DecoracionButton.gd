extends CanvasLayer

var deco_inst: Node = null
var deco_btn: Button

func _ready():
	deco_btn = get_node_or_null("DecoBtn") as Button
	if not deco_btn:
		deco_btn = Button.new()
		deco_btn.name = "DecoBtn"
		deco_btn.text = "Decorar"
		deco_btn.custom_minimum_size = Vector2(130, 36)
		deco_btn.position = Vector2(10, 60)
		add_child(deco_btn)
	if not deco_btn.is_connected("pressed", Callable(self, "_on_deco_btn_pressed")):
		deco_btn.pressed.connect(_on_deco_btn_pressed)

func _on_deco_btn_pressed():
	if deco_inst and is_instance_valid(deco_inst):
		return
	var deco_mode = load("res://scenes/DecorationModeUI.tscn")
	if deco_mode == null:
		return
	deco_inst = deco_mode.instantiate()
	deco_inst.decoracion_container = _find_decoracion_container()
	var container_id = "main"
	if deco_inst.decoracion_container and deco_inst.decoracion_container.get_parent():
		container_id = deco_inst.decoracion_container.get_parent().name
	deco_inst.INTERIOR_ID = container_id.to_lower()
	if not deco_inst.is_connected("mode_closed", Callable(self, "_on_decoration_closed")):
		deco_inst.connect("mode_closed", Callable(self, "_on_decoration_closed"))
	var cl = CanvasLayer.new()
	cl.name = "DecoCanvasLayer"
	cl.layer = 129
	cl.follow_viewport_enabled = false
	var scene_root = get_tree().current_scene
	if scene_root:
		scene_root.add_child(cl)
		cl.add_child(deco_inst)

func _on_decoration_closed():
	if deco_inst and is_instance_valid(deco_inst):
		var parent = deco_inst.get_parent()
		deco_inst.queue_free()
		deco_inst = null
		if parent and parent.name == "DecoCanvasLayer":
			parent.queue_free()

func _find_decoracion_container():
	var root = get_tree().current_scene
	if root == null:
		return null
	var stack = [root]
	while stack.size() > 0:
		var n = stack.pop_back()
		if n.name == "Decoracion":
			return n
		for child in n.get_children():
			stack.append(child)
	return null
