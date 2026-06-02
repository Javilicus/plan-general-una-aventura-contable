extends Control

signal minijuego_completado

const DailyEventData = preload("res://scripts/DailyEventData.gd")

@export var label_bg_texture: Texture2D
@export var label_bg_left: Texture2D
@export var label_bg_center: Texture2D
@export var label_bg_right: Texture2D

@export var tex_btn_bg_normal: Texture2D
@export var tex_btn_bg_hover: Texture2D
@export var tex_btn_bg_pressed: Texture2D
@export var tex_btn_bg_normal_left: Texture2D
@export var tex_btn_bg_normal_center: Texture2D
@export var tex_btn_bg_normal_right: Texture2D
@export var tex_btn_bg_hover_left: Texture2D
@export var tex_btn_bg_hover_center: Texture2D
@export var tex_btn_bg_hover_right: Texture2D
@export var tex_btn_bg_pressed_left: Texture2D
@export var tex_btn_bg_pressed_center: Texture2D
@export var tex_btn_bg_pressed_right: Texture2D

@export var panel_bg_texture: Texture2D
@export var panel_bg_left: Texture2D
@export var panel_bg_center: Texture2D
@export var panel_bg_right: Texture2D

var _event_data: Dictionary = {}
var _current_scene: int = 0
var _scenes: Array = []
var _is_completing: bool = false
var _showing_result: bool = false
var _choice_buttons: Array = []

@onready var speaker_name: Label = $DialoguePanel/SpeakerName
@onready var dialogue_text: Label = $DialoguePanel/DialogueText
@onready var portrait: TextureRect = $DialoguePanel/PortraitBox
@onready var continue_btn: TextureButton = $DialoguePanel/ContinueBtn
@onready var continue_lbl: Label = $DialoguePanel/ContinueBtn/Lbl_Continuar
@onready var choices_container: VBoxContainer = $DialoguePanel/ChoicesContainer
@onready var back_btn: TextureButton = $DialoguePanel/BackBtn

func _ready() -> void:
	_apply_ui_styles()
	var tm = get_node_or_null("/root/TimeManager")
	var week = tm.week_number() if tm != null else 1
	var day = tm.day_of_week() if tm != null else 0
	_event_data = DailyEventData.get_event(week, day)
	_scenes = DailyEventData.get_event_scenes(week, day)
	if _scenes.is_empty():
		_complete_event()
		return
	if _event_data.get("visit_type", "") == "physical":
		var framing_text = _event_data.get("framing_entry", "")
		if framing_text != "":
			_scenes.insert(0, {"speaker": "", "text": framing_text})
		for i in range(_scenes.size()):
			if _scenes[i].has("text"):
				var t = _scenes[i]["text"]
				t = t.replace("Suena el teléfono. — ", "")
				t = t.replace("Suena el teléfono. ", "")
				t = t.replace("Suena el teléfono de nuevo. — ", "")
				t = t.replace("Suena el teléfono de nuevo. ", "")
				t = t.replace("Vuelve a sonar el teléfono. — ", "")
				t = t.replace("Vuelve a sonar el teléfono. ", "")
				t = t.replace("El teléfono vuelve a sonar. — ", "")
				t = t.replace("El teléfono vuelve a sonar. ", "")
				_scenes[i]["text"] = t
	_current_scene = 0
	_show_scene(0)

func _apply_ui_styles() -> void:
	var panel = $DialoguePanel
	if panel_bg_left and panel_bg_center and panel_bg_right and panel:
		var sb = StyleBoxTexture.new()
		sb.texture = _combine_strip(panel_bg_left, panel_bg_center, panel_bg_right)
		sb.texture_margin_left = panel_bg_left.get_width()
		sb.texture_margin_right = panel_bg_right.get_width()
		sb.set_content_margin_all(4)
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		panel.add_theme_stylebox_override("panel", sb)
	elif panel_bg_texture and panel:
		var sb = StyleBoxTexture.new()
		sb.texture = panel_bg_texture
		sb.set_content_margin_all(4)
		panel.add_theme_stylebox_override("panel", sb)
	for child in [speaker_name, dialogue_text]:
		if not child:
			continue
		if label_bg_left and label_bg_center and label_bg_right:
			var sb = StyleBoxTexture.new()
			sb.texture = _combine_strip(label_bg_left, label_bg_center, label_bg_right)
			sb.texture_margin_left = label_bg_left.get_width()
			sb.texture_margin_right = label_bg_right.get_width()
			sb.set_content_margin_all(4)
			sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
			child.add_theme_stylebox_override("normal", sb)
		elif label_bg_texture:
			var sb = StyleBoxTexture.new()
			sb.texture = label_bg_texture
			sb.set_content_margin_all(4)
			child.add_theme_stylebox_override("normal", sb)
	for btn in [continue_btn, back_btn]:
		if not btn:
			continue
		var states = ["normal", "hover", "pressed"]
		var has_three = false
		for s in states:
			var l = get("tex_btn_bg_" + s + "_left") if "tex_btn_bg_" + s + "_left" in self else null
			var c = get("tex_btn_bg_" + s + "_center") if "tex_btn_bg_" + s + "_center" in self else null
			var r = get("tex_btn_bg_" + s + "_right") if "tex_btn_bg_" + s + "_right" in self else null
			if l and c and r:
				has_three = true
				var strip = _combine_strip(l, c, r)
				var npr = NinePatchRect.new()
				npr.name = "_NPR_" + s
				npr.texture = strip
				npr.patch_margin_left = l.get_width()
				npr.patch_margin_right = r.get_width()
				npr.stretch_mode = 1
				npr.mouse_filter = 1
				npr.visible = (s == "normal")
				btn.add_child(npr)
			else:
				var t = get("tex_btn_bg_" + s)
				if t:
					btn.set("texture_" + s, t)
		if has_three:
			btn.texture_normal = null
			btn.texture_hover = null
			btn.texture_pressed = null
			btn.mouse_entered.connect(_on_tex_hover.bind(btn))
			btn.mouse_exited.connect(_on_tex_normal.bind(btn))
			btn.button_down.connect(_on_tex_down.bind(btn))
			btn.button_up.connect(_on_tex_normal.bind(btn))

