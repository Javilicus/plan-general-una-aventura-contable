extends "res://scripts/MinigameBase.gd"

# Colores por tipo contable para feedback visual
const TIPO_COLORS: Dictionary = {
	"Activo": Color8(66, 133, 244),
	"Pasivo": Color8(219, 68, 55),
	"Patrimonio": Color8(244, 180, 0),
	"Ingresos": Color8(15, 157, 88),
	"Gastos": Color8(255, 140, 0)
}

const TIPO_COLORS_LIGHT: Dictionary = {
	"Activo": Color8(66, 133, 244, 80),
	"Pasivo": Color8(219, 68, 55, 80),
	"Patrimonio": Color8(244, 180, 0, 80),
	"Ingresos": Color8(15, 157, 88, 80),
	"Gastos": Color8(255, 140, 0, 80)
}

@export var debug: bool = true

var payload: Dictionary = {}
var processed_facturas: Array = []
var all_facturas: Dictionary = {}  # id -> factura completa + cuenta_pgc
var pending_facturas: Array = []    # facturas que aún no han sido asignadas
var assigned_facturas: Array = []   # facturas ya asignadas correctamente

# Mapeo: tipo_contable -> cuentas PGC válidas
var tipo_to_cuentas: Dictionary = {
	"Activo": [300, 217, 218, 430, 572, 570],
	"Pasivo": [400, 410, 520],
	"Patrimonio": [100, 551],
	"Ingresos": [700, 705],
	"Gastos": [600, 623, 629, 621, 640]
}

# Mapeo: palabra clave en concepto -> cuenta PGC específica
var concepto_to_cuenta: Dictionary = {
	"seguridad social": 640,
	"aportacion": 100,
	"capital": 100,
	"proveedor": 400,
	"acreedor": 410,
	"deuda": 520,
	"equipo": 217,
	"inmueble": 218,
	"cliente": 430,
	"banco": 572,
	"caja": 570,
	"socio": 551,
	"venta": 700,
	"prestacion": 705,
	"servicio": 600,
	"suministro": 623,
	"publicidad": 629,
	"alquiler": 621
}

# Mapeo: cuenta PGC -> tipo(s) contable(s) para validación
var cuenta_to_tipo: Dictionary = {
	100: "Patrimonio",
	300: "Activo",
	400: "Pasivo",
	410: "Pasivo",
	520: "Pasivo",
	551: "Patrimonio",
	570: "Activo",
	572: "Activo",
	217: "Activo",
	218: "Activo",
	430: "Activo",
	600: "Gastos",
	621: "Gastos",
	623: "Gastos",
	629: "Gastos",
	640: "Gastos",
	700: "Ingresos",
	705: "Ingresos"
}

# UI references
var piezas_container: Control = null
var cuentas_grid: GridContainer = null
var boton_validar = null
var boton_siguiente = null
var cuenta_buttons: Dictionary = {}  # cuenta -> Button visual

var next_index: int = 0
var remaining_label: Label = null
var _completion_payload: Dictionary = {}
var _navigating_away: bool = false  # Flag para evitar accesos a nodos durante navegación

# Helper seguro para asignar texto a labels que pueden faltar
func _safe_set_text(node, s):
	if node != null and node is Label:
		node.text = s
	elif node != null and node.has_method("set_text"):
		node.set_text(str(s))
	# si node es null, ignorar silenciosamente

