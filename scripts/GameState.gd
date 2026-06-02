extends Node

signal factura_queued(payload: Dictionary)
signal factura_started(payload: Dictionary)
signal money_changed(new_amount: int)
signal minigame_active_changed(is_active: bool)
signal pipeline_done_changed(done: bool)
signal noextra_changed(active: bool)


@export var factura_manager_path: NodePath = NodePath("FacturaManager")

var _fm_cached: Node = null
var unlocked_npcs: Dictionary = {}
const MIN_EXTRA_NPCS: Dictionary = {"don_emilio": 3}
const DailyEventData = preload("res://scripts/DailyEventData.gd")
var noextra_active: bool = false
var money: int = 0
var minigame_active: bool = false
var player_locked: bool = false
var purchased_plots: Dictionary = {}
var minigames_unlocked: Dictionary = {}
var narrative_flags: Dictionary = {}
var investigation_flags: Dictionary = {}
var evidence_flags: Dictionary = {}
var npc_relations: Dictionary = {}
var clues: Array = []
var daily_events_fired: Dictionary = {}
var _pipeline_done_today: bool = false
var player_peligro: int = 0
var npc_arc_state: Dictionary = {}
var abuelo_rescatado: bool = false
var abuelo_chivo: bool = false
var quest_flags: Dictionary = {}

func advance_npc_arc(npc_id: String, stage: int) -> void:
	npc_arc_state[npc_id] = max(npc_arc_state.get(npc_id, 0), stage)
	_save_global()

func get_npc_arc(npc_id: String) -> int:
	return npc_arc_state.get(npc_id, 0)

func is_pipeline_done_today() -> bool:
	return _pipeline_done_today

func add_peligro(amount: int) -> void:
	player_peligro = clampi(player_peligro + amount, 0, 10)
	print("[GameState] Peligro now:", player_peligro)

func get_save_data() -> Dictionary:
	return {
		"unlocked_npcs": unlocked_npcs.duplicate(true),
		"money": money,
		"purchased_plots": purchased_plots.duplicate(true),
		"minigames_unlocked": minigames_unlocked.duplicate(true),
		"narrative_flags": narrative_flags.duplicate(true),
		"investigation_flags": investigation_flags.duplicate(true),
		"evidence_flags": evidence_flags.duplicate(true),
		"npc_relations": npc_relations.duplicate(true),
		"clues": clues.duplicate(true),
		"daily_events_fired": daily_events_fired.duplicate(true),
		"player_peligro": player_peligro,
		"npc_arc_state": npc_arc_state.duplicate(true),
		"abuelo_rescatado": abuelo_rescatado,
		"abuelo_chivo": abuelo_chivo,
		"quest_flags": quest_flags.duplicate(true)
	}

func set_save_data(data: Dictionary) -> void:
	if data.has("unlocked_npcs"):
		unlocked_npcs = data["unlocked_npcs"].duplicate(true)
		print("[GameState] Cargado unlocked_npcs:", unlocked_npcs)
	if data.has("money"):
		money = int(data["money"])
		print("[GameState] Cargado money:", money)
	if data.has("purchased_plots"):
		purchased_plots = data["purchased_plots"].duplicate(true)
		print("[GameState] Cargado purchased_plots:", purchased_plots)
	if data.has("minigames_unlocked"):
		minigames_unlocked = data["minigames_unlocked"].duplicate(true)
		print("[GameState] Cargado minigames_unlocked:", minigames_unlocked)
	if data.has("narrative_flags"):
		narrative_flags = data["narrative_flags"].duplicate(true)
		print("[GameState] Cargado narrative_flags:", narrative_flags)
	if data.has("investigation_flags"):
		investigation_flags = data["investigation_flags"].duplicate(true)
		print("[GameState] Cargado investigation_flags:", investigation_flags)
	if data.has("evidence_flags"):
		evidence_flags = data["evidence_flags"].duplicate(true)
		print("[GameState] Cargado evidence_flags:", evidence_flags)
	if data.has("npc_relations"):
		npc_relations = data["npc_relations"].duplicate(true)
		print("[GameState] Cargado npc_relations:", npc_relations)
	if data.has("clues"):
		clues = data["clues"].duplicate(true)
		print("[GameState] Cargado clues:", clues)
	if data.has("daily_events_fired"):
		daily_events_fired = data["daily_events_fired"].duplicate(true)
		print("[GameState] Cargado daily_events_fired:", daily_events_fired)
	if data.has("player_peligro"):
		player_peligro = int(data["player_peligro"])
		print("[GameState] Cargado player_peligro:", player_peligro)
	if data.has("npc_arc_state"):
		npc_arc_state = data["npc_arc_state"].duplicate(true)
		print("[GameState] Cargado npc_arc_state:", npc_arc_state)
	if data.has("abuelo_rescatado"):
		abuelo_rescatado = bool(data["abuelo_rescatado"])
		print("[GameState] Cargado abuelo_rescatado:", abuelo_rescatado)
	if data.has("abuelo_chivo"):
		abuelo_chivo = bool(data["abuelo_chivo"])
		print("[GameState] Cargado abuelo_chivo:", abuelo_chivo)
	if data.has("quest_flags"):
		quest_flags = data["quest_flags"].duplicate(true)
		print("[GameState] Cargado quest_flags:", quest_flags)
	_normalize_unlocked_npcs()

func _load_gamestate() -> void:
	var sm = get_node_or_null("/root/SaveManager")
	if sm != null and sm.has_method("load_game"):
		sm.load_game()

