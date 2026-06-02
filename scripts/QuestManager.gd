extends Node

signal quest_activated(quest_id: String)
signal quest_stage_advanced(quest_id: String, stage_index: int)
signal quest_completed(quest_id: String)
signal quest_failed(quest_id: String)

const QuestData = preload("res://scripts/QuestData.gd")

enum State { LOCKED, ACTIVE, COMPLETED, FAILED }

var _quests: Dictionary = {}

func _ready() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	if tm and tm.has_signal("day_advanced"):
		tm.day_advanced.connect(_on_day_advanced)
	_on_day_advanced(-1)

func _on_day_advanced(_day: int) -> void:
	var tm = get_node_or_null("/root/TimeManager")
	if not tm or not tm.has_method("week_number"):
		return
	var week = tm.week_number()
	var qid = "semana_" + str(week)
	if not _quests.has(qid) and QuestData.get_quest(qid).get("requires_evidence", "") == "":
		unlock_quest(qid)
	elif not _quests.has(qid):
		var gs = get_node_or_null("/root/GameState")
		if gs:
			var req_ev = QuestData.get_quest(qid).get("requires_evidence", "")
			if req_ev == "" or gs.has_evidence(req_ev) or gs.evidence_flags.get(req_ev, false):
				unlock_quest(qid)

func reset() -> void:
	_quests = {}
	_on_day_advanced(-1)

func is_quest_unlocked(quest_id: String) -> bool:
	return _quests.get(quest_id, {}).get("unlocked", false)

func is_quest_active(quest_id: String) -> bool:
	return _quests.get(quest_id, {}).get("state", State.LOCKED) == State.ACTIVE

func is_quest_completed(quest_id: String) -> bool:
	return _quests.get(quest_id, {}).get("state", State.LOCKED) == State.COMPLETED

func get_active_quest_id() -> String:
	for qid in _quests:
		if _quests[qid].get("state", State.LOCKED) == State.ACTIVE:
			return qid
	return ""

func get_current_stage(quest_id: String) -> int:
	return _quests.get(quest_id, {}).get("stage", 0)

func get_quest_state(quest_id: String) -> Dictionary:
	return _quests.get(quest_id, {}).duplicate(true)

func unlock_quest(quest_id: String) -> void:
	if _quests.has(quest_id):
		return
	var data = QuestData.get_quest(quest_id)
	if data.is_empty():
		return
	_quests[quest_id] = {
		"state": State.ACTIVE,
		"stage": 0,
		"unlocked": true
	}
	emit_signal("quest_activated", quest_id)

func advance_stage(quest_id: String) -> void:
	if not _quests.has(quest_id):
		return
	var q = _quests[quest_id]
	if q.state != State.ACTIVE:
		return
	var data = QuestData.get_quest(quest_id)
	if data.is_empty():
		return
	var stages = data.get("stages", [])
	var next_stage = q.stage + 1
	if next_stage >= stages.size():
		_complete_quest(quest_id)
		return
	q.stage = next_stage
	emit_signal("quest_stage_advanced", quest_id, next_stage)

func _complete_quest(quest_id: String) -> void:
	var q = _quests.get(quest_id)
	if not q:
		return
	q.state = State.COMPLETED
	var data = QuestData.get_quest(quest_id)
	if not data.is_empty():
		var oc = data.get("on_complete", {})
		var gs = get_node_or_null("/root/GameState")
		if gs:
			if oc.has("clue") and oc.clue != "":
				gs.clues.append(oc.clue)
			if oc.has("evidence") and oc.evidence != "":
				gs.add_evidence(oc.evidence)
			if oc.has("unlock_npc") and oc.unlock_npc != "":
				gs.unlock_npc(oc.unlock_npc, oc.get("extra_invoices", 0))
		var next_quest = data.get("unlocks_quest", "")
		if next_quest != "":
			unlock_quest(next_quest)
	emit_signal("quest_completed", quest_id)
	_save_quests()

func _save_quests() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs and gs.has_method("_save_global"):
		gs._save_global()

func get_save_data() -> Dictionary:
	return _quests.duplicate(true)

func set_save_data(data: Dictionary) -> void:
	_quests = {}
	for k in data:
		_quests[k] = data[k].duplicate(true)
