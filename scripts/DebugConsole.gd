extends CanvasLayer

# Debug Console — se abre con F12
# Comandos guardados en AGENTS.md

const LIBRO_DIARIO = preload("res://scripts/LibroDiario.gd")

var _is_open: bool = false
var _panel: Panel = null
var _input: LineEdit = null
var _history: RichTextLabel = null
var _command_history: Array = []
var _history_index: int = -1

const BG_COLOR := Color8(20, 20, 30, 220)
const TEXT_COLOR := Color8(200, 220, 255)
const CMD_COLOR := Color8(80, 255, 120)
const ERR_COLOR := Color8(255, 80, 80)
const INFO_COLOR := Color8(100, 180, 255)

func _ready() -> void:
	layer = 99999
	visible = false
	name = "DebugConsole"
	process_mode = PROCESS_MODE_ALWAYS
	_build_ui()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F12:
		toggle()
		get_viewport().set_input_as_handled()
	if _is_open and event is InputEventKey and event.pressed:
		if event.keycode == KEY_UP:
			_history_up()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_DOWN:
			_history_down()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()

func toggle() -> void:
	if _is_open:
		close()
	else:
		open()

func open() -> void:
	_is_open = true
	visible = true
	if _input != null:
		_input.clear()
		_input.grab_focus()
		_history_index = -1

func close() -> void:
	_is_open = false
	visible = false
	if _input != null:
		_input.release_focus()

func _build_ui() -> void:
	_panel = get_node_or_null("Panel") as Panel
	if _panel == null:
		return
	var vbox = _panel.get_node_or_null("VBox") as VBoxContainer
	_history = _panel.get_node_or_null("VBox/History") as RichTextLabel
	_input = _panel.get_node_or_null("Input") as LineEdit
	if _history == null or _input == null:
		return
	if _input.is_connected("text_submitted", Callable(self, "_on_command")) == false:
		_input.connect("text_submitted", Callable(self, "_on_command"))
	var close_btn = _panel.get_node_or_null("CloseBtn") as Button
	if close_btn and not close_btn.is_connected("pressed", Callable(self, "close")):
		close_btn.connect("pressed", Callable(self, "close"))
	# Aplicar estilo al panel
	var sb := StyleBoxFlat.new()
	sb.bg_color = BG_COLOR
	sb.set_corner_radius_all(6)
	_panel.add_theme_stylebox_override("panel", sb)
	_log("Bienvenido a la consola de debug. Escribe /ayuda para ver comandos.", INFO_COLOR)

func _on_command(text: String) -> void:
	if text.strip_edges() == "":
		return
	_command_history.append(text)
	_history_index = -1
	_input.clear()

	_log("> " + text, CMD_COLOR)

	var parts := text.split(" ", false)
	var cmd := parts[0].to_lower()
	var args := parts.slice(1)

	match cmd:
		"/ayuda", "/help":
			_show_help()
		"/dia":
			_cmd_day(args)
		"/dinero":
			_cmd_money(args)
		"/dar":
			_cmd_give(args)
		"/desbloquear":
			_cmd_unlock(args)
		"/facturas":
			_cmd_facturas(args)
		"/semana":
			_cmd_week(args)
		"/ahora":
			_cmd_now()
		"/total":
			_cmd_total()
		"/libro":
			LIBRO_DIARIO.show()
		"/noextra":
			_cmd_noextra()
		"/reset":
			_cmd_reset()
		"/saltarasabado":
			_cmd_saltar_a_sabado()
		"/saltardomingo":
			_cmd_saltar_a_domingo()
		"/narrativatest":
			_cmd_narrative_test()
		"/finaltest":
			_cmd_final_test()
		"/mesatest":
			_cmd_mesa_test()
		_:
			_log("Comando no reconocido: " + cmd + ". Usa /ayuda", ERR_COLOR)