func _normalize_unlocked_npcs() -> void:
	var changed: bool = false
	for k in unlocked_npcs.keys():
		var min_extra: int = int(MIN_EXTRA_NPCS.get(k, 0))
		if min_extra > 0:
			var cur_extra: int = int(unlocked_npcs[k].get("extra", 0))
			if cur_extra < min_extra:
				unlocked_npcs[k]["extra"] = min_extra
				changed = true
				print("[GameState] Normalizado extra para:", k, "->", min_extra)
				# Mostrar notificación UI al normalizar (ej: en carga de partidas antiguas)
				_show_unlock_notification(k, min_extra)
	if changed:
		_save_global()

func _show_unlock_notification(npc_id: String, extra: int) -> void:
	# Mostrar un popup temporal indicando el desbloqueo y las facturas extra que otorga
	var root = get_tree().get_root()
	if root == null:
		return
	# Evitar duplicados: usar nombre de layer específico
	var existing = root.get_node_or_null("UnlockPopupLayer")
	if existing != null:
		# si ya hay uno, no crear otro
		return
	var layer := CanvasLayer.new()
	layer.name = "UnlockPopupLayer"
	var panel := Panel.new()
	panel.name = "UnlockPopup"
	panel.anchor_left = 0.3
	panel.anchor_right = 0.7
	panel.anchor_top = 0.03
	panel.anchor_bottom = 0.09
	panel.custom_minimum_size = Vector2(360, 56)
	panel.modulate = Color(1,1,1,0)
	var lbl := Label.new()
	lbl.name = "UnlockLabel"
	# Formatear nombre legible
	var pretty_name: String = str(npc_id).replace("_", " ")
	pretty_name = pretty_name.capitalize()
	lbl.text = "%s desbloqueado: +%d facturas a partir de mañana" % [pretty_name, int(extra)]
	lbl.horizontal_alignment = 1
	lbl.vertical_alignment = 1
	lbl.anchor_left = 0.0
	lbl.anchor_right = 1.0
	lbl.anchor_top = 0.0
	lbl.anchor_bottom = 1.0
	panel.add_child(lbl)
	layer.add_child(panel)
	root.add_child(layer)

	# Tween in/out
	var tw = panel.create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.25)
	# esperar un tiempo visible
	await get_tree().create_timer(2.0).timeout
	var tw_out = panel.create_tween()
	tw_out.tween_property(panel, "modulate:a", 0.0, 0.25)
	await tw_out.finished
	if is_instance_valid(layer):
		layer.queue_free()

func unlock_npc(npc_id: String, extra: int = 0) -> void:
	if npc_id == null or npc_id == "":
		return
	# preservar el mayor extra conocido (permite actualizar saves antiguos)
	var existing_extra: int = 0
	if unlocked_npcs.has(npc_id):
		existing_extra = int(unlocked_npcs[npc_id].get("extra", 0))
	var new_extra: int = max(existing_extra, int(extra), int(MIN_EXTRA_NPCS.get(npc_id, 0)))
	unlocked_npcs[npc_id] = {"unlocked": true, "extra": new_extra}
	_save_global()
	print("[GameState] NPC desbloqueado:", npc_id, "extra:", new_extra)
	# Desbloquear pack de decoración asociado al NPC
	var dm = get_node_or_null("/root/DecorationManager")
	if dm != null and dm.has_method("get_pack_name_for_npc"):
		var pack_name = dm.get_pack_name_for_npc(npc_id)
		if pack_name != "" and dm.has_method("unlock_pack"):
			dm.unlock_pack(pack_name)
			print("[GameState] Pack de decoracion desbloqueado:", pack_name)
	# Mostrar notificación UI al desbloquear manualmente
	_show_unlock_notification(npc_id, new_extra)

func add_evidence(key: String) -> void:
	if key == "":
		return
	evidence_flags[key] = true
	_save_global()
	print("[GameState] Evidencia añadida:", key)

func count_evidence() -> int:
	return evidence_flags.size()

func has_evidence(key: String) -> bool:
	return evidence_flags.get(key, false)

func get_evidence_count() -> int:
	return clues.size()

func get_evidence_list() -> Array:
	return clues.duplicate()

func set_npc_relation(npc_id: String, delta: int) -> void:
	if npc_id == "":
		return
	var current = npc_relations.get(npc_id, 0)
	npc_relations[npc_id] = clampi(current + delta, -10, 10)
	var new_val = npc_relations[npc_id]
	_save_global()
	print("[GameState] Relación con", npc_id, ":", new_val)
	var dm = get_node_or_null("/root/DecorationManager")
	if dm != null and dm.has_method("get_pack_name_for_npc") and dm.has_method("unlock_tier") and dm.has_method("get_tier_unlocked"):
		var pack_name = dm.get_pack_name_for_npc(npc_id)
		if pack_name != "":
			var target_tier = 2 if new_val >= 8 else (1 if new_val >= 4 else 0)
			while dm.get_tier_unlocked(pack_name) < target_tier:
				dm.unlock_tier(pack_name)

func get_npc_relation(npc_id: String) -> int:
	return npc_relations.get(npc_id, 0)

func is_npc_unlocked(npc_id: String) -> bool:
	return unlocked_npcs.has(npc_id) and bool(unlocked_npcs[npc_id].get("unlocked", false))

func get_unlocked_npcs_with_extras() -> Array:
	var result: Array = []
	for npc_id in unlocked_npcs.keys():
		if bool(unlocked_npcs[npc_id].get("unlocked", false)):
			result.append({"id": npc_id, "extra": int(unlocked_npcs[npc_id].get("extra", 0))})
	result.append({"id": "gestoria", "extra": 0})
	return result

func get_total_extra_invoices() -> int:
	if noextra_active:
		return 0
	var total: int = 0
	for k in unlocked_npcs.keys():
		total += int(unlocked_npcs[k].get("extra", 0))
	return total

