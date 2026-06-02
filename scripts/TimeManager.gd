extends Node

signal day_advanced(new_day: int)

@export var current_day: int = 1
@export var popup_duration: float = 2.0
@export var debug: bool = true

func _ready() -> void:
	# Cargar partida si existe (via SaveManager)
	_load_save()
	print("[TimeManager] listo. Día actual:", current_day)

func sleep_and_advance() -> void:
	current_day += 1
	print("[TimeManager] Jugador durmió. Avanzando a día:", current_day)

	var generated_count: int = 0
	if is_weekday():
		var fm = get_node_or_null("/root/FacturaManager")
		if fm != null:
			if fm.has_method("generate_daily_invoices"):
				var gs = get_node_or_null("/root/GameState")
				var mj_unlocked := 1
				if gs != null and gs.has_method("get_unlocked_minigame_count"):
					mj_unlocked = gs.get_unlocked_minigame_count()
				var npcs_extra: int = 0
				if gs != null and gs.has_method("get_total_extra_invoices"):
					npcs_extra = gs.get_total_extra_invoices()
				generated_count = fm.generate_daily_invoices(
					current_day, mj_unlocked, npcs_extra
				)
			if fm.has_method("reset_daily_played"):
				fm.reset_daily_played(current_day)
	else:
		if debug:
			print("[TimeManager] Fin de semana — no se generan facturas")

	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("on_day_advanced"):
		gs.on_day_advanced(current_day)

	emit_signal("day_advanced", current_day)
	_reactivate_area_triggers()

	# Guardar partida via SaveManager
	var sm = get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.save_game()

	_show_sleep_popup(generated_count)


func _show_sleep_popup(generated_count: int = 0) -> void:
	# Crear un popup temporal en la raíz para dar feedback visual al jugador
	var root = get_tree().get_root()
	# Evitar crear múltiples popups
	if root.get_node_or_null("SleepPopupLayer") != null:
		return
	var layer := CanvasLayer.new()
	layer.name = "SleepPopupLayer"
	var panel := Panel.new()
	panel.name = "SleepPopup"
	# posicionar centrado horizontalmente y cerca de la parte superior
	panel.anchor_left = 0.35
	panel.anchor_right = 0.65
	panel.anchor_top = 0.02
	panel.anchor_bottom = 0.08
	# tamaño mínimo
	panel.custom_minimum_size = Vector2(300, 48)
	# Hacer panel inicialmente transparente
	panel.modulate = Color(1,1,1,0)
	# etiqueta con texto centrado
	var lbl := Label.new()
	lbl.name = "SleepLabel"
	if generated_count > 0:
		lbl.text = "Has dormido. Día %d — %d facturas nuevas" % [current_day, generated_count]
	else:
		lbl.text = "Has dormido. Día %d" % current_day
	# Alinear texto centrado: usar valores enteros para compatibilidad
	# CENTER ≈ 1
	lbl.horizontal_alignment = 1
	lbl.vertical_alignment = 1
	lbl.anchor_left = 0.0
	lbl.anchor_right = 1.0
	lbl.anchor_top = 0.0
	lbl.anchor_bottom = 1.0
	panel.add_child(lbl)
	layer.add_child(panel)
	root.add_child(layer)

	# Fade in
	var tw_in = panel.create_tween()
	tw_in.tween_property(panel, "modulate:a", 1.0, 0.25)
	# Esperar duración del popup
	await get_tree().create_timer(popup_duration).timeout
	# Fade out
	var tw_out = panel.create_tween()
	tw_out.tween_property(panel, "modulate:a", 0.0, 0.25)
	# Esperar a que termine el fade out
	await tw_out.finished
	if is_instance_valid(layer):
		layer.queue_free()

func get_save_data() -> Dictionary:
	return {
		"current_day": current_day
	}

func set_save_data(data: Dictionary) -> void:
	if data.has("current_day"):
		current_day = int(data["current_day"])
		print("[TimeManager] Partida cargada. Día:", current_day)

func _load_save() -> void:
	var sm = get_node_or_null("/root/SaveManager")
	if sm != null and sm.has_method("load_game"):
		sm.load_game()

func day_of_week() -> int:
	return (current_day - 1) % 7

func is_weekday() -> bool:
	var dow = day_of_week()
	return dow >= 0 and dow <= 4

func is_weekend() -> bool:
	return not is_weekday()

func week_number() -> int:
	return ((current_day - 1) / 7) + 1

func quarter_number() -> int:
	var w = week_number()
	if w <= 3: return 1
	elif w <= 6: return 2
	elif w <= 9: return 3
	else: return 4

func day_name() -> String:
	var names := ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"]
	return names[day_of_week()]

func month_name() -> String:
	var w := week_number()
	var months := ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
				   "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
	var month_idx: int = mini(w - 1, months.size() - 1)
	return months[month_idx]

func _reactivate_area_triggers() -> void:
	# Recorre el árbol de nodos y reactiva nodos Area2D que puedan estar deshabilitados por one_shot
	var tree := get_tree()
	if tree == null:
		return
	var root := tree.get_root()
	if root == null or not (root is Node):
		return
	# Iterative traversal para reactivar Area2D y flags internos
	var stack: Array = [root]
	while stack.size() > 0:
		var node: Node = stack.pop_back()
		for child in node.get_children():
			if child == null:
				continue
			# Si es Area2D, reactivar monitoring y bandera interna si existe
			if child is Area2D:
				child.set_deferred("monitoring", true)
				# Si el nodo contiene método para reactivarse, llamarlo
				if child.has_method("_reactivate_after"):
					child.call_deferred("_reactivate_after", 0.0)
			# Añadir hijas a la pila
			stack.append(child)
	if debug:
		print("[TimeManager] Reactivados posibles AreaTriggers")
