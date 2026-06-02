extends Control

signal minijuego_completado

const NarrativeData = preload("res://scripts/SabadoNarrativeData.gd")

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
	var tm = get_node_or_null("/root/TimeManager")
	var week = tm.week_number() if tm != null else 1
	_event_data = NarrativeData.get_event(week)
	_scenes = _event_data.get("scenes", [])
	if _scenes.is_empty():
		_complete_event()
		return
	_current_scene = 0
	_show_scene(0)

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
		var gs2 = get_node_or_null("/root/GameState")
		if gs2:
			var npc = str(chosen.add_relation.get("npc", ""))
			var delta = int(chosen.add_relation.get("delta", 0))
			if npc != "":
				gs2.set_npc_relation(npc, delta)
	if chosen.has("peligro_points"):
		var gs3 = get_node_or_null("/root/GameState")
		if gs3 and gs3.has_method("add_peligro"):
			gs3.add_peligro(int(chosen.peligro_points))
	if chosen.has("add_npc_arc") and typeof(chosen.add_npc_arc) == TYPE_DICTIONARY:
		var gs4 = get_node_or_null("/root/GameState")
		if gs4 and gs4.has_method("advance_npc_arc"):
			gs4.advance_npc_arc(str(chosen.add_npc_arc.get("npc", "")), int(chosen.add_npc_arc.get("stage", 0)))
	if chosen.has("advance_quest_stage"):
		var qm = get_node_or_null("/root/QuestManager")
		if qm and qm.has_method("advance_stage"):
			var qid = qm.get_active_quest_id()
			if qid != "":
				qm.advance_stage(qid)
	if chosen.has("activate_quest") and str(chosen.activate_quest) != "":
		var qm2 = get_node_or_null("/root/QuestManager")
		if qm2 and qm2.has_method("unlock_quest"):
			qm2.unlock_quest(str(chosen.activate_quest))
	continue_btn.visible = true
	continue_lbl.text = "Continuar →"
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
	var gs = get_node_or_null("/root/GameState")
	var tm = get_node_or_null("/root/TimeManager")
	if gs and tm:
		var week = tm.week_number()
		gs.narrative_flags["week_" + str(week)] = true
		var npc_id = _event_data.get("npc_id", "")
		if npc_id != "" and npc_id != null:
			gs.unlock_npc(npc_id, 0)
		var clue = _event_data.get("clue", "")
		if clue != "":
			gs.clues.append(clue)
		if gs.has_method("_save_global"):
			gs._save_global()
	emit_signal("minijuego_completado")
