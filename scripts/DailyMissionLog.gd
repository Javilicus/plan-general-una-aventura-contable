extends Control

const QuestData = preload("res://scripts/QuestData.gd")
const DailyMissionData = preload("res://scripts/DailyMissionData.gd")

var _close_callback: Callable = Callable()
var _content: VBoxContainer

func _ready():
	_build_ui()
	var tm = get_node_or_null("/root/TimeManager")
	var week = tm.week_number() if tm else 1
	var title = find_child("TitleLabel", true, false)
	if title and title is Label:
		title.text = "Semana " + str(week) + " — Misiones"
	_fill_content()

func _build_ui():
	var bg = ColorRect.new()
	bg.name = "Background"
	bg.anchor_left = 0.0
	bg.anchor_top = 0.0
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	bg.color = Color(0, 0, 0, 0.5)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.connect("gui_input", _on_bg_gui_input)
	add_child(bg)

	var panel = Panel.new()
	panel.name = "Panel"
	panel.anchor_left = 0.0
	panel.anchor_top = 0.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 40.0
	panel.offset_top = 20.0
	panel.offset_right = -40.0
	panel.offset_bottom = -20.0
	add_child(panel)

	var title_lbl = Label.new()
	title_lbl.name = "TitleLabel"
	title_lbl.anchor_left = 0.0
	title_lbl.anchor_top = 0.0
	title_lbl.anchor_right = 1.0
	title_lbl.offset_left = 16.0
	title_lbl.offset_top = 8.0
	title_lbl.offset_right = -80.0
	title_lbl.offset_bottom = 32.0
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 16)
	panel.add_child(title_lbl)

	var close_btn = TextureButton.new()
	close_btn.name = "CloseBtn"
	close_btn.anchor_right = 1.0
	close_btn.anchor_top = 0.0
	close_btn.offset_left = -40.0
	close_btn.offset_right = 0.0
	close_btn.offset_top = 4.0
	close_btn.offset_bottom = 36.0
	close_btn.custom_minimum_size = Vector2(40, 32)
	close_btn.pressed.connect(_close)
	panel.add_child(close_btn)

	var close_lbl = Label.new()
	close_lbl.name = "Lbl_Cerrar"
	close_lbl.anchor_left = 0.0
	close_lbl.anchor_top = 0.0
	close_lbl.anchor_right = 1.0
	close_lbl.anchor_bottom = 1.0
	close_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	close_lbl.text = "X"
	close_lbl.add_theme_font_size_override("font_size", 16)
	close_btn.add_child(close_lbl)

	var scroll = ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.anchor_left = 0.0
	scroll.anchor_top = 0.0
	scroll.anchor_right = 1.0
	scroll.anchor_bottom = 1.0
	scroll.offset_left = 16.0
	scroll.offset_top = 40.0
	scroll.offset_right = -16.0
	scroll.offset_bottom = -16.0
	panel.add_child(scroll)

	_content = VBoxContainer.new()
	_content.name = "Content"
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(_content)

func _fill_content():
	if not _content:
		return

	var qm = get_node_or_null("/root/QuestManager")
	var gs = get_node_or_null("/root/GameState")
	var tm = get_node_or_null("/root/TimeManager")
	var week = tm.week_number() if tm else 1

	var qid = qm.get_active_quest_id() if qm else ""
	if qid != "":
		var qdata = QuestData.get_quest(qid)
		if not qdata.is_empty():
			_add_section_title(_content, "📋 " + qdata.get("title", ""), Color(0, 0.7, 1))
			var stages = qdata.get("stages", [])
			var current_stage = qm.get_current_stage(qid) if qm.has_method("get_current_stage") else 0
			for i in range(stages.size()):
				var desc = stages[i].get("description", "")
				if i < current_stage:
					_add_entry(_content, "✅", desc, Color(0.5, 0.5, 0.5), true)
				elif i == current_stage:
					_add_entry(_content, "🟢", desc, Color(0.3, 0.8, 0.3), false)
				else:
					_add_entry(_content, "⬜", desc, Color(0.4, 0.4, 0.4), false)
			_add_separator(_content)

	_add_section_title(_content, "── Misiones diarias ──", Color(1, 1, 1))
	var gs2 = get_node_or_null("/root/GameState")
	for day in range(7):
		var title = DailyMissionData.get_title(week, day)
		if title == "":
			continue
		var state = DailyMissionData.get_mission_state(gs2, week, day)
		if state == "hidden":
			continue
		var day_name = DailyMissionData.get_day_name(day)
		var icon = "✅" if state == "completed" else "🟢"
		var color = Color(0.5, 0.5, 0.5) if state == "completed" else Color(0.3, 0.8, 0.3)
		var striked = (state == "completed")
		_add_entry(_content, icon, day_name + " — " + title, color, striked)

func _add_section_title(parent: Node, text: String, color: Color):
	var lbl = Label.new()
	lbl.text = text
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(lbl)

func _add_entry(parent: Node, icon: String, text: String, color: Color, strikethrough: bool):
	var hb = HBoxContainer.new()
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var icon_lbl = Label.new()
	icon_lbl.text = icon
	icon_lbl.custom_minimum_size = Vector2(28, 0)
	hb.add_child(icon_lbl)
	var rtl = RichTextLabel.new()
	rtl.bbcode_enabled = true
	rtl.fit_content = true
	rtl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hex = "#%02x%02x%02x" % [int(color.r * 255), int(color.g * 255), int(color.b * 255)]
	if strikethrough:
		rtl.text = "[color=" + hex + "][s]" + text + "[/s][/color]"
	else:
		rtl.text = "[color=" + hex + "]" + text + "[/color]"
	rtl.add_theme_font_size_override("normal_font_size", 14)
	hb.add_child(rtl)
	parent.add_child(hb)

func _add_separator(parent: Node):
	var sep = HSeparator.new()
	sep.custom_minimum_size = Vector2(0, 4)
	parent.add_child(sep)

func _on_bg_gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_close()

func _close():
	if _close_callback.is_valid():
		_close_callback.call()
	queue_free()