func _ready() -> void:
	if debug:
		print("[CuentasContables] READY - esperando payload desde Balance")
	_find_ui_nodes()
	# Garantizar nodos UI mínimos para evitar asignaciones a Nil
	if feedback_label == null:
		feedback_label = Label.new()
		feedback_label.name = "FeedbackLabel"
		add_child(feedback_label)
	if remaining_label == null:
		remaining_label = Label.new()
		remaining_label.name = "RemainingLabel"
		add_child(remaining_label)
	_connect_to_gamestate()
	# Debug fallback: si no llegan facturas en modo debug, crear algunas de prueba para verificar UI
	if debug and pending_facturas.size() == 0:
		var dbg_list: Array = []
		dbg_list.append({"id":"DBG-1","tipo":"Activo","concepto":"Compra demo","importe":150.0,"base":124.0,"iva":26.0})
		dbg_list.append({"id":"DBG-2","tipo":"Pasivo","concepto":"Deuda demo","importe":80.0,"base":66.0,"iva":14.0})
		dbg_list.append({"id":"DBG-3","tipo":"Gastos","concepto":"Servicio demo","importe":200.0,"base":165.0,"iva":35.0})
		# Llamar set_payload para normalizar y mostrar
		call_deferred("set_payload", {"processed_facturas": dbg_list, "_debug_injected": true})
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)

func _find_ui_nodes() -> void:
	# Intentar rutas conocidas primero
	var tried: Array = []
	piezas_container = get_node_or_null("MainPanel/VBoxMain/HBoxMain/LeftPanel/LeftVBox/ScrollPiezas/PiezasContainer")
	# Fallbacks más simples por si la estructura cambió
	if piezas_container == null:
		piezas_container = get_node_or_null("MainPanel/PiezasContainer")
	if piezas_container == null:
		piezas_container = get_node_or_null("PiezasContainer")
	cuentas_grid = get_node_or_null("MainPanel/VBoxMain/HBoxMain/RightPanel/RightVBox/GridScroll/CuentasGrid")
	feedback_label = get_node_or_null("MainPanel/VBoxMain/FeedbackLabel")
	boton_validar = get_node_or_null("MainPanel/BotonValidar")
	if boton_validar == null:
		boton_validar = get_node_or_null("MainPanel/VBoxMain/HBoxBotones/BotonValidar")
	boton_siguiente = get_node_or_null("MainPanel/BotonSiguiente")
	if boton_siguiente == null:
		boton_siguiente = get_node_or_null("MainPanel/VBoxMain/HBoxBotones/BotonSiguiente")
	remaining_label = get_node_or_null("MainPanel/VBoxMain/HBoxMain/LeftPanel/LeftVBox/RemainingLabel")

	# Si alguna ruta no existe, hacer búsqueda recursiva por nombre/tipo
	if piezas_container == null:
		piezas_container = _find_node_by_predicate(self, func(n: Node) -> bool:
			return n.name == "PiezasContainer" or n.name == "ScrollPiezas" or n.name.to_lower().find("pieza") >= 0
		)
	if cuentas_grid == null:
		cuentas_grid = _find_node_by_predicate(self, func(n: Node) -> bool:
			return n is GridContainer and (n.name.to_lower().find("cuenta") >= 0 or n.name.to_lower().find("cuentas") >= 0)
		)
	if feedback_label == null:
		feedback_label = _find_node_by_predicate(self, func(n: Node) -> bool:
			return n is Label and (n.name == "FeedbackLabel" or n.name.to_lower().find("feedback") >= 0)
		)
	if boton_validar == null:
		boton_validar = _find_node_by_predicate(self, func(n: Node) -> bool:
			return n.name == "BotonValidar"
		)
	if boton_siguiente == null:
		boton_siguiente = _find_node_by_predicate(self, func(n: Node) -> bool:
			return n.name == "BotonSiguiente"
		)
	if remaining_label == null:
		remaining_label = _find_node_by_predicate(self, func(n: Node) -> bool:
			return n is Label and (n.name == "RemainingLabel" or n.text.to_lower().find("restantes") >= 0)
		)

	# Localizar botones de cuentas si hay grid o buscar botones con prefijo 'Cuenta'
	cuenta_buttons.clear()
	if cuentas_grid != null:
		for child in cuentas_grid.get_children():
			if child is TextureButton or child is Button:
				var txt = ""
				var lbl = child.get_node_or_null("Lbl_Valor") as Label
				if lbl:
					txt = str(lbl.text).strip_edges()
				if txt.is_valid_int():
					var cuenta_num = int(txt)
					if cuenta_num > 0:
						cuenta_buttons[cuenta_num] = child
				else:
					var m = child.name.replace("Cuenta", "")
					if m.is_valid_int():
						var cuenta_num = int(m)
						cuenta_buttons[cuenta_num] = child
	else:
		var found = _find_nodes_by_predicate(self, func(n: Node) -> bool:
			return (n is TextureButton or n is Button) and n.name.to_lower().find("cuenta") >= 0
		)
		for b in found:
			var txt2 = ""
			var lbl2 = b.get_node_or_null("Lbl_Valor") as Label
			if lbl2:
				txt2 = str(lbl2.text).strip_edges()
			if txt2.is_valid_int():
				var num2 = int(txt2)
				if num2 > 0:
					cuenta_buttons[num2] = b
			else:
				var m2 = b.name.replace("Cuenta", "")
				if m2.is_valid_int():
					var num2 = int(m2)
					cuenta_buttons[num2] = b

	# Conectar eventos
	if boton_validar:
		if not boton_validar.is_connected("pressed", Callable(self, "_on_boton_validar_pressed")):
			boton_validar.pressed.connect(_on_boton_validar_pressed)
	if boton_siguiente:
		if not boton_siguiente.is_connected("pressed", Callable(self, "_on_boton_siguiente_pressed")):
			boton_siguiente.pressed.connect(_on_boton_siguiente_pressed)
		_setup_next_button(boton_siguiente)

	if debug:
		print("[CuentasContables] UI nodes found: piezas=%s, grid=%s, feedback=%s, validar=%s, siguiente=%s" % [
			piezas_container != null,
			cuentas_grid != null,
			feedback_label != null,
			boton_validar != null,
			boton_siguiente != null
		])
		print("[CuentasContables] Cuentas encontradas:", cuenta_buttons.size())
		for k in cuenta_buttons.keys():
			var n = cuenta_buttons[k]
			var lbl = n.get_node_or_null("Lbl_Valor") as Label
			print("  - Cuenta %d -> node: %s, text: %s" % [k, n.get_path(), str(lbl.text if lbl else n.name)])
	# Asegurar visibilidad y que el contenedor acepte hijos
	if piezas_container != null:
		piezas_container.show()
		if piezas_container is Control:
			piezas_container.mouse_filter = Control.MOUSE_FILTER_PASS
		if debug:
			print("[CuentasContables] PiezasContainer visible y listo: %s" % piezas_container.get_path())
	else:
		print("[CuentasContables] WARNING: PiezasContainer no encontrado")