func _show_help() -> void:
	_log("--- COMANDOS DISPONIBLES ---", INFO_COLOR)
	_log("  /dia N          — Salta al día N", TEXT_COLOR)
	_log("  /dinero N       — Establece el dinero en N€", TEXT_COLOR)
	_log("  /dar N          — Añade N€ al saldo actual", TEXT_COLOR)
	_log("  /desbloquear todo — Desbloquea todos los minijuegos", TEXT_COLOR)
	_log("  /desbloquear MJ — Desbloquea un minijuego (ej: Balance)", TEXT_COLOR)
	_log("  /facturas N     — Genera N facturas ahora", TEXT_COLOR)
	_log("  /semana N       — Salta al día correspondiente a semana N", TEXT_COLOR)
	_log("  /ahora          — Muestra estado actual (día, mes, trimestre)", TEXT_COLOR)
	_log("  /total          — Muestra resumen: facturas, dinero, MJ", TEXT_COLOR)
	_log("  /libro          — Muestra el Libro Diario con todas las facturas", TEXT_COLOR)
	_log("  /noextra        — Activa/desactiva facturas extra de NPCs (Don Emilio)", TEXT_COLOR)
	_log("  /reset          — Reinicia la partida (borra saves y resetea singletons)", TEXT_COLOR)
	_log("  /ayuda          — Muestra esta ayuda", TEXT_COLOR)
	_log("  /saltarasabado  — Salta al próximo sábado (narrativa)", TEXT_COLOR)
	_log("  /saltardomingo  — Salta al próximo domingo (investigación)", TEXT_COLOR)
	_log("  /narrativatest  — Completa semana y salta al sábado", TEXT_COLOR)
	_log("  /finaltest      — Salta al viernes de la semana 12", TEXT_COLOR)
	_log("  /mesatest       — Salta al sábado semana 12 con todas las pistas y desbloqueos", TEXT_COLOR)

func _cmd_day(args: Array) -> void:
	if args.is_empty() or not args[0].is_valid_int():
		_log("Uso: /dia N (ej: /dia 15)", ERR_COLOR)
		return
	var new_day: int = max(1, int(args[0]))
	var tm = get_node_or_null("/root/TimeManager")
	if tm != null:
		tm.current_day = new_day
		_log("Día cambiado a: %d" % new_day, INFO_COLOR)
		_cmd_now()
		var sm = get_node_or_null("/root/SaveManager")
		if sm != null: sm.save_game()
	else:
		_log("TimeManager no disponible", ERR_COLOR)

func _cmd_money(args: Array) -> void:
	if args.is_empty() or not args[0].is_valid_int():
		_log("Uso: /dinero N (ej: /dinero 5000)", ERR_COLOR)
		return
	var amount: int = max(0, int(args[0]))
	var gs = get_node_or_null("/root/GameState")
	if gs != null:
		gs.money = amount
		gs.emit_signal("money_changed", amount)
		gs._save_global()
		_log("Dinero establecido a: %d€" % amount, INFO_COLOR)
	else:
		_log("GameState no disponible", ERR_COLOR)

func _cmd_give(args: Array) -> void:
	if args.is_empty() or not args[0].is_valid_int():
		_log("Uso: /dar N (ej: /dar 1000)", ERR_COLOR)
		return
	var amount: int = int(args[0])
	var gs = get_node_or_null("/root/GameState")
	if gs != null:
		gs.award_money(amount)
		_log("Añadidos %d€. Total: %d€" % [amount, gs.money], INFO_COLOR)
	else:
		_log("GameState no disponible", ERR_COLOR)

func _cmd_unlock(args: Array) -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs == null:
		_log("GameState no disponible", ERR_COLOR)
		return
	if args.is_empty():
		_log("Uso: /desbloquear todo | /desbloquear MJ", ERR_COLOR)
		return
	if args[0].to_lower() == "todo" or args[0].to_lower() == "all":
		var todos := ["Balance", "CuentasContables", "ClasificacionIva", "ConciliacionBancaria",
					  "Inventario", "Impuestos", "Nominas", "CierreContable", "Auditoria"]
		for mj in todos:
			gs.unlock_minigame(mj)
		_log("Todos los minijuegos desbloqueados.", INFO_COLOR)
	else:
		var mj_name: String = args[0]
		gs.unlock_minigame(mj_name)
		_log("Minijuego desbloqueado: %s" % mj_name, INFO_COLOR)

func _cmd_facturas(args: Array) -> void:
	if args.is_empty() or not args[0].is_valid_int():
		_log("Uso: /facturas N (ej: /facturas 10)", ERR_COLOR)
		return
	var count: int = max(0, int(args[0]))
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("add_extra_invoices_to_pipeline"):
		var day := 0
		var tm = get_node_or_null("/root/TimeManager")
		if tm != null: day = tm.current_day
		var generated = fm.add_extra_invoices_to_pipeline(count, day)
		_log("Generadas %d facturas nuevas en el pipeline." % generated, INFO_COLOR)
	else:
		_log("FacturaManager no disponible", ERR_COLOR)