# -------------------------------------------------------------------
# Purchased plots management
# -------------------------------------------------------------------
func get_plot_count(npc_id: String) -> int:
	if npc_id == null or npc_id == "":
		return 0
	return int(purchased_plots.get(npc_id, 0))

func add_plot_purchase(npc_id: String) -> void:
	if npc_id == null or npc_id == "":
		return
	var cur: int = get_plot_count(npc_id)
	purchased_plots[npc_id] = cur + 1
	_save_global()
	print("[GameState] Plot purchased for:", npc_id, "now:", purchased_plots[npc_id])
	emit_signal("money_changed", money)

func _save_global() -> void:
	var sm = get_node_or_null("/root/SaveManager")
	if sm != null and sm.has_method("save_game"):
		sm.save_game()

func has_daily_event_pending() -> bool:
	var tm = get_node_or_null("/root/TimeManager")
	if not tm:
		return false
	var week = tm.week_number()
	var day = tm.day_of_week()
	if day < 0 or day > 4:
		return false
	var key = "W%s_D%s" % [week, day]
	if daily_events_fired.get(key, false):
		return false
	if not _pipeline_done_today:
		return false
	if not DailyEventData.has_event(week, day):
		return false
	var ev = DailyEventData.get_event(week, day)
	if ev.get("visit_type", "") == "physical":
		return false
	return true

func has_physical_event_pending() -> bool:
	var tm = get_node_or_null("/root/TimeManager")
	if not tm:
		return false
	var week = tm.week_number()
	var day = tm.day_of_week()
	if day < 0 or day > 4:
		return false
	var key = "W%s_D%s" % [week, day]
	if daily_events_fired.get(key, false):
		return false
	if not _pipeline_done_today:
		return false
	if not DailyEventData.has_event(week, day):
		return false
	var ev = DailyEventData.get_event(week, day)
	return ev.get("visit_type", "") == "physical"

func mark_daily_event_fired(week: int, day: int) -> void:
	var key = "W%s_D%s" % [week, day]
	daily_events_fired[key] = true
	_save_global()
	print("[GameState] Daily event marcado:", key)

func can_sleep() -> Dictionary:
	var tm = get_node_or_null("/root/TimeManager")
	if not tm:
		return {"allowed": true, "message": ""}
	var week = tm.week_number()
	var day = tm.day_of_week()
	var wk = "week_%s" % week

	if day == 5 and not narrative_flags.get(wk, false):
		var npc_name = "alguien"
		var nd = preload("res://scripts/SabadoNarrativeData.gd")
		var event_data = nd.get_event(week)
		if event_data and event_data.has("npc_id") and event_data["npc_id"] != null:
			npc_name = event_data["npc_id"].capitalize()
		return {"allowed": false, "message": "Aún no has hablado con %s. Debes visitarlo antes de que termine el día." % npc_name}
	if day == 6 and narrative_flags.get(wk, false) and not investigation_flags.get(wk, false):
		return {"allowed": false, "message": "Tienes una investigación pendiente. No puedes dormir sin terminarla."}
	if day >= 0 and day <= 4:
		if not _pipeline_done_today:
			return {"allowed": false, "message": "Antes de dormir, completa la contabilidad del día."}
		if has_physical_event_pending():
			return {"allowed": false, "message": "Tienes una visita pendiente. Alguien quiere verte en persona."}
		if has_daily_event_pending():
			return {"allowed": false, "message": "El teléfono está sonando. Alguien quiere hablar contigo."}
	return {"allowed": true, "message": ""}

var _pause_menu_instance: Node = null

func _ready() -> void:
	print("[GameState] listo en:", get_path())

	# Forzar modo de escalado para que al redimensionar la ventana el contenido crezca/encoga
	var w = get_window()
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	w.content_scale_size = Vector2i(640, 360)

	_locate_factura_manager_manual()
	_load_gamestate()

	# Asegurar que InteractionManager existe en /root para manejar input de interacción
	if get_node_or_null("/root/InteractionManager") == null:
		var im_script = load("res://scripts/InteractionManager.gd")
		if im_script:
			var im = im_script.new()
			im.name = "InteractionManager"
			# Usar call_deferred para evitar error de "Parent node is busy"
			get_tree().get_root().add_child.call_deferred(im)
			print("[GameState] InteractionManager creado en /root (deferred)")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo:
		_toggle_pause_menu()

func _toggle_pause_menu() -> void:
	var scene = get_tree().current_scene
	if scene == null or scene.scene_file_path.find("Menu/") != -1:
		return
	if _pause_menu_instance and is_instance_valid(_pause_menu_instance):
		_pause_menu_instance.queue_free()
		_pause_menu_instance = null
		player_locked = false
		return
	if player_locked:
		return
	var pause_scene = load("res://scenes/Menu/PauseMenu.tscn")
	if pause_scene == null:
		return
	_pause_menu_instance = pause_scene.instantiate()
	if _pause_menu_instance.has_signal("closed"):
		_pause_menu_instance.connect("closed", Callable(self, "_on_pause_closed"))
	var layer = CanvasLayer.new()
	layer.name = "PauseMenuLayer"
	layer.layer = 120
	var root = get_tree().get_root()
	root.add_child(layer)
	layer.add_child(_pause_menu_instance)
	player_locked = true

func _on_pause_closed() -> void:
	_pause_menu_instance = null
	player_locked = false

