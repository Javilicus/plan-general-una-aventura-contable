extends Area2D

@export var npc_id: String = ""
@export var visit_week: int = 1
@export var visit_day: int = 0
@export var prompt_text: String = "Hablar"

var player_inside: bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var tm = get_node_or_null("/root/TimeManager")
	if tm and tm.has_signal("day_advanced"):
		tm.day_advanced.connect(_on_day_changed)
	_update_visibility()

func _on_day_changed(_day: int) -> void:
	await get_tree().process_frame
	_update_visibility()

func _update_visibility() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	var gs = get_node_or_null("/root/GameState")
	if not tm or not gs:
		visible = false
		return
	var week = tm.week_number()
	var day = tm.day_of_week()
	if week != visit_week or day != visit_day:
		visible = false
		return
	var key = "W%s_D%s" % [week, day]
	if gs.daily_events_fired.get(key, false):
		visible = false
		return
	visible = true

func _on_body_entered(body) -> void:
	if not visible:
		return
	if body is CharacterBody2D:
		var gs = get_node_or_null("/root/GameState")
		if gs:
			var key = "W%s_D%s" % [visit_week, visit_day]
			if gs.daily_events_fired.get(key, false):
				return
			if not gs.is_pipeline_done_today():
				return
		player_inside = true
		var im = get_node_or_null("/root/InteractionManager")
		if im:
			im.set_current(self)
		var lbl = get_node_or_null("InteractLabel")
		if lbl:
			lbl.text = "Pulsa [Espacio] " + prompt_text
			lbl.visible = true

func _on_body_exited(body) -> void:
	if body is CharacterBody2D:
		player_inside = false
		var im = get_node_or_null("/root/InteractionManager")
		if im:
			im.clear_current(self)
		var lbl = get_node_or_null("InteractLabel")
		if lbl:
			lbl.visible = false

func interact() -> void:
	if not visible:
		return
	var gs = get_node_or_null("/root/GameState")
	if not gs or not gs.has_method("start_minigame") or not gs.is_pipeline_done_today():
		return
	var im = get_node_or_null("/root/InteractionManager")
	if im:
		im.clear_current(self)
	var lbl = get_node_or_null("InteractLabel")
	if lbl:
		lbl.visible = false
	gs.start_minigame("res://scenes/Narrative/DailyEvento.tscn")