func _cmd_week(args: Array) -> void:
	if args.is_empty() or not args[0].is_valid_int():
		_log("Uso: /semana N (ej: /semana 10)", ERR_COLOR)
		return
	var week: int = max(1, int(args[0]))
	var target_day: int = (week - 1) * 7 + 1
	_cmd_day([str(target_day)])

func _cmd_now() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	if tm == null:
		_log("TimeManager no disponible", ERR_COLOR)
		return
	var dia: int = tm.current_day
	var dow: int = tm.day_of_week()
	var week: int = tm.week_number()
	var quarter: int = tm.quarter_number()
	var month_idx: int = mini(week - 1, 11)
	var months := ["Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
				   "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"]
	var days := ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"]
	_log("Día %d — %s — Semana %d — Mes %s (%s) — Trimestre %d" % [
		dia, days[dow], week, months[month_idx], months[month_idx], quarter
	], INFO_COLOR)

func _cmd_total() -> void:
	var fm = get_node_or_null("/root/FacturaManager")
	var gs = get_node_or_null("/root/GameState")
	var tm = get_node_or_null("/root/TimeManager")

	var total_facturas := 0
	var pipeline_counts := ""
	if fm != null:
		total_facturas = fm.get_all_facturas_as_array().size()
		var stage_names := ["por_validar", "validados", "clasificados", "con_cuentas",
						   "con_iva", "conciliados", "inventariados", "con_impuestos",
						   "con_nominas", "para_cierre", "auditados"]
		var counts := []
		for s in stage_names:
			counts.append(str(fm.get_stage(s).size()))
		pipeline_counts = "Pipeline: " + " → ".join(counts)

	var money := 0
	var mj_unlocked := 0
	var mj_list := ""
	if gs != null:
		money = gs.money
		mj_unlocked = gs.get_unlocked_minigame_count()
		var names := []
		for k in gs.minigames_unlocked:
			if gs.minigames_unlocked[k]:
				names.append(k)
		mj_list = "MJ: " + ", ".join(names) if names.size() > 0 else "MJ: ninguno"

	var day_info := ""
	if tm != null:
		day_info = "Día %d" % tm.current_day

	_log("%s | Facturas: %d | Dinero: %d€ | MJ desbloqueados: %d" % [day_info, total_facturas, money, mj_unlocked], INFO_COLOR)
	_log(pipeline_counts, TEXT_COLOR)
	_log(mj_list, TEXT_COLOR)

func _log(msg: String, color: Color = TEXT_COLOR) -> void:
	if _history == null:
		return
	var r := int(color.r8)
	var g := int(color.g8)
	var b := int(color.b8)
	_history.append_text("[color=#%02x%02x%02x]%s[/color]\n" % [r, g, b, msg])
	_history.scroll_to_line(_history.get_line_count() - 1)

func _cmd_noextra() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs == null:
		_log("GameState no disponible", ERR_COLOR)
		return
	gs.noextra_active = not gs.noextra_active
	var state: String = "ACTIVADO" if gs.noextra_active else "DESACTIVADO"
	_log("NOEXTRA %s — Las facturas extra de NPCs no se generarán al dormir." % state, INFO_COLOR)
	if gs.has_signal("noextra_changed"):
		gs.emit_signal("noextra_changed", gs.noextra_active)

func _cmd_reset() -> void:
	_log("Reiniciando partida...", INFO_COLOR)

	var dir = DirAccess.open("user://")
	if dir:
		if dir.file_exists("savegame.json"):
			dir.remove("savegame.json")
			_log("savegame.json borrado.", TEXT_COLOR)
		if dir.file_exists("player.json"):
			dir.remove("player.json")
			_log("player.json borrado.", TEXT_COLOR)

	var gs = get_node_or_null("/root/GameState")
	if gs:
		gs.unlocked_npcs = {}
		gs.money = 0
		gs.purchased_plots = {}
		gs.minigames_unlocked = {}
		gs.noextra_active = false
		_log("GameState reiniciado.", TEXT_COLOR)
		var im = get_node_or_null("/root/InteractionManager")
		if im:
			im.queue_free()

	var tm = get_node_or_null("/root/TimeManager")
	if tm:
		tm.current_day = 1
		_log("TimeManager reiniciado (día 1).", TEXT_COLOR)

	var fm = get_node_or_null("/root/FacturaManager")
	if fm:
		fm._facturas = {}
		fm._inventario_data = {}
		fm._historial_fifo = []
		fm._impuestos_data = {}
		fm._auditoria_data = {}
		fm._pipeline_stages = {
			"por_validar": [], "validados": [], "clasificados": [],
			"con_cuentas": [], "con_iva": [], "conciliados": [],
			"inventariados": [], "con_impuestos": [], "con_nominas": [],
			"para_cierre": [], "auditados": []
		}
		_log("FacturaManager reiniciado.", TEXT_COLOR)

	var nm = get_node_or_null("/root/NPCManager")
	if nm:
		nm.npc_list = []
		nm.solar_list = []
		_log("NPCManager reiniciado.", TEXT_COLOR)

	var fm2 = get_node_or_null("/root/FacturaManager")
	if fm2 and fm2.has_method("generate_daily_invoices"):
		var gen_count = fm2.generate_daily_invoices(1, 1, 0)
		_log("Generadas %d facturas del día 1." % gen_count, TEXT_COLOR)

	_log("Partida reiniciada. Recargando escena...", INFO_COLOR)
	get_tree().reload_current_scene()