func set_payload(data: Dictionary) -> void:
	if debug:
		print("[CuentasContables] Recibido payload:", data.keys())
	payload = data.duplicate(true)
	processed_facturas = payload.get("processed_facturas", [])
	
	if debug:
		print("[CuentasContables] Facturas recibidas:", processed_facturas.size())
	
	_normalize_facturas()
	
	# Cargar facturas en memoria
	for f in processed_facturas:
		if typeof(f) == TYPE_DICTIONARY:
			var f_id = f.get("id", "")
			if f_id == "":
				f_id = "AUTO-%d" % randi()
				f["id"] = f_id
			all_facturas[f_id] = f.duplicate(true)
			pending_facturas.append(f_id)
	
	if debug:
		print("[CuentasContables] Cargadas %d facturas al inicio" % pending_facturas.size())
		print("[CuentasContables] Distribución por cuenta:")
		for tipo in tipo_to_cuentas.keys():
			var cuentas = tipo_to_cuentas[tipo]
			for cuenta in cuentas:
				var count = 0
				for f_id in pending_facturas:
					if all_facturas.has(f_id):
						var f = all_facturas[f_id]
						if f.get("tipo") == tipo:
							count += 1
				print("  - Cuenta %d (%s): %d factura(s)" % [cuenta, tipo, count])
	
	# Mostrar primeras facturas
	_spawn_next_factura()

