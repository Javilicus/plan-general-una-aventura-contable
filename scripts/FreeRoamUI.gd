extends CanvasLayer

const LibroDiario = preload("res://scripts/LibroDiario.gd")
const MesaInvestigacion = preload("res://scenes/UI/MesaInvestigacion.tscn")
const DailyMissionLog = preload("res://scenes/UI/DailyMissionLog.tscn")
const DailyMissionData = preload("res://scripts/DailyMissionData.gd")

@export var peligro_icon: TextureRect
@export var bar_fill_verde: Texture2D
@export var bar_fill_naranja: Texture2D
@export var bar_fill_rojo: Texture2D
@export var bar_bg: Texture2D

@onready var money_label: Label = $MoneyLabel
@onready var btn_quest: TextureButton = $Btn_Quest
@onready var lbl_semanal: Label = $Lbl_SemanalHint
@onready var lbl_diaria: Label = $Lbl_DiariaHint
@onready var btn_decorar: TextureButton = $Btn_Decorar
@onready var date_label: Label = $DateLabel
@onready var peligro_bar: TextureProgressBar = $PeligroBar
@onready var peligro_label: Label = $PeligroBar/Lbl_Peligro
@onready var btn_toggle: TextureButton = $Btn_Toggle
@onready var separator: ColorRect = $Separator

var _mesa_instance: Node = null
var _mission_log_instance: Node = null
var _deco_inst: Node = null
var _missions_visible: bool = true

func _ready() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs:
		if gs.has_signal("money_changed"):
			gs.money_changed.connect(_on_money_changed)
		if gs.has_signal("minigame_active_changed"):
			gs.minigame_active_changed.connect(_on_minigame_active_changed)
		_on_money_changed(gs.money)
		_on_minigame_active_changed(gs.minigame_active)
		if gs.has_signal("pipeline_done_changed"):
			gs.pipeline_done_changed.connect(_on_pipeline_done_changed)

	var qm = get_node_or_null("/root/QuestManager")
	if qm:
		if qm.has_signal("quest_activated"):
			qm.quest_activated.connect(_on_quest_activated)
		if qm.has_signal("quest_stage_advanced"):
			qm.quest_stage_advanced.connect(_on_quest_stage_advanced)
		if qm.has_signal("quest_completed"):
			qm.quest_completed.connect(_on_quest_completed)

	var tm = get_node_or_null("/root/TimeManager")
	if tm and tm.has_signal("day_advanced"):
		tm.day_advanced.connect(_on_day_changed)

	if btn_decorar and not btn_decorar.is_connected("pressed", Callable(self, "_on_decorar_pressed")):
		btn_decorar.pressed.connect(_on_decorar_pressed)
	if btn_toggle and not btn_toggle.is_connected("pressed", Callable(self, "_on_toggle_pressed")):
		btn_toggle.pressed.connect(_on_toggle_pressed)

	_update_date()
	_update_quest()
	_update_peligro()
	peligro_bar.tooltip_text = "Indica el riesgo de que tu investigación quede incompleta."
	if bar_bg:
		peligro_bar.underrun_texture = bar_bg

func _on_money_changed(new_amount: int) -> void:
	money_label.text = "€ %d" % new_amount

func _on_minigame_active_changed(is_active: bool) -> void:
	visible = not is_active
	if not is_active:
		_update_quest()

func _update_date() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	if not tm:
		return
	var week = tm.week_number() if tm.has_method("week_number") else 1
	var day = tm.day_of_week() if tm.has_method("day_of_week") else 0
	var dni = ["Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom"]
	var mes = ((week - 1) / 3) + 1
	date_label.text = "W%s·M%s·%s" % [week, mes, dni[day]]

func _update_quest() -> void:
	var qm = get_node_or_null("/root/QuestManager")
	var qid = qm.get_active_quest_id() if qm and qm.has_method("get_active_quest_id") else ""
	if qid != "":
		var data = load("res://scripts/QuestData.gd")
		var quest = data.get_quest(qid)
		var title = quest.get("title", "")
		var stages = quest.get("stages", [])
		var total = stages.size()
		var cur = qm.get_current_stage(qid) if qm.has_method("get_current_stage") else 0
		var active = stages[cur] if cur < stages.size() else {}
		var hint = active.get("description", "")
		lbl_semanal.text = "📜 Acto: " + title + " - " + hint + " (" + str(cur + 1) + "/" + str(total) + ")"
	else:
		lbl_semanal.text = "📜 Acto: Sin misión activa"
	_update_daily_hint()

func _update_daily_hint() -> void:
	var gs = get_node_or_null("/root/GameState")
	if not gs:
		lbl_diaria.text = ""
		return
	var hint = DailyMissionData.get_daily_hint(gs)
	lbl_diaria.text = "📋 Misión: " + hint if hint != "" else ""