func _combine_strip(a: Texture2D, b: Texture2D, c: Texture2D) -> Texture2D:
	var w = a.get_width() + b.get_width() + c.get_width()
	var h = max(max(a.get_height(), b.get_height()), c.get_height())
	var img = Image.new()
	img.create(w, h, false, Image.FORMAT_RGBA8)
	img.blit_rect(a.get_image(), Rect2i(0, 0, a.get_width(), a.get_height()), Vector2i(0, 0))
	img.blit_rect(b.get_image(), Rect2i(0, 0, b.get_width(), b.get_height()), Vector2i(a.get_width(), 0))
	img.blit_rect(c.get_image(), Rect2i(0, 0, c.get_width(), c.get_height()), Vector2i(a.get_width() + b.get_width(), 0))
	return ImageTexture.create_from_image(img)

func _set_npr(btn: TextureButton, state: String) -> void:
	for child in btn.get_children():
		if child is NinePatchRect and child.name.begins_with("_NPR_"):
			child.visible = child.name == "_NPR_" + state

func _on_tex_normal(btn: TextureButton) -> void:
	_set_npr(btn, "normal")

func _on_tex_hover(btn: TextureButton) -> void:
	_set_npr(btn, "hover")

func _on_tex_down(btn: TextureButton) -> void:
	_set_npr(btn, "pressed")

func _show_scene(index: int) -> void:
	_clear_choices()
	_showing_result = false
	if index >= _scenes.size():
		_complete_event()
		return
	var scene = _scenes[index]
	var is_last = (index == _scenes.size() - 1)
	if scene.has("choices") and not scene.choices.is_empty():
		_show_choices(scene)
	else:
		_show_dialogue(scene, is_last)
	if back_btn:
		back_btn.visible = (index > 0)

func _show_dialogue(scene: Dictionary, is_last: bool) -> void:
	continue_btn.visible = true
	choices_container.visible = false
	speaker_name.text = scene.get("speaker", "")
	dialogue_text.text = scene.get("text", "")
	continue_lbl.text = "Finalizar →" if is_last else "Continuar →"

func _show_choices(scene: Dictionary) -> void:
	continue_btn.visible = false
	choices_container.visible = true
	dialogue_text.text = scene.get("text", "")
	speaker_name.text = ""
	var options = scene.choices
	for i in range(options.size()):
		var opt = options[i]
		var btn = TextureButton.new()
		btn.custom_minimum_size = Vector2(200, 44)
		var lbl = Label.new()
		lbl.text = opt.get("text", "")
		lbl.horizontal_alignment = 1
		lbl.vertical_alignment = 1
		lbl.add_theme_font_size_override("font_size", 14)
		btn.add_child(lbl)
		choices_container.add_child(btn)
		_choice_buttons.append(btn)
		var idx = i
		btn.pressed.connect(_on_choice_pressed.bind(idx))

func _on_choice_pressed(choice_index: int) -> void:
	var scene = _scenes[_current_scene]
	var chosen = scene.choices[choice_index]
	_clear_choices()
	dialogue_text.text = chosen.get("result", "")
	speaker_name.text = chosen.get("speaker", "")
	if chosen.has("add_clue") and chosen.add_clue != "":
		var gs = get_node_or_null("/root/GameState")
		if gs:
			gs.add_evidence(chosen.add_clue)
			var clue_text = chosen.get("add_clue_text", "")
			if clue_text != "":
				gs.clues.append(clue_text)
	if chosen.has("add_relation") and typeof(chosen.add_relation) == TYPE_DICTIONARY:
		var gs = get_node_or_null("/root/GameState")
		if gs:
			var npc = str(chosen.add_relation.get("npc", ""))
			var delta = int(chosen.add_relation.get("delta", 0))
			if npc != "":
				gs.set_npc_relation(npc, delta)
	if chosen.has("peligro_points"):
		var gs2 = get_node_or_null("/root/GameState")
		if gs2 and gs2.has_method("add_peligro"):
			gs2.add_peligro(int(chosen.peligro_points))
	var is_last = (_current_scene == _scenes.size() - 1)
	continue_btn.visible = true
	continue_lbl.text = "Finalizar →" if is_last else "Continuar →"
	_showing_result = true
	if back_btn:
		back_btn.visible = false

func _on_back_pressed() -> void:
	if _is_completing or _current_scene <= 0:
		return
	_current_scene -= 1
	_show_scene(_current_scene)

func _clear_choices() -> void:
	for btn in _choice_buttons:
		if is_instance_valid(btn):
			btn.queue_free()
	_choice_buttons.clear()
	choices_container.visible = false

func _on_continue_pressed() -> void:
	if _is_completing:
		return
	if _showing_result:
		_showing_result = false
		_current_scene += 1
		_show_scene(_current_scene)
		return
	_current_scene += 1
	if _current_scene >= _scenes.size():
		_complete_event()
	else:
		_show_scene(_current_scene)

func _complete_event() -> void:
	if _is_completing:
		return
	_is_completing = true
	var tm = get_node_or_null("/root/TimeManager")
	var gs = get_node_or_null("/root/GameState")
	if tm and gs:
		var week = tm.week_number()
		var day = tm.day_of_week()
		gs.mark_daily_event_fired(week, day)
	emit_signal("minijuego_completado")