func _connect_to_gamestate() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs != null:
		# Conectar con binding para que GameState reciba (minigame_inst, payload)
		var callable_bound = Callable(gs, "_on_minijuego_signal").bind(self)
		if not is_connected("minijuego_completado", callable_bound):
			connect("minijuego_completado", callable_bound)
		if debug:
			print("[CuentasContables] Conectada señal minijuego_completado a GameState (bind self)")
	else:
		if debug:
			print("[CuentasContables] GameState no encontrado para conectar señal")

func _spawn_next_factura() -> void:
	if _navigating_away or not is_instance_valid(self):
		return
	if pending_facturas.size() == 0 or next_index >= pending_facturas.size():
		if debug:
			print("[CuentasContables] No hay más facturas para mostrar")
		return
	
	var f_id = pending_facturas[next_index]
	if not all_facturas.has(f_id):
		if debug:
			print("[CuentasContables] Factura no encontrada:", f_id)
		return
	
	var f = all_facturas[f_id]
	var btn = _create_button_from_factura(f, f_id)
	if btn:
		# Conectar gui_input para detectar inicio de arrastre
		btn.gui_input.connect(func(evt: InputEvent) -> void:
			if evt is InputEventMouseButton and evt.pressed and evt.button_index == MOUSE_BUTTON_LEFT:
				_start_drag_factura(btn)
		)
		# Añadir al contenedor de piezas si existe, si no, añadir a este nodo como fallback
		if piezas_container != null:
			piezas_container.add_child(btn)
			if debug:
				print("[CuentasContables] Añadida factura %s a PiezasContainer" % btn.name)
		else:
			add_child(btn)
			if debug:
				print("[CuentasContables] piezas_container no encontrado: añadiendo factura a self: %s" % btn.name)
		next_index += 1
	
	if remaining_label:
		remaining_label.text = "Restantes: %d" % max(0, pending_facturas.size() - next_index)

const PIEZA_FACTURA_DRAG = preload("res://scenes/Minijuegos/PiezaFacturaDrag.tscn")

func _create_button_from_factura(f: Dictionary, f_id: String):
	var btn = PIEZA_FACTURA_DRAG.instantiate()
	btn.name = "Factura_%s" % f_id
	var tipo = f.get("tipo", "?")
	var concepto = f.get("concepto", "—")
	var importe = f.get("importe", 0.0)
	var lbl = _make_tb_label(btn)
	lbl.text = "[%s] %s €%.2f" % [tipo, concepto, importe]
	btn.custom_minimum_size = Vector2(83, 20)
	btn.modulate = Color.WHITE
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_pixel_font(lbl, "monogram", 9)

	# Guardar referencias como metadata
	btn.set_meta("factura_id", f_id)
	btn.set_meta("factura_tipo", tipo)
	btn.set_meta("factura_concepto", concepto)
	btn.set_meta("factura_base", f.get("base", 0.0))
	btn.set_meta("factura_iva", f.get("iva", 0.0))
	btn.set_meta("factura_naturaleza", f.get("naturaleza", ""))
	btn.set_meta("factura_importe", importe)

	return btn

