extends Control

signal closed()

var _buttons: Array = []
var _title_label: Label = null

func _ready() -> void:
	_find_ui()
	_apply_layout()
	if get_viewport().is_connected("size_changed", Callable(self, "_on_viewport_resized")):
		get_viewport().disconnect("size_changed", Callable(self, "_on_viewport_resized"))
	get_viewport().connect("size_changed", Callable(self, "_on_viewport_resized"))

func _find_ui() -> void:
	_title_label = get_node_or_null("Panel/VBox/TitleLabel") as Label
	_buttons.clear()
	for name in ["BtnContinuar", "BtnGuardar", "BtnOpciones", "BtnVolverMenu"]:
		var btn = get_node_or_null("Panel/VBox/" + name) as Button
		if btn:
			_buttons.append(btn)
	connect_signals()

func connect_signals() -> void:
	var btn = get_node_or_null("Panel/VBox/BtnContinuar")
	if btn and not btn.is_connected("pressed", Callable(self, "_on_continue")):
		btn.pressed.connect(_on_continue)
	btn = get_node_or_null("Panel/VBox/BtnGuardar")
	if btn and not btn.is_connected("pressed", Callable(self, "_on_save")):
		btn.pressed.connect(_on_save)
	btn = get_node_or_null("Panel/VBox/BtnOpciones")
	if btn and not btn.is_connected("pressed", Callable(self, "_on_options")):
		btn.pressed.connect(_on_options)
	btn = get_node_or_null("Panel/VBox/BtnVolverMenu")
	if btn and not btn.is_connected("pressed", Callable(self, "_on_quit_to_menu")):
		btn.pressed.connect(_on_quit_to_menu)

func _on_viewport_resized() -> void:
	_apply_layout()

func _get_vp() -> Vector2:
	var vp = get_viewport().get_visible_rect().size
	if vp.x <= 0 or vp.y <= 0:
		vp = Vector2(
			ProjectSettings.get_setting("display/window/size/viewport_width", 640),
			ProjectSettings.get_setting("display/window/size/viewport_height", 360)
		)
	return vp

func _apply_layout() -> void:
	var vp = _get_vp()
	var title_font = clamp(int(vp.y * 0.05), 14, 22)
	var btn_font = clamp(int(vp.y * 0.025), 10, 13)
	var btn_w = clamp(int(vp.x * 0.3), 130, 200)
	var btn_h = clamp(int(vp.y * 0.08), 28, 40)
	var panel_w = clamp(int(vp.x * 0.4), 180, 300)
	var panel_h = clamp(int(vp.y * 0.6), 200, 320)

	if _title_label:
		_title_label.add_theme_font_size_override("font_size", title_font)

	for btn in _buttons:
		if is_instance_valid(btn):
			btn.custom_minimum_size = Vector2(btn_w, btn_h)
			btn.add_theme_font_size_override("font_size", btn_font)

	var panel = get_node_or_null("Panel")
	if panel:
		panel.custom_minimum_size = Vector2(panel_w, panel_h)
		panel.offset_left = -panel_w / 2.0
		panel.offset_top = -panel_h / 2.0
		panel.offset_right = panel_w / 2.0
		panel.offset_bottom = panel_h / 2.0

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo:
		_on_continue()

func _on_continue() -> void:
	emit_signal("closed")
	queue_free()

func _on_save() -> void:
	var sm = get_node_or_null("/root/SaveManager")
	if sm and sm.has_method("save_game"):
		sm.save_game()
	emit_signal("closed")
	queue_free()

func _on_options() -> void:
	var options = preload("res://scenes/Menu/OptionsPanel.tscn")
	if options:
		var inst = options.instantiate()
		add_child(inst)

func _on_quit_to_menu() -> void:
	emit_signal("closed")
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("return_to_menu"):
		sm.return_to_menu()
	queue_free()
