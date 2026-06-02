extends Area2D

@export var target_scene: String = ""
@export var spawn_point: String = "PlayerSpawn"
@export var prompt_text: String = "Entrar"
@export var npc_id: String = ""
@export var required_week: int = 0

var player_inside: bool = false
var _blocked_by_day: bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if has_node("InteractLabel"):
		$InteractLabel.visible = false

func _is_blocked() -> bool:
	if npc_id == "" or required_week == 0:
		return false
	var gs = get_node_or_null("/root/GameState")
	if not gs:
		return true
	if gs.is_npc_unlocked(npc_id):
		var tm = get_node_or_null("/root/TimeManager")
		if tm and tm.has_method("day_of_week") and tm.day_of_week() == 5:
			if tm.has_method("week_number") and required_week < tm.week_number():
				_blocked_by_day = true
				return true
		return false
	var tm = get_node_or_null("/root/TimeManager")
	if not tm or not tm.has_method("week_number") or not tm.has_method("day_of_week"):
		return true
	if tm.week_number() < required_week:
		_blocked_by_day = false
		return true
	if tm.day_of_week() != 5:
		_blocked_by_day = true
		return true
	_blocked_by_day = false
	return false

func _has_physical_visit_pending() -> bool:
	var gs = get_node_or_null("/root/GameState")
	if not gs or not gs.has_method("has_physical_event_pending") or not gs.has_physical_event_pending():
		return false
	var tm = get_node_or_null("/root/TimeManager")
	if not tm or not tm.has_method("week_number") or not tm.has_method("day_of_week"):
		return false
	var de = preload("res://scripts/DailyEventData.gd")
	var ev = de.get_event(tm.week_number(), tm.day_of_week())
	return ev.get("npc_id", "") == npc_id

func _on_body_entered(body):
	if not body is CharacterBody2D:
		return
	if _is_blocked():
		if _blocked_by_day and has_node("InteractLabel"):
			var msg = "Cerrado por reformas. Vuelve el s\u00e1bado."
			var tm = get_node_or_null("/root/TimeManager")
			if tm and tm.has_method("day_of_week") and tm.day_of_week() == 5:
				msg = "Hoy no toca. " + prompt_text + " te espera esta semana."
			$InteractLabel.text = msg
			$InteractLabel.visible = true
		return
	if _is_blocked():
		if _blocked_by_day and has_node("InteractLabel"):
			$InteractLabel.text = "Cerrado por reformas. Vuelve el sábado."
			$InteractLabel.visible = true
		return
	if _has_physical_visit_pending():
		return
	player_inside = true
	var im = get_node_or_null("/root/InteractionManager")
	if im:
		im.set_current(self)
	if has_node("InteractLabel"):
		$InteractLabel.text = "Pulsa [Espacio] " + prompt_text
		$InteractLabel.visible = true

func _on_body_exited(body):
	if not body is CharacterBody2D:
		return
	player_inside = false
	var im = get_node_or_null("/root/InteractionManager")
	if im:
		im.clear_current(self)
	if has_node("InteractLabel"):
		$InteractLabel.visible = false

func interact():
	if target_scene == "":
		return
	var im = get_node_or_null("/root/InteractionManager")
	if im:
		im.clear_current(self)
	if has_node("InteractLabel"):
		$InteractLabel.visible = false

	if npc_id != "" and required_week > 0:
		var gs = get_node_or_null("/root/GameState")
		if gs and not gs.is_npc_unlocked(npc_id):
			var tm = get_node_or_null("/root/TimeManager")
			if tm and tm.has_method("week_number") and tm.has_method("day_of_week") and tm.week_number() >= required_week and tm.day_of_week() == 5:
				var week = tm.week_number()
				var narrative_key = "week_" + str(week)
				if not gs.narrative_flags.get(narrative_key, false):
					var qm = get_node_or_null("/root/QuestManager")
					if qm and qm.has_method("advance_stage") and qm.has_method("get_active_quest_id"):
						var qid = qm.get_active_quest_id()
						if qid != "" and qm.get_current_stage(qid) == 0:
							qm.advance_stage(qid)
					if gs.has_method("start_minigame"):
						gs.start_minigame("res://scenes/Narrative/SabadoEvento.tscn")
						return
		elif gs and gs.is_npc_unlocked(npc_id):
			var tm = get_node_or_null("/root/TimeManager")
			if tm and tm.has_method("week_number"):
				var ctx = preload("res://scripts/ContextDialogueData.gd")
				var text = ctx.get_dialogue(npc_id, tm.week_number())
				if text != "":
					var dialog = AcceptDialog.new()
					dialog.dialog_text = text
					dialog.title = prompt_text
					dialog.ok_button_text = "Entrar"
					add_child(dialog)
					dialog.popup_centered()

	if _has_physical_visit_pending():
		var gs = get_node_or_null("/root/GameState")
		if gs and gs.has_method("start_minigame"):
			gs.start_minigame("res://scenes/Narrative/DailyEvento.tscn")
			return

	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.has_method("transition_to"):
		sm.transition_to(target_scene, spawn_point)