func reset_to_defaults() -> void:
	money = 0
	unlocked_npcs = {}
	purchased_plots = {}
	minigames_unlocked = {}
	narrative_flags = {}
	investigation_flags = {}
	evidence_flags = {}
	npc_relations = {}
	clues = []
	daily_events_fired = {}
	player_peligro = 0
	npc_arc_state = {}
	abuelo_rescatado = false
	abuelo_chivo = false
	quest_flags = {}
	_pipeline_done_today = false
	noextra_active = false
	player_locked = false
	minigame_active = false
	var tm = get_node_or_null("/root/TimeManager")
	if tm and tm.has_method("set_save_data"):
		tm.set_save_data({"current_day": 1})
	var fm = get_node_or_null("/root/FacturaManager")
	if fm and fm.has_method("set_save_data"):
		fm.set_save_data({})
	var qm = get_node_or_null("/root/QuestManager")
	if qm and qm.has_method("reset"):
		qm.reset()
	var dm = get_node_or_null("/root/DecorationManager")
	if dm and dm.has_method("reset_to_defaults"):
		dm.reset_to_defaults()
	print("[GameState] reset_to_defaults ejecutado")

# -------------------------------------------------------------------
# INICIO DE FACTURA → ABRIR MINIJUEGO DIRECTAMENTE
# -------------------------------------------------------------------
func start_factura(payload: Dictionary, triggered: bool = false) -> void:
	if payload == null or typeof(payload) != TYPE_DICTIONARY:
		push_error("[GameState] start_factura: payload inválido")
		return

	# Asegurar ID
	if not payload.has("id"):
		payload["id"] = _generate_local_id()

	print("[GameState] start_factura: id=%s triggered=%s" % [payload.get("id","?"), triggered])

	emit_signal("factura_queued", payload.duplicate(true))

	if triggered:
		_open_minigame_direct(payload)

# -------------------------------------------------------------------
# NUEVO: ABRIR MINIJUEGO DIRECTAMENTE (sin colas, sin controlador)
# -------------------------------------------------------------------
func _open_minigame_direct(payload: Dictionary) -> void:
	_locate_factura_manager_manual()

	if _fm_cached == null:
		push_error("[GameState] No se encontró FacturaManager")
		return

	if not _fm_cached.has_method("abrir_minijuego_escena"):
		push_error("[GameState] FacturaManager no tiene abrir_minijuego_escena()")
		return

	print("[GameState] Lanzando minijuego 1 con factura:", payload)

	_fm_cached.abrir_minijuego_escena(
		"res://scenes/Minijuegos/RecepcionFactura.tscn",
		payload
	)

	emit_signal("factura_started", payload.duplicate(true))

# -------------------------------------------------------------------
# GESTIÓN CENTRAL DE MINIJUEGOS
# -------------------------------------------------------------------
var _current_minigame: Node = null
var _overlay_mouse_filters: Dictionary = {}
var _interaction_manager_prev_process_input: bool = true
var _disabled_input_nodes: Array = []
var _main_layer_prev_visible: bool = true
var _main_hud_prev_visible: bool = true

var _minigame_result: Dictionary = {}  # Almacenar resultados temporales entre minijuegos
var _starting_minigame := false  # Previene re-entrada concurrente por await
var _minigame_chain: String = ""  # Escena a cargar tras finalizar el minijuego actual

signal minigame_completed_global(scene_path: String)