func _start_drag_factura(btn):
	# Si estamos navegando, ignorar el arrastre (botones pueden estar liberados)
	if _navigating_away or not is_instance_valid(btn):
		return
	# Marcar el botón original como semitransparente (está siendo arrastrado)
	btn.modulate = Color(1, 1, 1, 0.3)
	
	# Crear preview visual visible con estilo de factura flotante
	var f_id = btn.get_meta("factura_id")
	var f_tipo = btn.get_meta("factura_tipo")
	var f_concepto = ""
	if btn.has_meta("factura_concepto"):
		f_concepto = btn.get_meta("factura_concepto")
	else:
		var txt = ""
		var lbl = btn.get_node_or_null("Lbl_Valor") as Label
		if lbl:
			txt = lbl.text
		var idx = txt.find("] ")
		if idx >= 0:
			var resto = txt.substr(idx + 2)
			var eur_idx = resto.find(" €")
			if eur_idx >= 0:
				f_concepto = resto.substr(0, eur_idx)
			else:
				f_concepto = resto
		else:
			f_concepto = "Factura"
	var f_importe = btn.get_meta("factura_importe")
	
	var preview = Panel.new()
	preview.name = "DragPreview"
	preview.size = Vector2(87, 20)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Fondo semitransparente con color del tipo contable
	var tipo_color = TIPO_COLORS.get(f_tipo, Color(0.5, 0.5, 0.5))
	preview.modulate = Color(tipo_color.r, tipo_color.g, tipo_color.b, 0.9)
	
	# Sombra/borde para que parezca flotante
	if preview.has_method("add_theme_stylebox_override"):
		var style = StyleBoxFlat.new()
		style.bg_color = Color(tipo_color.r, tipo_color.g, tipo_color.b, 0.85)
		style.border_width_left = 2
		style.border_width_right = 2
		style.border_width_top = 2
		style.border_width_bottom = 2
		style.border_color = Color.WHITE
		style.corner_radius_top_left = 6
		style.corner_radius_top_right = 6
		style.corner_radius_bottom_left = 6
		style.corner_radius_bottom_right = 6
		style.shadow_size = 8
		style.shadow_color = Color(0, 0, 0, 0.4)
		preview.add_theme_stylebox_override("panel", style)
	
	# Texto dentro del preview
	var preview_label = Label.new()
	preview_label.name = "PreviewLabel"
	preview_label.text = "📄 [%s] %s\n€%.2f" % [f_tipo, f_concepto, f_importe]
	preview_label.add_theme_font_size_override("font_size", 7)
	preview_label.add_theme_color_override("font_color", Color.WHITE)
	preview_label.add_theme_constant_override("outline_size", 1)
	preview_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	preview_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	preview_label.size = preview.size
	preview_label.position = Vector2.ZERO
	preview_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_child(preview_label)
	
	# Posicionar centrado en el cursor
	preview.position = get_global_mouse_position() - preview.size / 2
	
	add_child(preview)
	set_meta("dragging_button", btn)
	set_meta("dragging_preview", preview)
	set_meta("drag_active", true)
	
	if debug:
		print("[CuentasContables] Drag started: %s (tipo=%s, importe=%.2f)" % [f_id, f_tipo, f_importe])

func _input(event: InputEvent) -> void:
	var drag_active = false
	if has_meta("drag_active"):
		drag_active = get_meta("drag_active")
	if not drag_active:
		return

	if event is InputEventMouseMotion:
		var preview = null
		if has_meta("dragging_preview"):
			preview = get_meta("dragging_preview")
		if preview and is_instance_valid(preview):
			preview.position = get_global_mouse_position() - preview.size / 2
		# Highlight de cuenta bajo el cursor durante arrastre
		_highlight_account_at_mouse(get_global_mouse_position())

	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		# Drop
		var btn = null
		if has_meta("dragging_button"):
			btn = get_meta("dragging_button")
		if btn and is_instance_valid(btn):
			_try_drop_on_account(btn)
		_cleanup_drag()
		# Restaurar highlight de todas las cuentas
		_restore_all_accounts_highlight()