func _on_day_changed(_day: int) -> void:
	await get_tree().process_frame
	_update_date()
	_update_quest()
	_update_peligro()

func _update_peligro() -> void:
	var gs = get_node_or_null("/root/GameState")
	if not gs:
		peligro_bar.visible = false
		return
	var p = gs.player_peligro
	peligro_bar.visible = p > 0
	peligro_bar.value = p
	peligro_bar.max_value = 10
	peligro_label.text = "⚠" + str(p) + "/10"
	if p <= 3 and bar_fill_verde:
		peligro_bar.progress_texture = bar_fill_verde
	elif p <= 6 and bar_fill_naranja:
		peligro_bar.progress_texture = bar_fill_naranja
	elif bar_fill_rojo:
		peligro_bar.progress_texture = bar_fill_rojo

func _on_toggle_pressed() -> void:
	_missions_visible = not _missions_visible
	lbl_semanal.visible = _missions_visible
	lbl_diaria.visible = _missions_visible
	separator.visible = _missions_visible
	var lbl = btn_toggle.get_node_or_null("Lbl_Toggle")
	if lbl:
		lbl.text = "👁" if _missions_visible else "👁‍🗨"

func _on_pipeline_done_changed(_done: bool) -> void:
	_update_quest()

func _on_quest_activated(quest_id: String) -> void:
	_update_quest()

func _on_quest_stage_advanced(quest_id: String, _stage_index: int) -> void:
	_update_quest()

func _on_quest_completed(quest_id: String) -> void:
	lbl_semanal.text = "📜 Acto: ✓ Misión completada"
	await get_tree().create_timer(3.0).timeout
	_update_quest()

func _on_quest_pressed() -> void:
	if _mission_log_instance and is_instance_valid(_mission_log_instance):
		_mission_log_instance.queue_free()
		_mission_log_instance = null
		return
	var inst = DailyMissionLog.instantiate()
	_mission_log_instance = inst
	inst._close_callback = Callable(self, "_on_mission_log_closed")
	var layer = CanvasLayer.new()
	layer.name = "DailyMissionLogLayer"
	layer.layer = 20
	get_tree().current_scene.add_child(layer)
	layer.add_child(inst)

func _on_mission_log_closed() -> void:
	_mission_log_instance = null

func _on_libro_pressed() -> void:
	LibroDiario.show()

func _on_investigar_pressed() -> void:
	if _mesa_instance and is_instance_valid(_mesa_instance):
		_mesa_instance.queue_free()
		_mesa_instance = null
		return
	var inst = MesaInvestigacion.instantiate()
	_mesa_instance = inst
	var layer = CanvasLayer.new()
	layer.name = "MesaInvestigacionLayer"
	layer.layer = 20
	get_tree().current_scene.add_child(layer)
	layer.add_child(inst)

func _on_menu_pressed() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs and gs.has_method("_toggle_pause_menu"):
		gs._toggle_pause_menu()

func _on_decorar_pressed() -> void:
	if _deco_inst and is_instance_valid(_deco_inst):
		return
	var deco_mode = load("res://scenes/DecorationModeUI.tscn")
	if deco_mode == null:
		return
	_deco_inst = deco_mode.instantiate()
	_deco_inst.decoracion_container = _find_decoracion_container()
	var container_id = "main"
	if _deco_inst.decoracion_container and _deco_inst.decoracion_container.get_parent():
		container_id = _deco_inst.decoracion_container.get_parent().name
	_deco_inst.INTERIOR_ID = container_id.to_lower()
	if not _deco_inst.is_connected("mode_closed", Callable(self, "_on_decoration_closed")):
		_deco_inst.connect("mode_closed", Callable(self, "_on_decoration_closed"))
	var cl = CanvasLayer.new()
	cl.name = "DecoCanvasLayer"
	cl.layer = 129
	cl.follow_viewport_enabled = false
	var scene_root = get_tree().current_scene
	if scene_root:
		scene_root.add_child(cl)
		cl.add_child(_deco_inst)

func _on_decoration_closed() -> void:
	if _deco_inst and is_instance_valid(_deco_inst):
		var parent = _deco_inst.get_parent()
		_deco_inst.queue_free()
		_deco_inst = null
		if parent and parent.name == "DecoCanvasLayer":
			parent.queue_free()

func _find_decoracion_container():
	var root = get_tree().current_scene
	if root == null:
		return null
	var stack = [root]
	while stack.size() > 0:
		var n = stack.pop_back()
		if n.name == "Decoracion":
			return n
		for child in n.get_children():
			stack.append(child)
	return null