func start_minigame(scene_path: String, payload: Dictionary = {}) -> void:
	# Cargar e instanciar un minijuego de forma centralizada
	if scene_path == null or scene_path == "":
		push_error("start_minigame: scene_path inválido")
		return
	# Re-entrancy guard: evitar que dos llamadas concurrentes (por await) pisoteen la misma instancia
	if _starting_minigame:
		print("[GameState] start_minigame ya en curso — ignorando llamada concurrente")
		return
	_starting_minigame = true
	if _current_minigame != null:
		print("[GameState] start_minigame: hay un minijuego activo — cerrando para reemplazar")
		# Restaurar overlays/input y eliminar minijuego actual antes de instanciar el nuevo
		_restore_overlays_input()
		if is_instance_valid(_current_minigame):
			var parent = _current_minigame.get_parent()
			_current_minigame.queue_free()
			# esperar un frame para que el queue_free se aplique
			await get_tree().process_frame
			if parent and parent is CanvasLayer and parent.get_child_count() == 0:
				parent.queue_free()
		_current_minigame = null

	var scene = load(scene_path)
	if not scene:
		push_error("No se pudo cargar la escena de minijuego: %s" % scene_path)
		_starting_minigame = false
		return

	var inst = scene.instantiate()
	_current_minigame = inst
	var root = get_tree().get_root()
	# Usar CanvasLayer dedicado para minijuegos para asegurarse de que la UI está encima de HUD/overlays
	var ml: CanvasLayer = root.get_node_or_null("MinigameLayer") as CanvasLayer
	if ml == null:
		ml = CanvasLayer.new()
		ml.name = "MinigameLayer"
		ml.layer = 10000
		root.call_deferred("add_child", ml)
	ml.call_deferred("add_child", inst)
	# Desactivar input de nodos de gameplay (Player) para evitar movimiento con teclado
	_disable_gameplay_input()
	
	# Ocultando la escena principal (main.tscn) mientras dura el minijuego
	var main_layer = root.get_node_or_null("MainLayer") as CanvasLayer
	if main_layer:
		_main_layer_prev_visible = main_layer.visible
		main_layer.visible = false
	
	# También ocultar directamente nodos principales si existen
	var main_hud = root.get_node_or_null("HUD") as CanvasLayer
	if main_hud:
		_main_hud_prev_visible = main_hud.visible
		main_hud.visible = false

	# Intentar asegurar que el minijuego siga procesando mientras el árbol está en pausa
	# Usar set_pause_mode en vez de asignar la propiedad para evitar problemas de tipado.
	if inst.has_method("set_pause_mode"):
		# 2 es PAUSE_MODE_PROCESS
		inst.set_pause_mode(2)
		# Asegurar también que procesa input y frames
		if inst.has_method("set_process"): inst.set_process(true)
		if inst.has_method("set_process_input"): inst.set_process_input(true)

	# Deshabilitar input de overlays que puedan interceptar clicks y marcar minijuego activo
	_disable_overlays_input()
	# En lugar de pausar todo el SceneTree (causa problemas con GUI integradas), desactivar InteractionManager input temporalmente
	var _im := get_node_or_null("/root/InteractionManager")
	if _im != null:
		# guardar estado previo (asumir true por defecto)
		_interaction_manager_prev_process_input = true
		_im.set_process_input(false)
	# marcar minijuego activo
	set_minigame_active(true)

	# Esperar un frame para que la escena ejecute _ready y nodos onready estén disponibles
	await get_tree().process_frame

	# Si el payload incluye una factura, intentar pasarla al minijuego (RecepcionFactura)
	if typeof(payload) == TYPE_DICTIONARY and payload.has("factura"):
		var factura_obj = payload["factura"]
		if factura_obj != null:
			if inst.has_method("set_factura"):
				inst.call_deferred("set_factura", factura_obj.duplicate(true))
			elif inst.has_variable("factura"):
				# Asignar directamente si la instancia expone la variable
				inst.set("factura", factura_obj.duplicate(true))

	# Pasar payload al minijuego si expone set_payload()
	if typeof(payload) == TYPE_DICTIONARY and (payload.has("processed_facturas") or payload.has("stats")):
		if inst.has_method("set_payload"):
			var pf_count = len(payload.get("processed_facturas", []))
			print("[GameState] set_payload -> %s: %d facturas" % [inst.get_class(), pf_count])
			inst.call_deferred("set_payload", payload.duplicate(true))
		else:
			print("[GameState] %s no tiene set_payload" % inst.get_class())

	# Asegurar que los Controls del minijuego aceptan input (defensivo)
	var try_btn: Node = null
	if inst is Control:
		_set_controls_pass(inst)
		# intentar dar focus al primer botón conocido (si existe)
		try_btn = inst.get_node_or_null("ContenedorUI/BtnCampo_Numero")
		if try_btn and try_btn is Control:
			# usar deferred para que el focus se aplique después de que todo esté listo
			try_btn.call_deferred("grab_focus")
			# además, informar al viewport
			if get_viewport() != null and get_viewport().has_method("gui_set_focus_owner"):
				get_viewport().gui_set_focus_owner(try_btn)

	# Conectar señales de finalización si existen (compatibilidad con minijuegos que usan distintos nombres)
	if inst.has_signal("minijuego_completado"):
		var c1 := Callable(self, "_on_minijuego_signal").bind(inst)
		if not inst.is_connected("minijuego_completado", c1):
			inst.connect("minijuego_completado", c1)
	if inst.has_signal("minijuego_finalizado"):
		var c2 := Callable(self, "_on_minijuego_signal").bind(inst)
		if not inst.is_connected("minijuego_finalizado", c2):
			inst.connect("minijuego_finalizado", c2)

	print("[GameState] start_minigame: %s (%d facturas)" % [scene_path.get_file(), len(payload.get("processed_facturas", []))])
	_starting_minigame = false

func _find_nodes_by_predicate(start: Node, pred: Callable) -> Array:
	var results: Array = []
	for child in start.get_children():
		if pred.call(child):
			results.append(child)
		results += _find_nodes_by_predicate(child, pred)
	return results

func _disable_gameplay_input() -> void:
	# Buscar nodos Player y desactivar su input y processing temporalmente
	_disabled_input_nodes.clear()
	var root = get_tree().get_root()
	# búsqueda amplia: nodos con nombre 'player' o tipos CharacterBody2D/KinematicBody2D o script 'Player.gd'
	var players = _find_nodes_by_predicate(root, func(n: Node) -> bool:
		var lname = n.name.to_lower()
		if lname.find("player") >= 0:
			return true
		# engine physics character types
		if typeof(n) == TYPE_OBJECT:
			# 'is' checks
			if n is CharacterBody2D:
				return true
		# check script path
		if n.get_script() != null:
			var spath = str(n.get_script().resource_path)
			if spath.to_lower().find("player.gd") >= 0:
				return true
		return false
	)
	for p in players:
		if is_instance_valid(p):
			var prev_proc = null
			var prev_phy = null
			var prev_pi = null
			if p.has_method("is_processing"):
				prev_proc = p.is_processing()
			if p.has_method("is_physics_processing"):
				prev_phy = p.is_physics_processing()
			if p.has_method("set_process"):
				p.set_process(false)
			if p.has_method("set_physics_process"):
				p.set_physics_process(false)
			if p.has_method("set_process_input"):
				prev_pi = true
				p.set_process_input(false)
			var prev_visible = p.visible
			p.visible = false
			_disabled_input_nodes.append({"node": p, "prev_process": prev_proc, "prev_physics": prev_phy, "prev_process_input": prev_pi, "prev_visible": prev_visible})


func start_minigame_from_payload(payload: Dictionary) -> void:
	# Helper para conectar AreaTriggers que emiten payloads con key "scene"
	if payload == null or typeof(payload) != TYPE_DICTIONARY:
		push_error("start_minigame_from_payload: payload inválido")
		return
	var scene_path := str(payload.get("scene", ""))
	if scene_path == "":
		push_error("start_minigame_from_payload: payload no incluye 'scene' key")
		return
	start_minigame(scene_path, payload)

func set_minigame_result(result: Dictionary) -> void:
	# Almacenar resultados del minijuego anterior (ej. facturas compiladas de RecepcionFactura)
	_minigame_result = result.duplicate(true)
	print("[GameState] set_minigame_result: %d facturas, success=%s" % [len(_minigame_result.get("processed_facturas", [])), _minigame_result.get("success", false)])