func _try_drop_on_account(btn) -> void:
	var mouse_pos = get_global_mouse_position()
	var f_id = btn.get_meta("factura_id")
	var f_tipo = btn.get_meta("factura_tipo")
	var f_importe = btn.get_meta("factura_importe")
	
	# Detectar qué cuenta está bajo el cursor
	var target_cuenta: int = -1
	for cuenta in cuenta_buttons.keys():
		var cuenta_btn = cuenta_buttons[cuenta]
		if cuenta_btn and is_instance_valid(cuenta_btn):
			var btn_rect = Rect2(cuenta_btn.get_global_position(), cuenta_btn.get_size())
			if btn_rect.has_point(mouse_pos):
				target_cuenta = cuenta
				break
	
	if target_cuenta == -1:
		# No drop en cuenta válida
		btn.modulate = Color.WHITE
		_safe_set_text(feedback_label, "❌ Suelta la factura sobre una cuenta válida")
		if feedback_label != null:
			feedback_label.modulate = AGENTS_PALETTE["error"]
			_shake_node(feedback_label, 4.0, 0.2)
		if debug:
			print("[CuentasContables] Drop fuera de cuentas válidas")
		return
	
	# Obtener cuenta esperada de la factura
	var cuenta_esperada: int = -1
	if all_facturas.has(f_id):
		cuenta_esperada = all_facturas[f_id].get("cuenta_esperada", -1)
	
	# Validar cuenta exacta (no solo por tipo)
	var cuenta_correcta: int = -1
	if cuenta_esperada > 0:
		cuenta_correcta = cuenta_esperada
	else:
		var valid_cuentas = tipo_to_cuentas.get(f_tipo, [])
		if valid_cuentas.size() == 1:
			cuenta_correcta = valid_cuentas[0]
	var penalizado := false
	if cuenta_correcta > 0 and target_cuenta != cuenta_correcta:
		var fm = get_node_or_null("/root/FacturaManager")
		var res = fm.registrar_intento(f_id, "CuentasContables", false)

		if res.force_advance:
			penalizado = true
			_safe_set_text(feedback_label, "⚠️ Avance forzado — recompensa 50%")
			if feedback_label != null:
				feedback_label.modulate = Color8(255, 200, 50)
		else:
			var cuenta_btn = cuenta_buttons[target_cuenta]
			if cuenta_btn and is_instance_valid(cuenta_btn):
				cuenta_btn.modulate = Color(1.0, 0.2, 0.2, 1.0)
				_shake_node(cuenta_btn, 6.0, 0.3)
				await get_tree().create_timer(0.4).timeout
				cuenta_btn.modulate = Color.WHITE
			btn.modulate = Color.WHITE
			if cuenta_esperada > 0:
				_safe_set_text(feedback_label, "❌ Esta factura debe ir a cuenta %d, no %d" % [cuenta_esperada, target_cuenta])
			else:
				_safe_set_text(feedback_label, "❌ Cuenta %d no válida para %s" % [target_cuenta, f_tipo])
			if feedback_label != null:
				feedback_label.modulate = AGENTS_PALETTE["error"]
				_shake_node(feedback_label, 3.0, 0.2)
			if debug:
				print("[CuentasContables] Asignación incorrecta: %s debe ir a %d, no %d" % [f_id, cuenta_esperada, target_cuenta])
			return

	if not penalizado:
		if debug:
			print("[CuentasContables] Factura %s asignada correctamente a cuenta %d" % [f_id, target_cuenta])
	
	# Guardar asignación
	if all_facturas.has(f_id):
		all_facturas[f_id]["cuenta_pgc"] = target_cuenta
	
	assigned_facturas.append(f_id)
	# Remover de pending
	pending_facturas.erase(f_id)
	
	# Feedback visual mejorado: animación de éxito
	var target_btn = cuenta_buttons[target_cuenta]
	if target_btn and is_instance_valid(target_btn):
		# Destello verde brillante
		target_btn.modulate = Color(0.3, 1.0, 0.3, 1.0)
		target_btn.scale = Vector2(1.2, 1.2)
		await get_tree().create_timer(0.15).timeout
		# Transición suave a verde permanente
		var tween = create_tween()
		tween.tween_property(target_btn, "modulate", Color(0.2, 0.8, 0.2, 1.0), 0.3)
		tween.parallel().tween_property(target_btn, "scale", Vector2(1.0, 1.0), 0.3)
	
	btn.modulate = Color.GREEN
	_safe_set_text(feedback_label, "✅ ¡Correcto! Factura asignada a cuenta %d" % target_cuenta)
	if feedback_label != null:
		feedback_label.modulate = AGENTS_PALETTE["correcto"]
	
	# Ocultar factura con fade out
	var fade_tween = create_tween()
	fade_tween.tween_property(btn, "modulate", Color(1, 1, 1, 0), 0.4)
	await fade_tween.finished
	btn.queue_free()
	
	# Registrar intento exitoso en FacturaManager
	var fm2 = get_node_or_null("/root/FacturaManager")
	if fm2 != null:
		fm2.registrar_intento(f_id, "CuentasContables", true)

	# Mostrar siguiente factura
	_spawn_next_factura()
	
	# Actualizar contador
	if remaining_label:
		remaining_label.text = "Restantes: %d" % max(0, pending_facturas.size() - next_index)

