extends Area2D

signal sabado_evento_started

var player_inside: bool = false
var _ring_tween: Tween = null
var _is_sunday_mode: bool = false
var _is_daily_mode: bool = false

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
	var dow = tm.day_of_week()
	var week = tm.week_number()
	var key = "week_" + str(week)
	var narrative_done = gs.narrative_flags.get(key, false)
	var investigation_done = gs.investigation_flags.get(key, false)
	
	_is_sunday_mode = false
	_is_daily_mode = false
	if dow == 6 and narrative_done and not investigation_done:
		visible = true
		_is_sunday_mode = true
	elif dow >= 0 and dow <= 4 and gs.has_daily_event_pending():
		visible = true
		_is_daily_mode = true
	else:
		visible = false
	
	if visible:
		_start_ringing()
		if player_inside:
			var im2 = get_node_or_null("/root/InteractionManager")
			if im2:
				im2.set_current(self)
			var lbl2 = get_node_or_null("InteractLabel")
			if lbl2:
				var prompt = "Investigar" if _is_sunday_mode else "Contestar"
				lbl2.text = "Pulsa [Espacio] " + prompt
				lbl2.visible = true
	else:
		_stop_ringing()
		if has_node("InteractLabel"):
			$InteractLabel.visible = false

func _start_ringing() -> void:
	var sprite = get_node_or_null("PhoneSprite")
	if sprite and _ring_tween == null and is_instance_valid(sprite):
		_ring_tween = create_tween().set_loops()
		_ring_tween.tween_property(sprite, "scale", Vector2(1.3, 1.3), 0.3)
		_ring_tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.3)

func _stop_ringing() -> void:
	if _ring_tween:
		_ring_tween.kill()
		_ring_tween = null
	var sprite = get_node_or_null("PhoneSprite")
	if sprite and is_instance_valid(sprite):
		sprite.scale = Vector2(1, 1)

func _on_body_entered(body) -> void:
	if body is CharacterBody2D:
		player_inside = true
		var im = get_node_or_null("/root/InteractionManager")
		if im:
			im.set_current(self)
		var lbl = get_node_or_null("InteractLabel")
		if lbl:
			var prompt = "Investigar" if _is_sunday_mode else "Contestar"
			lbl.text = "Pulsa [Espacio] " + prompt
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
	var im = get_node_or_null("/root/InteractionManager")
	if im:
		im.clear_current(self)
	var gs = get_node_or_null("/root/GameState")
	if not gs or not gs.has_method("start_minigame"):
		return
	emit_signal("sabado_evento_started")
	var tm = get_node_or_null("/root/TimeManager")
	var week = tm.week_number() if tm else 1
	if _is_sunday_mode:
		if week == 12:
			gs.start_minigame("res://scenes/Narrative/Confrontacion.tscn")
		else:
			gs.start_minigame("res://scenes/Narrative/DomingoInvestigacion.tscn")
	elif _is_daily_mode:
		gs.start_minigame("res://scenes/Narrative/DailyEvento.tscn")
