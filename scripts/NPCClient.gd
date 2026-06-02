extends Node2D

signal npc_interacted(id: String)

@export var npc_id: String = ""
@export var npc_name: String = ""
@export var business_name: String = ""
@export var week_required: int = 1

@export var invoices_extra: int = 3
@export var employees: Array = []

var area: Area2D = null
var anim_player: AnimationPlayer = null
var interact_label: Label = null

var player_in_area: bool = false

func _find_child_of_type_recursive(node: Node, type_name: String) -> Node:
	for c in node.get_children():
		if c.get_class() == type_name:
			return c
		if c is Node:
			var r = _find_child_of_type_recursive(c, type_name)
			if r != null:
				return r
	return null

func _find_child_of_type(type_name: String) -> Node:
	for child in get_children():
		if child.get_class() == type_name:
			return child
		if child is Node:
			var found = _find_child_of_type_recursive(child, type_name)
			if found != null:
				return found
	return null

func _ready() -> void:
	area = get_node_or_null("Area2D")
	if area == null:
		area = _find_child_of_type("Area2D")
	anim_player = get_node_or_null("AnimationPlayer")
	if anim_player == null:
		anim_player = _find_child_of_type("AnimationPlayer")
	interact_label = get_node_or_null("InteractLabel")
	if interact_label == null:
		interact_label = _find_child_of_type("Label")

	if area != null:
		area.monitoring = true
		area.connect("input_event", Callable(self, "_on_area_input_event"))
		area.connect("body_entered", Callable(self, "_on_body_entered"))
		area.connect("body_exited", Callable(self, "_on_body_exited"))
	else:
		print("[NPCClient] AVISO: Area2D no encontrada en", npc_id)

	if interact_label:
		interact_label.visible = false
		_update_label_text()

func _update_label_text() -> void:
	if not interact_label:
		return
	var gs = get_node_or_null("/root/GameState")
	if gs == null:
		interact_label.text = "Pulsa [Espacio]"
		return
	if gs.has_method("is_npc_unlocked") and gs.is_npc_unlocked(npc_id):
		interact_label.text = "Ya eres cliente"
		return
	var tm = get_node_or_null("/root/TimeManager")
	var current_week = tm.week_number() if tm != null else 1
	if current_week < week_required:
		interact_label.text = "Disponible en semana " + str(week_required)
		return
	interact_label.text = "Pulsa [Espacio]"

func _on_body_entered(body) -> void:
	var is_player = false
	if body.has_method("is_in_group") and body.is_in_group("Player"):
		is_player = true
	elif str(body.name).find("CharacterBody2D") != -1 or body.get_class() == "CharacterBody2D":
		is_player = true
	if is_player:
		player_in_area = true
		var im = get_node_or_null("/root/InteractionManager")
		if im != null:
			im.set_current(self)
		if interact_label:
			_update_label_text()
			interact_label.visible = true

func _on_body_exited(body) -> void:
	var is_player = false
	if body.has_method("is_in_group") and body.is_in_group("Player"):
		is_player = true
	elif str(body.name).find("CharacterBody2D") != -1 or body.get_class() == "CharacterBody2D":
		is_player = true
	if is_player:
		player_in_area = false
		var im = get_node_or_null("/root/InteractionManager")
		if im != null:
			im.clear_current(self)
		if interact_label:
			interact_label.visible = false

func _on_area_input_event(viewport, event, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed:
		_interact()

func interact() -> void:
	_interact()

func _interact() -> void:
	print("[NPCClient] _interact() llamada para:", npc_id)
	if anim_player and anim_player.has_animation("talk"):
		anim_player.play("talk")

	var gs = get_node_or_null("/root/GameState")
	if gs == null:
		print("[NPCClient] GameState no encontrado")
		return

	if gs.has_method("is_npc_unlocked") and gs.is_npc_unlocked(npc_id):
		print("[NPCClient] ya desbloqueado:", npc_id)
		if interact_label:
			var old = interact_label.text
			var relation = gs.get_npc_relation(npc_id) if gs.has_method("get_npc_relation") else 0
			if relation >= 5:
				interact_label.text = npc_name + " te sonríe al verte"
			elif relation <= -5:
				interact_label.text = npc_name + " se pone tenso cuando te acercas"
			else:
				interact_label.text = npc_name + " te saluda con normalidad"
			await get_tree().create_timer(1.5).timeout
			if is_instance_valid(interact_label):
				interact_label.text = old
				interact_label.visible = false
		return

	var tm = get_node_or_null("/root/TimeManager")
	var current_week = tm.week_number() if tm != null else 1
	if current_week < week_required:
		print("[NPCClient] semana insuficiente:", current_week, "<", week_required)
		if interact_label:
			var old = interact_label.text
			interact_label.text = "Disponible en semana " + str(week_required)
			await get_tree().create_timer(2.0).timeout
			if is_instance_valid(interact_label):
				interact_label.text = old
		return

	if interact_label:
		var old = interact_label.text
		interact_label.text = "Todavía no es el momento"
		await get_tree().create_timer(1.5).timeout
		if is_instance_valid(interact_label):
			interact_label.text = old
			interact_label.visible = false
	var im = get_node_or_null("/root/InteractionManager")
	if im != null:
		im.clear_current(self)

	emit_signal("npc_interacted", npc_id)