func _avanzar_tiempo(nuevo_dia: int) -> void:
	var tm = get_node_or_null("/root/TimeManager")
	var gs = get_node_or_null("/root/GameState")
	if tm == null:
		return
	tm.current_day = nuevo_dia
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("generate_daily_invoices") and tm.is_weekday():
		var mj_unlocked = gs.get_unlocked_minigame_count() if gs != null else 1
		var npcs_extra = gs.get_total_extra_invoices() if gs != null else 0
		fm.generate_daily_invoices(nuevo_dia, max(1, mj_unlocked), npcs_extra)
	tm.emit_signal("day_advanced", nuevo_dia)
	var sm = get_node_or_null("/root/SaveManager")
	if sm != null: sm.save_game()

func _cmd_saltar_a_sabado() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	if tm == null:
		_log("TimeManager no disponible", ERR_COLOR)
		return
	var dow = tm.day_of_week()
	var dias_faltan = (5 - dow + 7) % 7
	if dias_faltan == 0:
		_log("Ya es sábado (día %d). Ve a la oficina." % tm.current_day, INFO_COLOR)
		return
	var target = tm.current_day + dias_faltan
	_avanzar_tiempo(target)
	_log("Saltado al sábado — Día %d, Semana %d" % [target, tm.week_number()], INFO_COLOR)

func _cmd_saltar_a_domingo() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	if tm == null:
		_log("TimeManager no disponible", ERR_COLOR)
		return
	var dow = tm.day_of_week()
	var dias_faltan = (6 - dow + 7) % 7
	if dias_faltan == 0:
		_log("Ya es domingo (día %d). Ve a la oficina." % tm.current_day, INFO_COLOR)
		return
	var target = tm.current_day + dias_faltan
	_avanzar_tiempo(target)
	_log("Saltado al domingo — Día %d, Semana %d" % [target, tm.week_number()], INFO_COLOR)

func _cmd_narrative_test() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	var gs = get_node_or_null("/root/GameState")
	if tm == null or gs == null:
		_log("TimeManager o GameState no disponible", ERR_COLOR)
		return
	var week = tm.week_number()
	var dow = tm.day_of_week()
	var lunes = tm.current_day - dow
	var viernes = lunes + 4
	if dow > 4:
		# Ya pasó viernes, ir a semana próxima
		lunes = tm.current_day + (7 - dow)
		viernes = lunes + 4
	elif dow == 4:
		viernes = tm.current_day
	# Avanzar al viernes (genera facturas)
	_avanzar_tiempo(viernes)
	_log("Narrative test: Viernes — Día %d, Semana %d" % [tm.current_day, tm.week_number()], INFO_COLOR)
	# Avanzar al sábado
	var sabado = tm.current_day + 1
	_avanzar_tiempo(sabado)
	_log("→ Saltado al sábado. Ve a la oficina y pulsa Espacio en el teléfono.", INFO_COLOR)

func _cmd_final_test() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	var gs = get_node_or_null("/root/GameState")
	if tm == null or gs == null:
		_log("TimeManager o GameState no disponible", ERR_COLOR)
		return
	var dia_semana12 = (11 * 7) + 5  # viernes semana 12 = día 82
	_avanzar_tiempo(dia_semana12)
	# Desbloquear todos los MJs y NPCs para que el pipeline funcione
	var todos_mj := ["Balance", "CuentasContables", "ClasificacionIva", "ConciliacionBancaria",
					  "Inventario", "Impuestos", "Nominas", "CierreContable", "Auditoria"]
	for mj in todos_mj:
		gs.unlock_minigame(mj)
	for i in range(1, 12):
		gs.narrative_flags["week_" + str(i)] = true
		gs.investigation_flags["week_" + str(i)] = true
	_log("Final test: Día %d, Semana %d, Viernes. Todo desbloqueado." % [tm.current_day, tm.week_number()], INFO_COLOR)
	var sm = get_node_or_null("/root/SaveManager")
	if sm != null: sm.save_game()