func get_minigame_result() -> Dictionary:
	# Devuelve una copia del resultado temporal entre minijuegos
	return _minigame_result.duplicate(true)

func _on_minijuego_completado(inst: Node) -> void:
	# Backwards-compatible simple completion (no payload)
	_on_minijuego_signal(inst)

func _on_minijuego_signal(minigame_inst, ... args) -> void:
	# Compatibilidad: args may contain (factura_actualizada:Dictionary, siguiente_minijuego:String) or be empty
	# También soportar llamadas antiguas donde solo se emitía un payload Dictionary: emit_signal("minijuego_completado", payload)
	var args_list := args.duplicate()
	if typeof(minigame_inst) == TYPE_DICTIONARY:
		# Nueva señal: payload va como primer arg, instancia real está en args[0] (.bind)
		var payload_only = minigame_inst.duplicate(true)
		if args.size() > 0 and typeof(args[0]) != TYPE_DICTIONARY:
			minigame_inst = args[0]
		else:
			minigame_inst = null
		args_list = [payload_only]
	var _scene = ""; if minigame_inst and minigame_inst.get_scene_file_path() != "": _scene = minigame_inst.get_scene_file_path().get_file()
	print("[GameState] minijuego completado: %s args=%d" % [_scene, args_list.size()])
	
	# Identificar qué minijuego se completó
	var minigame_scene_path = ""
	if minigame_inst and minigame_inst.get_scene_file_path() != "":
		minigame_scene_path = minigame_inst.get_scene_file_path()
	
	# Forward result to FacturaManager if payload included
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("_on_minijuego_finalizado"):
		# If args_list[0] is a dictionary, assume it's factura_actualizada
		if args_list.size() >= 1 and typeof(args_list[0]) == TYPE_DICTIONARY:
			var factura_actualizada = args_list[0]
			var siguiente = ""
			if args_list.size() >= 2 and typeof(args_list[1]) == TYPE_STRING:
				siguiente = args_list[1]
			# Call FacturaManager handler
			fm._on_minijuego_finalizado(factura_actualizada, siguiente)

	# Si _minigame_result sigue vacío, extraerlo del payload de la señal
	if _minigame_result.is_empty() and args_list.size() >= 1 and typeof(args_list[0]) == TYPE_DICTIONARY:
		_minigame_result = args_list[0].duplicate(true)

	# Limpiar minijuego y reanudar
	# Restaurar estados de overlays antes de quitar la instancia para garantizar input correcto
	_restore_overlays_input()
	# Restaurar nodos de gameplay que se deshabilitaron
	for d in _disabled_input_nodes:
		if d.has("node") and is_instance_valid(d["node"]):
			var nd = d["node"]
			if d.has("prev_process_input") and nd.has_method("set_process_input") and d["prev_process_input"] != null:
				nd.set_process_input(d["prev_process_input"])
			if d.has("prev_process") and nd.has_method("set_process") and d["prev_process"] != null:
				nd.set_process(d["prev_process"])
			if d.has("prev_physics") and nd.has_method("set_physics_process") and d["prev_physics"] != null:
				nd.set_physics_process(d["prev_physics"])
			if d.has("prev_visible"):
				nd.visible = d["prev_visible"]
	_disabled_input_nodes.clear()

	if minigame_inst and is_instance_valid(minigame_inst):
		# Desconectar señales antes de liberar para evitar doble emisión
		if minigame_inst.has_signal("minijuego_completado"):
			var c1 := Callable(self, "_on_minijuego_signal").bind(minigame_inst)
			if minigame_inst.is_connected("minijuego_completado", c1):
				minigame_inst.disconnect("minijuego_completado", c1)
		if minigame_inst.has_signal("minijuego_finalizado"):
			var c2 := Callable(self, "_on_minijuego_signal").bind(minigame_inst)
			if minigame_inst.is_connected("minijuego_finalizado", c2):
				minigame_inst.disconnect("minijuego_finalizado", c2)
		# intentar obtener su padre CanvasLayer para limpieza
		var parent = minigame_inst.get_parent()
		minigame_inst.queue_free()
		# si el padre es MinigameLayer y está vacío después, limpiarlo
		if parent and parent is CanvasLayer and parent.get_name() == "MinigameLayer":
			# dar un frame para que el queue_free aplique
			await get_tree().process_frame
			if parent.get_child_count() == 0:
				parent.queue_free()
	_current_minigame = null
	# Restaurar estado del InteractionManager en lugar de despausar todo el SceneTree
	var _im := get_node_or_null("/root/InteractionManager")
	if _im != null:
		_im.set_process_input(_interaction_manager_prev_process_input)
		_interaction_manager_prev_process_input = true

	# Cerrar pausa si estaba abierta al terminar minijuego
	if _pause_menu_instance and is_instance_valid(_pause_menu_instance):
		_pause_menu_instance.queue_free()
		_pause_menu_instance = null

	# Restaurar visibilidad de capas principales ocultadas durante minijuego
	var root = get_tree().get_root()
	var main_layer = root.get_node_or_null("MainLayer") as CanvasLayer
	if main_layer != null:
		main_layer.visible = _main_layer_prev_visible
	var main_hud = root.get_node_or_null("HUD") as CanvasLayer
	if main_hud != null:
		main_hud.visible = _main_hud_prev_visible

	set_minigame_active(false)

	# Avanzar facturas por el pipeline (acumulación para CierreContable)
	_advance_facturas_through_pipeline(minigame_scene_path)

	# Lanzar siguiente minijuego según el flujo
	var tm = get_node_or_null("/root/TimeManager")
	var semana := 1
	var dia_semana := 0
	if tm != null and tm.has_method("week_number"):
		semana = tm.week_number()
		dia_semana = tm.day_of_week()  # 0=lun, 4=vie
	var es_viernes := (dia_semana == 4)

	if "RecepcionFactura" in minigame_scene_path and _minigame_result.size() > 0:
		print("[GameState] RecepcionFactura -> Balance.tscn")
		var next_payload: Dictionary = {
			"processed_facturas": _minigame_result.get("processed_facturas", []),
			"stats": _minigame_result.get("stats", {})
		}
		_minigame_result = {}
		await get_tree().create_timer(0.5).timeout
		start_minigame("res://scenes/Minijuegos/Balance.tscn", next_payload)

	elif "Balance" in minigame_scene_path and _minigame_result.has("success"):
		print("[GameState] Balance -> CuentasContables.tscn")
		var payload = _minigame_result.duplicate(true)
		_minigame_result = {}
		await get_tree().create_timer(0.5).timeout
		start_minigame("res://scenes/Minijuegos/CuentasContables.tscn", payload)

	elif "CuentasContables" in minigame_scene_path and _minigame_result.has("success"):
		print("[GameState] CuentasContables -> ClasificacionIva.tscn")
		var payload = _minigame_result.duplicate(true)
		_minigame_result = {}
		await get_tree().create_timer(0.5).timeout
		start_minigame("res://scenes/Minijuegos/ClasificacionIva.tscn", payload)

	elif "ClasificacionIva" in minigame_scene_path:
		print("[GameState] ClasificacionIva -> ConciliacionBancaria.tscn")
		var payload = _minigame_result.duplicate(true)
		_minigame_result = {}
		await get_tree().create_timer(0.5).timeout
		start_minigame("res://scenes/Minijuegos/ConciliacionBancaria.tscn", payload)

	elif "ConciliacionBancaria" in minigame_scene_path:
		print("[GameState] ConciliacionBancaria -> Inventario.tscn")
		var payload = _minigame_result.duplicate(true)
		_minigame_result = {}
		await get_tree().create_timer(0.5).timeout
		start_minigame("res://scenes/Minijuegos/Inventario.tscn", payload)

	elif "Inventario" in minigame_scene_path:
		# MJ6 — evaluar si es viernes para impuestos/nominas
		if es_viernes:
			if semana in [3, 6, 9, 12]:
				print("[GameState] Inventario -> Impuestos.tscn")
				var payload = _minigame_result.duplicate(true)
				_minigame_result = {}
				await get_tree().create_timer(0.5).timeout
				start_minigame("res://scenes/Minijuegos/Impuestos.tscn", payload)
			else:
				print("[GameState] Inventario -> Nominas.tscn (viernes sin impuestos)")
				var payload = _minigame_result.duplicate(true)
				_minigame_result = {}
				await get_tree().create_timer(0.5).timeout
				start_minigame("res://scenes/Minijuegos/Nominas.tscn", payload)
		else:
			_pipeline_done_today = true
			emit_signal("pipeline_done_changed", true)
			print("[GameState] Inventario completado -> volviendo al mapa")

	elif "Impuestos" in minigame_scene_path:
		# Tras Impuestos siempre va Nominas (todos los viernes de impuestos)
		print("[GameState] Impuestos -> Nominas.tscn")
		var payload = _minigame_result.duplicate(true)
		_minigame_result = {}
		await get_tree().create_timer(0.5).timeout
		start_minigame("res://scenes/Minijuegos/Nominas.tscn", payload)

	elif "CierreContable" in minigame_scene_path:
		_pipeline_done_today = true
		emit_signal("pipeline_done_changed", true)
		print("[GameState] CierreContable completado -> volviendo al mapa principal")
		_minigame_result = {}

	elif "Nominas" in minigame_scene_path:
		if semana == 12 and es_viernes:
			# Semana 12: tras nominas, lanzar CierreContable con datos acumulados
			print("[GameState] Nominas (semana 12) -> CierreContable.tscn")
			var fm2 = get_node_or_null("/root/FacturaManager")
			var acumuladas: Array = []
			if fm2 != null and fm2.has_method("get_stage"):
				acumuladas = fm2.get_stage("para_cierre").duplicate(true)
			_minigame_result = {}
			var payload = {"processed_facturas": acumuladas, "success": true}
			set_minigame_result(payload)
			await get_tree().create_timer(0.5).timeout
			start_minigame("res://scenes/Minijuegos/CierreContable.tscn", payload)
		else:
			_pipeline_done_today = true
			emit_signal("pipeline_done_changed", true)
			print("[GameState] Nominas completado -> volviendo al mapa")
			_minigame_result = {}

	elif "Auditoria" in minigame_scene_path:
		_pipeline_done_today = true
		emit_signal("pipeline_done_changed", true)
		print("[GameState] Auditoria completado -> volviendo al mapa principal")
		_minigame_result = {}

	else:
		emit_signal("minigame_completed_global", minigame_scene_path)

	# Narrative chain: after Confrontacion, load Creditos if chained
	if _minigame_chain != "":
		var chain_target = _minigame_chain
		_minigame_chain = ""
		await get_tree().create_timer(0.3).timeout
		start_minigame(chain_target)

