extends Control

var _settings: Node = null
var _slider_labels: Array = []
var _row_nodes: Array = []
var _title_ref: Label = null
var _back_ref: Button = null

const RESOLUTIONS: Array = [
	{"label": "1280 x 720", "w": 1280, "h": 720},
	{"label": "1920 x 1080", "w": 1920, "h": 1080},
	{"label": "2560 x 1440", "w": 2560, "h": 1440},
]

func _ready() -> void:
	_settings = get_node_or_null("/root/SettingsManager")
	if _settings == null:
		push_error("[OptionsPanel] SettingsManager no encontrado")
		return
	_build_ui()
	_apply_layout()
	if get_viewport().is_connected("size_changed", Callable(self, "_on_viewport_resized")):
		get_viewport().disconnect("size_changed", Callable(self, "_on_viewport_resized"))
	get_viewport().connect("size_changed", Callable(self, "_on_viewport_resized"))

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
	var font_size = clamp(int(vp.y * 0.03), 11, 15)
	var title_size = clamp(int(vp.y * 0.05), 16, 24)
	var row_h = clamp(int(vp.y * 0.06), 24, 32)
	var panel_w = clamp(int(vp.x * 0.6), 260, 420)
	var panel_h = clamp(int(vp.y * 0.75), 240, 400)
	var label_w = clamp(int(vp.x * 0.2), 80, 160)

	for n in _row_nodes:
		if not is_instance_valid(n):
			continue
		if n is Label:
			n.add_theme_font_size_override("font_size", font_size)
		if n is Control and n.has_meta("panel"):
			n.custom_minimum_size = Vector2(panel_w, panel_h)
			n.offset_left = -panel_w / 2.0
			n.offset_top = -panel_h / 2.0
			n.offset_right = panel_w / 2.0
			n.offset_bottom = panel_h / 2.0
		if n is Control and n.has_meta("label_w"):
			n.custom_minimum_size = Vector2(label_w, 0)
		if n is Control and n.has_meta("row_h"):
			n.custom_minimum_size = Vector2(0, row_h)

	if _title_ref:
		_title_ref.add_theme_font_size_override("font_size", title_size)

	if _back_ref:
		_back_ref.add_theme_font_size_override("font_size", font_size)
		_back_ref.custom_minimum_size = Vector2(0, row_h)

func _build_ui() -> void:
	var vbox = get_node_or_null("Panel/VBox") as VBoxContainer
	if vbox == null:
		return
	_title_ref = vbox.get_node_or_null("TitleLabel") as Label
	_back_ref = vbox.get_node_or_null("BtnVolver") as Button
	if _back_ref and not _back_ref.is_connected("pressed", Callable(self, "_on_close")):
		_back_ref.pressed.connect(_on_close)

	var sep1 = vbox.get_node_or_null("Sep1")
	if sep1:
		vbox.move_child(sep1, vbox.get_child_count() - 1)

	_add_slider(vbox, "Vol. Maestro", _settings.master_volume, _settings.set_master_volume)
	_add_slider(vbox, "Música", _settings.music_volume, _settings.set_music_volume)
	_add_slider(vbox, "SFX", _settings.sfx_volume, _settings.set_sfx_volume)

	var sep_end = vbox.get_node_or_null("Sep2")
	if sep_end:
		vbox.move_child(sep_end, vbox.get_child_count() - 1)

	_add_checkbox(vbox, "Pantalla Completa", _settings.is_fullscreen(), func(enabled): _settings.set_fullscreen(enabled))
	_add_dropdown(vbox, "Resolución", _get_resolution_index(), func(idx):
		var r = RESOLUTIONS[idx]
		_settings.set_resolution(r.w, r.h)
	)
	_add_dropdown(vbox, "Idioma", _get_language_index(), func(idx):
		_settings.set_language("es" if idx == 0 else "en")
	)

	if _back_ref:
		vbox.move_child(_back_ref, vbox.get_child_count() - 1)

func _make_row(parent: Node, label_text: String) -> HBoxContainer:
	var hbox = HBoxContainer.new()
	hbox.set_meta("row_h", true)
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(hbox)

	var lbl = Label.new()
	lbl.text = label_text
	lbl.set_meta("label_w", true)
	lbl.set_meta("row_h", true)
	lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	hbox.add_child(lbl)
	_row_nodes.append(lbl)
	return hbox

func _add_slider(parent: Node, label: String, val: float, setter: Callable) -> void:
	var hbox = _make_row(parent, label)

	var slider = HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = val
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(slider)

	var val_label = Label.new()
	val_label.text = str(int(val * 100)) + "%"
	val_label.custom_minimum_size = Vector2(30, 0)
	val_label.set_meta("row_h", true)
	_row_nodes.append(val_label)
	hbox.add_child(val_label)

	slider.value_changed.connect(setter)
	slider.value_changed.connect(func(v): val_label.text = str(int(v * 100)) + "%")

func _add_checkbox(parent: Node, label: String, val: bool, setter: Callable) -> void:
	var hbox = _make_row(parent, label)

	var check = CheckBox.new()
	check.button_pressed = val
	check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(check)

	check.toggled.connect(setter)

func _add_dropdown(parent: Node, label: String, default_idx: int, setter: Callable) -> void:
	var hbox = _make_row(parent, label)

	var option = OptionButton.new()
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if label == "Resolución":
		for r in RESOLUTIONS:
			option.add_item(r.label)
	elif label == "Idioma":
		option.add_item("Español")
		option.add_item("English")
	option.select(default_idx)
	option.item_selected.connect(setter)
	hbox.add_child(option)

func _get_resolution_index() -> int:
	for i in range(RESOLUTIONS.size()):
		var r = RESOLUTIONS[i]
		if r.w == _settings.resolution_width and r.h == _settings.resolution_height:
			return i
	return 0

func _get_language_index() -> int:
	return 0 if _settings.language == "es" else 1

func _on_close() -> void:
	queue_free()