func _cleanup_drag() -> void:
	var preview = null
	if has_meta("dragging_preview"):
		preview = get_meta("dragging_preview")
	if preview and is_instance_valid(preview):
		preview.queue_free()
	if has_meta("dragging_button"):
		remove_meta("dragging_button")
	if has_meta("dragging_preview"):
		remove_meta("dragging_preview")
	if has_meta("drag_active"):
		remove_meta("drag_active")

# Highlight de cuenta bajo el cursor durante arrastre
func _highlight_account_at_mouse(mouse_pos: Vector2) -> void:
	var cuenta_esperada: int = -1
	if has_meta("dragging_button"):
		var btn = get_meta("dragging_button")
		if btn and is_instance_valid(btn):
			var fid = btn.get_meta("factura_id")
			if all_facturas.has(fid):
				cuenta_esperada = all_facturas[fid].get("cuenta_esperada", -1)
	
	_restore_all_accounts_highlight()
	
	for cuenta in cuenta_buttons.keys():
		var cuenta_btn = cuenta_buttons[cuenta]
		if not cuenta_btn or not is_instance_valid(cuenta_btn):
			continue
		var btn_rect = Rect2(cuenta_btn.get_global_position(), cuenta_btn.get_size())
		if btn_rect.has_point(mouse_pos):
			if cuenta_esperada > 0 and cuenta == cuenta_esperada:
				cuenta_btn.modulate = Color(0.3, 1.0, 0.3, 1.0)
				cuenta_btn.scale = Vector2(1.15, 1.15)
			else:
				cuenta_btn.modulate = Color(1.0, 0.3, 0.3, 1.0)
				cuenta_btn.scale = Vector2(1.1, 1.1)
			break

# Restaurar cuentas a su estado normal
func _restore_all_accounts_highlight() -> void:
	for cuenta in cuenta_buttons.keys():
		var cuenta_btn = cuenta_buttons[cuenta]
		if not cuenta_btn or not is_instance_valid(cuenta_btn):
			continue
		cuenta_btn.modulate = Color.WHITE
		cuenta_btn.scale = Vector2.ONE

# Efecto de sacudida para feedback de error
func _shake_node(node: Node, intensity: float = 5.0, duration: float = 0.3) -> void:
	if not node or not is_instance_valid(node):
		return
	var original_pos = node.position
	var elapsed = 0.0
	while elapsed < duration:
		var offset_x = randf_range(-intensity, intensity)
		var offset_y = randf_range(-intensity, intensity)
		node.position = original_pos + Vector2(offset_x, offset_y)
		elapsed += 0.033
		await get_tree().create_timer(0.033).timeout
	node.position = original_pos

func _on_boton_validar_pressed() -> void:
	# Comprobar si todas las facturas han sido asignadas correctamente
	var unassigned = []
	for f_id in all_facturas.keys():
		if not (f_id in assigned_facturas):
			unassigned.append(f_id)
	
	if unassigned.size() > 0:
		_safe_set_text(feedback_label, "❌ Aún hay %d facturas sin asignar" % unassigned.size())
		if feedback_label != null:
			feedback_label.modulate = AGENTS_PALETTE["error"]
		return
	
	_safe_set_text(feedback_label, "✅ ¡Todas las facturas asignadas correctamente!")
	if feedback_label != null:
		feedback_label.modulate = AGENTS_PALETTE["correcto"]
	if boton_validar != null:
		boton_validar.disabled = true
	if boton_siguiente != null:
		boton_siguiente.visible = true
		boton_siguiente.disabled = false

	var facturas_out: Array = []
	for fid in all_facturas.keys():
		var f = all_facturas[fid]
		if typeof(f) == TYPE_DICTIONARY:
			facturas_out.append(f.duplicate(true))
	_completion_payload = {
		"success": true,
		"processed_facturas": facturas_out,
		"stats": {
			"total": all_facturas.size(),
			"asignadas": assigned_facturas.size()
		}
	}
	# Guardar resultado para el siguiente minijuego (llamada directa, no deferred)
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(_completion_payload.duplicate(true))
		if debug:
			print("[CuentasContables] Resultado guardado en GameState:", _completion_payload)