func _advance_facturas_through_pipeline(path: String = "") -> void:
	var fm = get_node_or_null("/root/FacturaManager")
	if fm == null or not fm.has_method("advance_through_pipeline"):
		return
	var facturas = _minigame_result.get("processed_facturas", [])
	if facturas.is_empty():
		return
	var mj_name = "RecepcionFactura"
	if "Balance" in path: mj_name = "Balance"
	elif "CuentasContables" in path: mj_name = "CuentasContables"
	elif "ClasificacionIva" in path: mj_name = "ClasificacionIva"
	elif "ConciliacionBancaria" in path: mj_name = "ConciliacionBancaria"
	elif "Inventario" in path: mj_name = "Inventario"
	elif "Impuestos" in path: mj_name = "Impuestos"
	elif "Nominas" in path: mj_name = "Nominas"
	elif "CierreContable" in path: mj_name = "CierreContable"
	elif "Auditoria" in path: mj_name = "Auditoria"
	for f in facturas:
		if typeof(f) == TYPE_DICTIONARY and f.has("id"):
			fm.advance_through_pipeline(f, mj_name)
	print("[GameState] Pipeline avanzado: %d facturas desde %s" % [len(facturas), mj_name])

# -------------------------------------------------------------------
# LOCALIZAR FACTURAMANAGER
# -------------------------------------------------------------------
func _locate_factura_manager_manual() -> void:
	if factura_manager_path != null:
		var fm: Node = get_node_or_null(factura_manager_path)
		if fm != null and is_instance_valid(fm):
			_fm_cached = fm
			print("[GameState] FacturaManager localizado:", fm.get_path())
			return

	# Búsqueda global
	var found: Node = _find_node_in_tree_by_name("FacturaManager")
	if found != null:
		_fm_cached = found
		print("[GameState] FacturaManager localizado por búsqueda global:", found.get_path())
		return

	print("[GameState] FacturaManager no localizado")

