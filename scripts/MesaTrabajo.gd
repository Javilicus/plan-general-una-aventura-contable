extends Control

signal minijuego_completado

const NarrativeData = preload("res://scripts/SabadoNarrativeData.gd")

var _threshold_met: bool = false
var _current_filter: String = "todas"
var _all_evidence: Array = []
var _showing_intro: bool = false
var _intro_scenes: Array = []
var _intro_index: int = 0

@onready var title_label: Label = $BoardPanel/TitleLabel
@onready var filter_container: HBoxContainer = $BoardPanel/FilterContainer
@onready var scroll_container: ScrollContainer = $BoardPanel/ScrollContainer
@onready var clue_list: VBoxContainer = $BoardPanel/ScrollContainer/ClueList
@onready var counter_label: Label = $BoardPanel/CounterLabel
@onready var threshold_label: Label = $BoardPanel/ThresholdLabel
@onready var action_btn: TextureButton = $BoardPanel/ActionBtn
@onready var action_lbl: Label = $BoardPanel/ActionBtn/Lbl_Accion
@onready var intro_overlay: Control = $IntroOverlay
@onready var intro_text: Label = $IntroOverlay/IntroText
@onready var intro_btn: TextureButton = $IntroOverlay/IntroNextBtn
@onready var intro_lbl: Label = $IntroOverlay/IntroNextBtn/Lbl_IntroNext

func _ready() -> void:
	var gs = get_node_or_null("/root/GameState")
	if not gs:
		return
	var tm = get_node_or_null("/root/TimeManager")
	var week = tm.week_number() if tm else 1
	_build_evidence_list(gs)
	if week == 12:
		var ev = NarrativeData.get_event(12)
		_intro_scenes = ev.get("scenes", [])
		if not _intro_scenes.is_empty():
			_showing_intro = true
			_show_intro_scene(0)
			return
	_render_board()
	action_btn.pressed.connect(_on_action_pressed)

func _show_intro_scene(index: int) -> void:
	_intro_index = index
	intro_overlay.visible = true
	filter_container.visible = false
	scroll_container.visible = false
	counter_label.visible = false
	threshold_label.visible = false
	action_btn.visible = false
	var scene = _intro_scenes[index]
	if scene.has("text"):
		intro_text.text = scene.text
	else:
		intro_text.text = ""
	var is_last = (index >= _intro_scenes.size() - 1)
	intro_lbl.text = "Revisar evidencias →" if is_last else "Continuar →"

func _on_intro_next_pressed() -> void:
	if _intro_index >= _intro_scenes.size() - 1:
		intro_overlay.visible = false
		_showing_intro = false
		_render_board()
	else:
		_show_intro_scene(_intro_index + 1)

func _build_evidence_list(gs: Node) -> void:
	_all_evidence.clear()
	for week in range(1, 13):
		var ev = NarrativeData.get_event(week)
		var clue_text = ev.get("clue", "")
		var tipo = ev.get("tipo", "documento")
		if clue_text == "":
			continue
		var found = gs.narrative_flags.get("week_" + str(week), false)
		_all_evidence.append({
			"week": week,
			"text": clue_text,
			"tipo": tipo,
			"found": found
		})

func _render_board() -> void:
	for child in clue_list.get_children():
		child.queue_free()
	filter_container.visible = true
	scroll_container.visible = true
	counter_label.visible = true
	threshold_label.visible = true
	action_btn.visible = true

	var gs = get_node_or_null("/root/GameState")
	var found_count = 0
	for ev in _all_evidence:
		if ev.found:
			found_count += 1

	for week in range(1, 13):
		var week_evidences = []
		for ev in _all_evidence:
			if ev.week == week and ev.found:
				if _current_filter == "todas" or ev.tipo == _current_filter:
					week_evidences.append(ev)
		if week_evidences.is_empty():
			if _current_filter == "todas":
				var missing_lbl = Label.new()
				missing_lbl.text = "Semana " + str(week) + " — (sin pista)"
				missing_lbl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
				missing_lbl.add_theme_font_size_override("font_size", 12)
				missing_lbl.custom_minimum_size = Vector2(0, 24)
				clue_list.add_child(missing_lbl)
			continue
		var week_header = Label.new()
		var tipos_en_semana = []
		for we in week_evidences:
			if not tipos_en_semana.has(we.tipo):
				tipos_en_semana.append(we.tipo)
		var tipo_str = ""
		for t in tipos_en_semana:
			match t:
				"documento": tipo_str += "[DOC] "
				"testigo": tipo_str += "[TEST] "
				"digital": tipo_str += "[DIG] "
		week_header.text = "— Semana " + str(week) + "  " + tipo_str + "—"
		week_header.add_theme_font_size_override("font_size", 14)
		week_header.add_theme_color_override("font_color", Color(0.6, 0.8, 1.0))
		week_header.custom_minimum_size = Vector2(0, 28)
		clue_list.add_child(week_header)
		for we in week_evidences:
			var card = Panel.new()
			card.custom_minimum_size = Vector2(0, 52)
			var card_lbl = Label.new()
			var prefix = ""
			match we.tipo:
				"documento": prefix = "📄 "
				"testigo": prefix = "💬 "
				"digital": prefix = "🖥️ "
			card_lbl.text = prefix + we.text
			card_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			card_lbl.add_theme_font_size_override("font_size", 11)
			card_lbl.custom_minimum_size = Vector2(540, 0)
			card.add_child(card_lbl)
			clue_list.add_child(card)
		var spacer = Label.new()
		spacer.custom_minimum_size = Vector2(0, 8)
		clue_list.add_child(spacer)

	if found_count == 0:
		var empty_lbl = Label.new()
		empty_lbl.text = "No has recopilado ninguna pista aún. Asiste a los sábados para obtenerlas."
		empty_lbl.horizontal_alignment = 1
		empty_lbl.add_theme_font_size_override("font_size", 14)
		empty_lbl.custom_minimum_size = Vector2(0, 60)
		clue_list.add_child(empty_lbl)

	counter_label.text = "Evidencias: %d/12" % found_count
	_threshold_met = (found_count >= 8)
	if _threshold_met:
		threshold_label.text = "Umbral superado (≥8). Puedes convocar la confrontación."
		threshold_label.add_theme_color_override("font_color", Color(0.3, 0.8, 0.3))
		action_lbl.text = "Generar informe →"
	else:
		threshold_label.text = "Necesitas al menos 8 evidencias para la confrontación (tienes %d)." % found_count
		threshold_label.add_theme_color_override("font_color", Color(0.9, 0.5, 0.2))
		action_lbl.text = "Cerrar mesa de trabajo"

func _on_filter_pressed_todas() -> void:
	_current_filter = "todas"
	_render_board()

func _on_filter_pressed_documentos() -> void:
	_current_filter = "documento"
	_render_board()

func _on_filter_pressed_testigos() -> void:
	_current_filter = "testigo"
	_render_board()

func _on_filter_pressed_digitales() -> void:
	_current_filter = "digital"
	_render_board()

func _on_action_pressed() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs:
		var tm = get_node_or_null("/root/TimeManager")
		if tm:
			var week = tm.week_number()
			gs.narrative_flags["week_" + str(week)] = true
			if _threshold_met:
				gs.narrative_flags["confrontacion_lista"] = true
		if gs.has_method("_save_global"):
			gs._save_global()
	emit_signal("minijuego_completado")
