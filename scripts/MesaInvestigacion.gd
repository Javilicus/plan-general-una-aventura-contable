extends Control

const NarrativeData = preload("res://scripts/SabadoNarrativeData.gd")

const TIPO_EMOJI = {
	"documento": "\ud83d\udcc4",
	"testigo": "\ud83d\udcac",
	"digital": "\ud83d\udda5\ufe0f"
}

const TIPO_COLOR = {
	"documento": Color(0.8, 0.8, 0.5),
	"testigo": Color(0.5, 0.8, 0.5),
	"digital": Color(0.5, 0.7, 0.9)
}

var _current_filter: String = "todas"
var _week_data: Array = []
var clue_list: VBoxContainer
var counter_label: Label
var _cerrar_btn: TextureButton = null

func _ready() -> void:
	clue_list = $Panel/ScrollContainer/ClueList
	counter_label = $Panel/CounterLabel
	_build_week_data()
	_render_board()
	_check_cerrar_caso()

func _check_cerrar_caso() -> void:
	var semana = 1
	var tm = get_node_or_null("/root/TimeManager")
	if tm and tm.has_method("get_week"):
		semana = tm.get_week()
	if semana >= 12:
		_create_cerrar_btn()

func _create_cerrar_btn() -> void:
	if _cerrar_btn:
		return
	_cerrar_btn = TextureButton.new()
	_cerrar_btn.name = "Btn_CerrarCaso"
	_cerrar_btn.custom_minimum_size = Vector2(220, 50)
	_cerrar_btn.position = Vector2(
		($Panel.size.x - 220) / 2,
		$Panel.size.y - 70
	)
	var lbl = Label.new()
	lbl.name = "Lbl_CerrarTexto"
	lbl.text = "Cerrar el caso \u2192"
	lbl.horizontal_alignment = 1
	lbl.vertical_alignment = 1
	lbl.custom_minimum_size = Vector2(220, 50)
	_cerrar_btn.add_child(lbl)
	_cerrar_btn.pressed.connect(_on_cerrar_btn_pressed)
	$Panel.add_child(_cerrar_btn)

func _on_cerrar_btn_pressed() -> void:
	var gs = get_node_or_null("/root/GameState")
	if not gs:
		queue_free()
		return
	var completed = 0
	for w in range(1, 12):
		if gs.narrative_flags.get("week_" + str(w), false):
			completed += 1
	if completed < 8:
		var warning = ConfirmationDialog.new()
		warning.title = "Faltan pruebas"
		warning.dialog_text = "Solo has completado %d de 11 semanas de investigaci\u00f3n. Ir al juicio en estas condiciones debilitar\u00e1 tu posici\u00f3n.\n\n\u00bfQuieres cerrar el caso de todas formas?" % completed
		warning.min_size = Vector2(420, 140)
		warning.ok_button_text = "S\u00ed, cerrar el caso"
		warning.cancel_button_text = "Seguir investigando"
		warning.confirmed.connect(_on_cerrar_confirmado.bind(gs))
		add_child(warning)
		warning.popup_centered()
		return
	gs.narrative_flags["confrontacion_lista"] = true
	gs.narrative_flags["cerrar_caso_desde_mesa"] = true
	if gs.narrative_flags.get("week_11", false):
		gs.narrative_flags["abuelo_envio_conocido"] = true
	queue_free()
	gs.start_minigame("res://scenes/Narrative/Confrontacion.tscn")

func _on_cerrar_confirmado(gs) -> void:
	gs.narrative_flags["confrontacion_lista"] = true
	gs.narrative_flags["cerrar_caso_desde_mesa"] = true
	gs.narrative_flags["confrontacion_debil"] = true
	queue_free()
	gs.start_minigame("res://scenes/Narrative/Confrontacion.tscn")

func _build_week_data() -> void:
	_week_data.clear()
	var gs = get_node_or_null("/root/GameState")
	for week in range(1, 13):
		var entry = NarrativeData.get_event(week)
		var found = false
		if gs:
			found = gs.narrative_flags.get("week_" + str(week), false)
		_week_data.append({
			"week": week,
			"found": found,
			"clue": entry.get("clue", "") if found else "",
			"tipo": entry.get("tipo", "documento")
		})

func _render_board() -> void:
	for child in clue_list.get_children():
		child.queue_free()
	var found_count = 0
	for wd in _week_data:
		if _current_filter != "todas" and wd.get("tipo", "") != _current_filter:
			continue
		if wd.found:
			found_count += 1
		var card = _create_clue_card(wd)
		if card:
			clue_list.add_child(card)
	counter_label.text = "Pistas: %d/12" % found_count

func _create_clue_card(wd: Dictionary) -> Panel:
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(0, 64)
	var hb = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	var emoji_label = Label.new()
	if wd.found:
		var tipo = wd.get("tipo", "documento")
		emoji_label.text = TIPO_EMOJI.get(tipo, "\ud83d\udcc4") + " "
	else:
		emoji_label.text = "\u274c "
	emoji_label.custom_minimum_size = Vector2(32, 0)
	emoji_label.vertical_alignment = 1
	emoji_label.add_theme_font_size_override("font_size", 18)
	var vb = VBoxContainer.new()
	vb.custom_minimum_size = Vector2(0, 0)
	vb.size_flags_horizontal = 3
	var week_label = Label.new()
	week_label.text = "Semana %d" % wd.week
	week_label.add_theme_font_size_override("font_size", 14)
	week_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	var clue_label = Label.new()
	if wd.found and wd.clue != "":
		var gs = get_node_or_null("/root/GameState")
		if gs and gs.narrative_flags.get("libro_diario_robado", false):
			var tipo = wd.get("tipo", "documento")
			if tipo != "testigo":
				if wd.week >= 11:
					clue_label.text = "[PROTEGIDO / ALMACENADO EN ENCLAVE LOCAL]"
					clue_label.add_theme_color_override("font_color", Color(0.3, 0.8, 0.3))
				else:
					clue_label.text = "[ERROR: ARCHIVO CORRUPTO / ORIGEN FÍSICO NO VERIFICABLE]"
					clue_label.add_theme_color_override("font_color", Color(0.8, 0.2, 0.2))
			else:
				var max_len = 200
				var text = wd.clue
				if text.length() > max_len:
					text = text.substr(0, max_len) + "..."
				clue_label.text = text
				clue_label.add_theme_color_override("font_color", TIPO_COLOR.get(tipo, Color.WHITE))
		else:
			var max_len = 200
			var text = wd.clue
			if text.length() > max_len:
				text = text.substr(0, max_len) + "..."
			clue_label.text = text
			var tipo = wd.get("tipo", "documento")
			clue_label.add_theme_color_override("font_color", TIPO_COLOR.get(tipo, Color.WHITE))
	else:
		clue_label.text = "(Sin pista)"
		clue_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4))
	clue_label.autowrap_mode = 2
	clue_label.add_theme_font_size_override("font_size", 13)
	vb.add_child(week_label)
	vb.add_child(clue_label)
	hb.add_child(emoji_label)
	hb.add_child(vb)
	panel.add_child(hb)
	return panel

func _on_filter_todas() -> void:
	_current_filter = "todas"
	_render_board()

func _on_filter_documentos() -> void:
	_current_filter = "documento"
	_render_board()

func _on_filter_testigos() -> void:
	_current_filter = "testigo"
	_render_board()

func _on_filter_digitales() -> void:
	_current_filter = "digital"
	_render_board()

func _on_bg_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == 1:
		queue_free()

func _on_close_pressed() -> void:
	queue_free()