func _find_node_in_tree_by_name(search_name: String) -> Node:
	var root: Node = get_tree().get_root()
	var stack: Array = [root]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n.name == search_name:
			return n
		for child in n.get_children():
			stack.append(child)
	return null

# -------------------------------------------------------------------
# UTILIDADES
# -------------------------------------------------------------------
func _disable_overlays_input() -> void:
	# Recorrer hijos del root y establecer mouse_filter = IGNORE para Controls
	var root = get_tree().get_root()
	if root == null:
		return
	_overlay_mouse_filters.clear()
	for child in root.get_children():
		_disable_node_recursive(child)
	# Debug
	print("[GameState] Overlays input disabled. Stored:", _overlay_mouse_filters.keys())

func _restore_overlays_input() -> void:
	# Restaurar los mouse_filter guardados
	var root = get_tree().get_root()
	if root == null:
		return
	for path in _overlay_mouse_filters.keys():
		var node = root.get_node_or_null(path)
		if node and node is Control:
			node.mouse_filter = int(_overlay_mouse_filters[path])
	# limpiar registro
	_overlay_mouse_filters.clear()
	print("[GameState] Overlays input restored")

func _disable_node_recursive(node: Node) -> void:
	if node == null:
		return
	if node.get_name() == "MinigameLayer":
		return
	if node.get_name() == "DebugConsole":
		return
	if node is Control:
		var key = node.get_path()
		# Only store once
		if not _overlay_mouse_filters.has(key):
			_overlay_mouse_filters[key] = node.mouse_filter
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Recurse into children
	for child in node.get_children():
		_disable_node_recursive(child)

func _set_controls_pass(node: Node) -> void:
	# Forzar mouse_filter PASS en un arbol de Controls (para asegurar que la UI del minijuego reciba eventos)
	# pero respetar IGNORE (nodos puramente visuales)
	if node == null:
		return
	if node is Control and node.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		node.mouse_filter = Control.MOUSE_FILTER_PASS
	for child in node.get_children():
		_set_controls_pass(child)

func _generate_local_id() -> String:
	var id = str(Time.get_ticks_msec()) + "-" + str(randi() & 0xFFFF)
	return "F-" + id

# -------------------------------------------------------------------
# RECOMPENSAS Y EVENTOS DIARIOS
# -------------------------------------------------------------------
func award_money(amount: float) -> void:
	var player = _find_node_in_tree_by_name("Player")
	if player != null and player.has_method("add_money"):
		player.add_money(amount)
		print("[GameState] Dinero otorgado al jugador:", amount)
	else:
		print("[GameState] No se encontró Player para otorgar dinero")
	# Sumar a GameState money y guardar
	money += int(amount)
	_save_global()
	emit_signal("money_changed", money)
	print("[GameState] Total money actualizado:", money)

func spend_money(amount: int) -> bool:
	if amount <= 0:
		print("[GameState] spend_money llamado con amount inválido:", amount)
		return false
	# Comprobar fondos
	if money >= amount:
		var player = _find_node_in_tree_by_name("Player")
		if player != null and player.has_method("spend_money"):
			player.spend_money(amount)
		elif player != null and player.has_method("add_money"):
			# Si no hay spend_money, usar add_money con valor negativo
			player.add_money(-amount)
		money -= int(amount)
		_save_global()
		emit_signal("money_changed", money)
		print("[GameState] Dinero descontado:", amount, "-> total:", money)
		return true
	else:
		print("[GameState] Fondos insuficientes, requested:", amount, "available:", money)
		return false

func get_unlocked_minigame_count() -> int:
	var count := 0
	for key in minigames_unlocked:
		if minigames_unlocked[key] == true:
			count += 1
	return max(count, 1)

func is_minigame_unlocked(mj_name: String) -> bool:
	return minigames_unlocked.get(mj_name, false)

func unlock_minigame(mj_name: String) -> void:
	minigames_unlocked[mj_name] = true
	_save_global()
	print("[GameState] Minijuego desbloqueado:", mj_name)

func set_minigame_active(active: bool) -> void:
	if minigame_active != active:
		minigame_active = active
		emit_signal("minigame_active_changed", active)
		print("[GameState] minigame_active:", active)

func on_day_advanced(day: int) -> void:
	_pipeline_done_today = false
	emit_signal("pipeline_done_changed", false)
	var player = _find_node_in_tree_by_name("Player")
	if player != null and player.has_method("save_player"):
		player.save_player()
	_save_global()
	print("[GameState] on_day_advanced ejecutado para día:", day)
