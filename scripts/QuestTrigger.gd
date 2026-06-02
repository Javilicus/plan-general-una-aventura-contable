extends Area2D

enum TriggerMode { ON_ENTER, ON_INTERACT }

@export var quest_id: String = ""
@export var stage_id: String = ""
@export var trigger_mode: TriggerMode = TriggerMode.ON_ENTER
@export var one_shot: bool = true

var _triggered: bool = false
var _player_inside: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body) -> void:
	if not body is CharacterBody2D:
		return
	_player_inside = true
	if trigger_mode == TriggerMode.ON_ENTER and not _triggered:
		_try_trigger()
	else:
		var im = get_node_or_null("/root/InteractionManager")
		if im:
			im.set_current(self)

func _on_body_exited(body) -> void:
	if not body is CharacterBody2D:
		return
	_player_inside = false
	var im = get_node_or_null("/root/InteractionManager")
	if im:
		im.clear_current(self)

func interact() -> void:
	if trigger_mode == TriggerMode.ON_INTERACT and not _triggered:
		_try_trigger()

func _try_trigger() -> void:
	if quest_id == "" or stage_id == "":
		return
	var qm = get_node_or_null("/root/QuestManager")
	if not qm or not qm.has_method("get_active_quest_id"):
		return
	if qm.get_active_quest_id() != quest_id:
		return
	var current_stage = qm.get_current_stage(quest_id)
	var data = load("res://scripts/QuestData.gd")
	var stage = data.get_stage(quest_id, current_stage)
	if stage.is_empty():
		return
	if stage.get("id", "") != stage_id:
		return
	_triggered = true
	qm.advance_stage(quest_id)