func _on_boton_siguiente_pressed() -> void:
	var fm = get_node_or_null("/root/FacturaManager")
	for fid in all_facturas.keys():
		if not assigned_facturas.has(fid):
			if fm != null:
				fm.registrar_skip(fid, "CuentasContables")
	# Preparar payload con todas las facturas (asignadas o no)
	var facturas_out: Array = []
	for fid in all_facturas.keys():
		var f = all_facturas[fid]
		if typeof(f) == TYPE_DICTIONARY:
			facturas_out.append(f.duplicate(true))
	var payload_out: Dictionary = {
		"success": true,
		"processed_facturas": facturas_out,
		"stats": {
			"total": all_facturas.size(),
			"asignadas": assigned_facturas.size()
		}
	}
	if debug:
		print("[CuentasContables] Botón Siguiente pulsado — emitiendo señal a GameState")
	# Marcar navegación para que los awaits no accedan a nodos tras la liberación
	_navigating_away = true
	# Guardar resultado
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(payload_out.duplicate(true))
	call_deferred("emit_signal", "minijuego_completado", payload_out.duplicate(true))

# Helpers: búsqueda recursiva por predicado
func _find_node_by_predicate(start: Node, pred: Callable) -> Node:
	for child in start.get_children():
		if pred.call(child):
			return child
		var res = _find_node_by_predicate(child, pred)
		if res != null:
			return res
	return null

func _find_nodes_by_predicate(start: Node, pred: Callable) -> Array:
	var results: Array = []
	for child in start.get_children():
		if pred.call(child):
			results.append(child)
		results += _find_nodes_by_predicate(child, pred)
	return results

# Normalización de facturas (similar a Balance)
func _normalize_facturas() -> void:
	for f in processed_facturas:
		if typeof(f) == TYPE_DICTIONARY:
			# Garantizar campos mínimos
			if not f.has("id"):
				f["id"] = "CC-%d" % randi()
			if not f.has("importe"):
				f["importe"] = f.get("base", 0.0) + f.get("iva", 0.0)
			if not f.has("base"):
				f["base"] = f.get("importe", 0.0) * 0.84
			if not f.has("iva"):
				f["iva"] = f.get("importe", 0.0) * 0.16
			if not f.has("naturaleza"):
				f["naturaleza"] = "deudor"
			if not f.has("tipo"):
				f["tipo"] = "Activo"
			if not f.has("naturaleza_contable"):
				f["naturaleza_contable"] = str(f.get("tipo", "Activo")).to_upper()
			if not f.has("concepto"):
				f["concepto"] = "Factura"
			# Inferir cuenta esperada si no está pre-asignada
			if not f.has("cuenta_esperada"):
				f["cuenta_esperada"] = _resolve_expected_cuenta(f.get("concepto", ""), f.get("tipo", "Activo"))

func _resolve_expected_cuenta(concepto: String, tipo: String) -> int:
	var lower = concepto.to_lower()
	var sorted_kws = concepto_to_cuenta.keys().duplicate()
	sorted_kws.sort_custom(func(a, b): return len(a) > len(b))
	for kw in sorted_kws:
		if lower.find(kw) >= 0:
			return concepto_to_cuenta[kw]
	var cuentas = tipo_to_cuentas.get(tipo, [300])
	return cuentas[0] if cuentas.size() > 0 else 300



