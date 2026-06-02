extends Control

var _confirm_new_game: bool = false
var _buttons: Array = []
var _title_label: Label = null
var _subtitle_label: Label = null

func _ready() -> void:
	_find_ui()
	_apply_layout()
	if get_viewport().is_connected("size_changed", Callable(self, "_on_viewport_resized")):
		get_viewport().disconnect("size_changed", Callable(self, "_on_viewport_resized"))
	get_viewport().connect("size_changed", Callable(self, "_on_viewport_resized"))

func _find_ui() -> void:
	_title_label = get_node_or_null("Center/TitleLabel") as Label
	_subtitle_label = get_node_or_null("Center/SubtitleLabel") as Label
	_buttons.clear()
	for name in ["BtnContinuar", "BtnNuevaPartida", "BtnOpciones", "BtnSalir"]:
		var btn = get_node_or_null("Center/" + name) as Button
		if btn:
			_buttons.append(btn)
	connect_signals()

func connect_signals() -> void:
	var sm = get_node_or_null("/root/SaveManager")
	var has_save = sm and sm.has_method("has_save") and sm.has_save()
	for name in ["BtnContinuar", "BtnNuevaPartida", "BtnOpciones", "BtnSalir"]:
		var btn = get_node_or_null("Center/" + name) as Button
		if not btn:
			continue
		if name == "BtnContinuar":
			btn.disabled = not has_save
			if not btn.is_connected("pressed", Callable(self, "_on_continue")):
				btn.pressed.connect(_on_continue)
		elif name == "BtnNuevaPartida":
			if not btn.is_connected("pressed", Callable(self, "_on_new_game")):
				btn.pressed.connect(_on_new_game)
		elif name == "BtnOpciones":
			if not btn.is_connected("pressed", Callable(self, "_on_options")):
				btn.pressed.connect(_on_options)
		elif name == "BtnSalir":
			if not btn.is_connected("pressed", Callable(self, "_on_quit")):
				btn.pressed.connect(_on_quit)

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
	var title_font = clamp(int(vp.y * 0.06), 18, 28)
	var sub_font = clamp(int(vp.y * 0.025), 10, 14)
	var btn_w = clamp(int(vp.x * 0.35), 140, 240)
	var btn_h = clamp(int(vp.y * 0.08), 28, 40)
	var btn_font = clamp(int(vp.y * 0.025), 10, 13)

	if _title_label:
		_title_label.add_theme_font_size_override("font_size", title_font)
	if _subtitle_label:
		_subtitle_label.add_theme_font_size_override("font_size", sub_font)

	for btn in _buttons:
		if is_instance_valid(btn):
			btn.custom_minimum_size = Vector2(btn_w, btn_h)
			btn.add_theme_font_size_override("font_size", btn_font)

func _on_continue() -> void:
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("start_game"):
		sm.start_game()

func _on_new_game() -> void:
	if not _confirm_new_game:
		_confirm_new_game = true
		var confirm = AcceptDialog.new()
		confirm.dialog_text = "¿Empezar nueva partida? Se borrará el progreso actual."
		confirm.confirmed.connect(_do_new_game)
		add_child(confirm)
		confirm.popup_centered()
	else:
		_do_new_game()

func _do_new_game() -> void:
	_confirm_new_game = false
	var sm = get_node_or_null("/root/SaveManager")
	if sm and sm.has_method("delete_save"):
		sm.delete_save()
	var gs = get_node_or_null("/root/GameState")
	if gs and gs.has_method("reset_to_defaults"):
		gs.reset_to_defaults()
	var scm = get_node_or_null("/root/SceneManager")
	if scm and scm.has_method("start_game"):
		scm.start_game()

func _on_options() -> void:
	var options = preload("res://scenes/Menu/OptionsPanel.tscn")
	if options:
		var inst = options.instantiate()
		add_child(inst)

func _on_quit() -> void:
	get_tree().quit()