func _cmd_mesa_test() -> void:
	var tm = get_node_or_null("/root/TimeManager")
	var gs = get_node_or_null("/root/GameState")
	if tm == null or gs == null:
		_log("TimeManager o GameState no disponible", ERR_COLOR)
		return
	# Saltar al sábado de la semana 12 (día 83)
	var dia_sab12 = (11 * 7) + 6
	tm.current_day = dia_sab12
	# Desbloquear todos los MJs
	var todos_mj := ["Balance", "CuentasContables", "ClasificacionIva", "ConciliacionBancaria",
					  "Inventario", "Impuestos", "Nominas", "CierreContable", "Auditoria"]
	for mj in todos_mj:
		gs.unlock_minigame(mj)
	# Desbloquear toda la narrativa (sábados + domingos)
	for i in range(1, 12):
		gs.narrative_flags["week_" + str(i)] = true
		gs.investigation_flags["week_" + str(i)] = true
	# Poner todas las pistas (evidence_flags y clues array)
	var clues_text := [
		"Recibo del tío abuelo con anotación: referencia a remito 2147 y la palabra 'pan'.",
		"Antonio es evasivo pero deja entrever que el número 2147 aparece en múltiples proveedores. Sabe más de lo que cuenta.",
		"Fragmento de cuenta parcial encontrado en una taza; posible vínculo con P-042 y entregas a la panadería.",
		"Factura sospechosa con IVA 0% y nota 'fondo común' en la pastelería de Sara. Ella prefiere investigar antes de actuar.",
		"Carlos proporciona albaranes de sus rutas con algunas correcciones manuscritas. Parece colaborar sin reservas.",
		"Rumor sobre movimientos no conciliados. Un almacén vinculado a la ferretería local aparece como punto intermedio en registros municipales.",
		"Lote en Granja El Roble con sello de salida anterior a la recepción. El operario Miguel podría haber recibido instrucciones de ajustar fechas.",
		"Secuencia 07-2147-309 descubierta en carta de Julia. Patrón numérico que conecta documentos de distintas semanas.",
		"Recibo 112 marcado como 'fondo común' con beneficiario parcial. Lista confidencial de beneficiarios incluye empleados y proyectos comunitarios.",
		"Etiqueta con sello intracomunitario EXPORT y código 07-2147-A. Referencia a PUERTO 04. La red podría tener conexiones internacionales.",
		"Rastro digital confirma que los envíos pasan por el almacén de la ferretería local. Códigos 07-2147-A y M-309-07 verificados en metadatos."
	]
	var ev_keys := ["sospecha_tio", "antonio_sabe", "sara_factura", "albaranes_carlos",
				   "presion_comunidad", "lotes_inconsistentes", "secuencia_numerica",
				   "fondo_comunitario", "sello_export", "traza_digital"]
	gs.clues = clues_text.duplicate()
	for k in ev_keys:
		gs.add_evidence(k)
	# Desbloquear todos los NPCs
	for npc_id in ["don_emilio", "antonio", "rosa", "sara", "carlos", "sandra",
				   "roberto", "julia", "laura", "sra_chen", "hector_laura"]:
		gs.unlock_npc(npc_id, 0)
	_log("Mesa test: Día %d, Semana 12, Sábado. %d pistas cargadas." % [tm.current_day, clues_text.size()], INFO_COLOR)
	var sm2 = get_node_or_null("/root/SaveManager")
	if sm2 != null: sm2.save_game()

func _history_up() -> void:
	if _command_history.is_empty():
		return
	_history_index = mini(_history_index + 1, _command_history.size() - 1)
	_input.text = _command_history[_command_history.size() - 1 - _history_index]
	_input.caret_column = _input.text.length()

func _history_down() -> void:
	if _history_index < 0:
		return
	_history_index -= 1
	if _history_index < 0:
		_input.clear()
	else:
		_input.text = _command_history[_command_history.size() - 1 - _history_index]
		_input.caret_column = _input.text.length()
