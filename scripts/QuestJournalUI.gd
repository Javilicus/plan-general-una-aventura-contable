extends Control

var quest_id: String = ""
var title_label: Label
var stage_desc: Label
var excuse_label: Label

func _ready() -> void:
	title_label = $Panel/TitleLabel
	stage_desc = $Panel/StageDesc
	excuse_label = $Panel/ExcuseLabel
	excuse_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	if quest_id == "":
		return
	var QuestData = load("res://scripts/QuestData.gd")
	var quest = QuestData.get_quest(quest_id)
	if quest.is_empty():
		return
	title_label.text = quest.get("title", "")
	var qm = get_node_or_null("/root/QuestManager")
	var stage_idx = qm.get_current_stage(quest_id) if qm else 0
	var stage = QuestData.get_stage(quest_id, stage_idx)
	stage_desc.text = stage.get("description", "")
	var full_excuse = quest.get("entry_excuse", {}).get("text", "")
	if not stage.is_empty():
		full_excuse = stage.get("excuse", full_excuse)
	excuse_label.text = full_excuse

func _on_close_pressed() -> void:
	queue_free()

func _on_bg_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == 1:
		queue_free()
