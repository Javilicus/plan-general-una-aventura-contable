extends "res://scripts/MinigameBase.gd"

const COLORS = {
	"Activo": Color8(33,150,243),    # #2196F3 — azul AGENTS.md
	"Pasivo": Color8(229,57,53),     # #E53935 — rojo AGENTS.md
	"Patrimonio": Color8(255,193,7), # #FFC107 — ámbar
	"Ingresos": Color8(139,195,74),  # #8BC34A — verde claro AGENTS.md
	"Gastos": Color8(251,140,0)      # #FB8C00 — naranja AGENTS.md
}

# Datos de facturas — se actualizan desde payload (RecepcionFactura)
var facturas: Array = []
# Queue de facturas para spawn-on-demand
var pending_facturas: Array = []
var next_index: int = 0
var current_button = null
var remaining_label: Label = null

@onready var contenedor_ui = $ContenedorUi
@onready var background_rect = $ContenedorUi/TextureRect
@onready var piezas_container = $ContenedorUi/PanelPiezas/Scroll/PiezasContainer
@onready var panel_columnas = $ContenedorUi/PanelColumnas
@onready var col_map = {
	"Activo": get_node_or_null("ContenedorUi/Col_Activo/Slot"),
	"Pasivo": get_node_or_null("ContenedorUi/Col_Pasivo/Slot"),
	"Patrimonio": get_node_or_null("ContenedorUi/Col_Patrimonio/Slot"),
	"Ingresos": get_node_or_null("ContenedorUi/Col_Ingresos/Slot"),
	"Gastos": get_node_or_null("ContenedorUi/Col_Gastos/Slot")
}

@onready var total_activo_label = $ContenedorUi/TotalActivo
@onready var total_pasivo_label = $ContenedorUi/TotalPasivo
@onready var total_patrimonio_label = $ContenedorUi/TotalPatrimonio
@onready var total_ingresos_label = $ContenedorUi/TotalIngresos
@onready var total_gastos_label = $ContenedorUi/TotalGastos

@onready var boton_validar = $ContenedorUi/BotonValidar
@onready var feedback = $ContenedorUi/BalanzaFeedback
@onready var boton_siguiente_physical = $ContenedorUi/BotonSiguiente

# Helper seguro para asignar texto evitando crash si el nodo falta
func _safe_set_text(node, s):
	if node != null and node is Label:
		node.text = s
	elif node != null and node.has_method("set_text"):
		node.set_text(str(s))
	# si node es null, simplemente ignorar


@export var debug: bool = true
@export var max_visible: int = 4

var boton_siguiente = null  # Botón "Siguiente minijuego" que aparece al completar

func _ready():
	# Esperando payload; las fichas se generarán en set_payload.
	boton_validar.pressed.connect(_on_boton_validar_pressed)
	_safe_set_text(feedback, "")
	_apply_column_styles()
	call_deferred("_apply_input_fixes")
	_ensure_next_button()
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)

	if debug:
		print("[Balance] _ready() completado. Facturas disponibles: %d (esperando payload)" % facturas.size())
	# Esperar un frame para que GameState pase el payload si lo tiene
	await get_tree().process_frame
	# Si aún no hay facturas, intentar recuperar payload desde GameState (fallback)
	if facturas.size() == 0:
		var gs = get_node_or_null("/root/GameState")
		if gs != null and gs.has_method("get_minigame_result"):
			var mr: Dictionary = gs.get_minigame_result()
			if typeof(mr) == TYPE_DICTIONARY and mr.has("processed_facturas") and typeof(mr["processed_facturas"]) == TYPE_ARRAY and mr["processed_facturas"].size() > 0:
				if debug:
					print("[Balance] Fallback: obteniendo payload desde GameState.get_minigame_result() con %d facturas" % mr["processed_facturas"].size())
				set_payload({"processed_facturas": mr["processed_facturas"], "stats": mr.get("stats", {})})
			else:
				if debug:
					print("[Balance] Fallback: GameState no contiene processed_facturas o array vacío")
		else:
			if debug:
				print("[Balance] GameState no disponible o no expone get_minigame_result()")

func set_payload(payload: Dictionary) -> void:
	# Recibir datos compilados de RecepcionFactura y preparar spawn-on-demand
	_apply_input_fixes()
	if payload.has("processed_facturas"):
		pending_facturas = payload["processed_facturas"].duplicate(true)
		_normalize_facturas()
		next_index = 0
		facturas = pending_facturas.duplicate(true)
		# Mezclar pending_facturas para que no aparezcan en orden predecible
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		for i in range(pending_facturas.size() - 1, 0, -1):
			var j = rng.randi_range(0, i)
			var tmp = pending_facturas[i]
			pending_facturas[i] = pending_facturas[j]
			pending_facturas[j] = tmp
		# Limpiar contenedor previo
		for child in piezas_container.get_children():
			child.queue_free()
		current_button = null
		# Preparar label de contador (si no existe, crear uno sencillo)
		remaining_label = contenedor_ui.get_node_or_null("CounterLabel") as Label
		if remaining_label == null:
			remaining_label = Label.new()
			remaining_label.name = "CounterLabel"
			# Anchors top-left and place with position to avoid margin_* API differences
			remaining_label.anchor_left = 0.0
			remaining_label.anchor_top = 0.0
			remaining_label.position = Vector2(8, 8)
			contenedor_ui.add_child(remaining_label)
		# Mostrar primer elemento
		if debug:
			print("[Balance] Payload recibido con %d facturas compiladas (después de normalizar y garantizar mínimos)" % pending_facturas.size())
			print("[Balance] Facturas:", pending_facturas)
		_spawn_next_factura()
	else:
		if debug:
			print("[Balance] Payload sin 'processed_facturas' — usando facturas vacías")
		pending_facturas = []
		next_index = 0
		facturas = []
		for child in piezas_container.get_children():
			child.queue_free()
		current_button = null

func _normalize_facturas() -> void:
	# Normalizar cada factura: asegurar campos id, tipo, importe, base, iva, naturaleza
	for i in range(pending_facturas.size()):
		var f = pending_facturas[i]
		if typeof(f) != TYPE_DICTIONARY:
			continue
		# Asegurar id
		if not f.has("id") or f["id"] == "":
			f["id"] = "F-%d-%d" % [i, randi()]
		# Asegurar tipo válido
		var tipo = str(f.get("tipo", "Activo")).strip_edges()
		if not tipo in ["Activo", "Pasivo", "Patrimonio", "Ingresos", "Gastos"]:
			tipo = "Activo"
		f["tipo"] = tipo

		# Asegurar importe (fallback a 0.0 o convertir)
		var imp = f.get("importe", 0.0)
		if typeof(imp) == TYPE_FLOAT or typeof(imp) == TYPE_INT:
			f["importe"] = float(imp)
		else:
			f["importe"] = float(str(imp)) if str(imp) != "" else 0.0
		if f["importe"] == 0.0 and f.get("base", 0.0) > 0.0:
			f["importe"] = float(f["base"])
		# Asegurar base (usar importe si falta)
		if not f.has("base"):
			f["base"] = f["importe"]
		else:
			var b = f.get("base", 0.0)
			f["base"] = float(b) if typeof(b) == TYPE_FLOAT or typeof(b) == TYPE_INT else 0.0
		# Asegurar iva (porcentaje, default 21)
		if not f.has("iva"):
			f["iva"] = 21.0
		else:
			var iv = f.get("iva", 21.0)
			f["iva"] = float(iv) if typeof(iv) == TYPE_FLOAT or typeof(iv) == TYPE_INT else 21.0
		# Asegurar naturaleza_contable (AGENTS.md)
		if not f.has("naturaleza_contable"):
			f["naturaleza_contable"] = tipo.to_upper()
		# Asegurar naturaleza según tipo
		if not f.has("naturaleza"):
			var naturaleza = "deudor"
			if tipo in ["Pasivo", "Patrimonio", "Gastos"]:
				naturaleza = "acreedor"
			elif tipo == "Ingresos":
				naturaleza = "acreedor"
			f["naturaleza"] = naturaleza
		# Asegurar concepto
		if not f.has("concepto"):
			f["concepto"] = "Factura %s" % f["id"]
		pending_facturas[i] = f

func _ensure_next_button() -> void:
	if boton_siguiente == null:
		boton_siguiente = boton_siguiente_physical
	if boton_siguiente == null:
		boton_siguiente = PIEZA_FACTURA_DRAG.instantiate()
		boton_siguiente.name = "BotonSiguiente"
		_make_tb_label(boton_siguiente, "Lbl_SiguienteTexto")
		boton_siguiente.anchor_left = 1.0
		boton_siguiente.anchor_right = 1.0
		boton_siguiente.anchor_top = 1.0
		boton_siguiente.anchor_bottom = 1.0
		boton_siguiente.offset_left = -150
		boton_siguiente.offset_top = -55
		boton_siguiente.offset_right = -10
		boton_siguiente.offset_bottom = -10
		contenedor_ui.add_child(boton_siguiente)
	boton_siguiente.pressed.connect(_on_boton_siguiente_pressed)
	_setup_next_button(boton_siguiente)
	boton_siguiente.visible = false

func _apply_input_fixes() -> void:
	# Evitar que paneles/texture de fondo bloqueen input del botón
	if background_rect and background_rect is Control:
		background_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if panel_columnas and panel_columnas is Control:
		panel_columnas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Asegurar que el contenedor y scroll permitan input en los hijos
	if piezas_container and piezas_container is Control:
		piezas_container.mouse_filter = Control.MOUSE_FILTER_PASS
	var scroll_parent = piezas_container.get_parent() if piezas_container else null
	if scroll_parent and scroll_parent is ScrollContainer:
		scroll_parent.mouse_filter = Control.MOUSE_FILTER_PASS

func _on_boton_siguiente_pressed() -> void:
	# Registrar skip para facturas no clasificadas
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("registrar_skip"):
		for f in facturas:
			var fid = str(f.get("id", ""))
			if fid == "":
				continue
			var clasificada = false
			for key in col_map.keys():
				var slot = col_map[key]
				if slot == null:
					continue
				for child in slot.get_children():
					if child is BaseButton and is_instance_valid(child) and child.factura_id == fid:
						clasificada = true
						break
				if clasificada:
					break
			if not clasificada:
				fm.registrar_skip(fid, "Balance")

	# Si ya se validó como correcto, reutilizar el payload y emitir señal para que GameState avance.
	var res = _update_totals_and_marking()
	var payload = {
		"totales": res["totals"],
		"clasificaciones": get_estado_actual()["clasificaciones"],
		"processed_facturas": facturas.duplicate(true),
		"success": false
	}
	# Si la ecuación cuadra y todo está correcto, marcar success
	if res["accounting_valid"] and res["all_correct"]:
		payload["success"] = true

	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(payload)
		emit_signal("minijuego_completado", payload)
		if debug:
			print("[Balance] Emitted minijuego_completado with payload and set on GameState:", payload)
	else:
		# Fallback: instanciar CuentasContables directamente
		var scene = ResourceLoader.load("res://scenes/Minijuegos/CuentasContables.tscn")
		if scene != null:
			var inst = scene.instantiate()
			if inst.has_method("set_payload"):
				inst.call_deferred("set_payload", payload)
			get_tree().get_root().add_child(inst)
			if debug:
				print("[Balance] Instanciada CuentasContables.tscn manualmente (fallback)")
		else:
			push_error("[Balance] No se pudo cargar CuentasContables.tscn")

	# Cargar CuentasContables.tscn
	if debug:
		print("[Balance] Botón Siguiente pulsado -> delegado a GameState; no cambiar escena localmente")
	# No usar change_scene_to_file: GameState.start_minigame() se encarga de instanciar y mostrar el minijuego
	# (Evita que la escena actual quede en primer plano)


	# Evitar que paneles/texture de fondo bloqueen input del botón
	if background_rect and background_rect is Control:
		background_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if panel_columnas and panel_columnas is Control:
		panel_columnas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Asegurar que el contenedor y scroll permitan input en los hijos
	if piezas_container and piezas_container is Control:
		piezas_container.mouse_filter = Control.MOUSE_FILTER_PASS
	var scroll_parent = piezas_container.get_parent() if piezas_container else null
	if scroll_parent and scroll_parent is ScrollContainer:
		scroll_parent.mouse_filter = Control.MOUSE_FILTER_PASS

func _create_debug_factura() -> Dictionary:
	var tipos = ["Activo", "Pasivo", "Patrimonio", "Ingresos", "Gastos"]
	var rng_id = str(Time.get_unix_time_from_system()) + "-" + str(randi() & 0xFFFF)
	var importe_val = float(((randi() % 9000) + 100) / 100.0)
	var tipo_choice = tipos[randi() % tipos.size()]
	return {
		"id": rng_id,
		"concepto": "DBG Factura %s" % rng_id,
		"importe": importe_val,
		"tipo": tipo_choice
	}

func _on_debug_add_factura_pressed() -> void:
	var f = _create_debug_factura()
	pending_facturas.append(f)
	facturas.append(f)
	if remaining_label:
		_safe_set_text(remaining_label, "Restantes: %d" % max(0, pending_facturas.size() - next_index))
	# Mostrar inmediatamente si no hay ficha actual
	if current_button == null or not is_instance_valid(current_button):
		_spawn_next_factura()

func _on_debug_print_slots_pressed() -> void:
	var vp = get_viewport()
	var mouse_pos = vp.get_mouse_position() if vp != null else Vector2(-1, -1)
	print("[Balance] Debug slots: mouse_pos=%s" % mouse_pos)
	var keys = ["Activo","Pasivo","Patrimonio","Ingresos","Gastos"]
	for key in keys:
		var path = "ContenedorUi/Col_%s/Slot" % key
		var slot = get_node_or_null(path)
		if slot == null:
			print("[Balance] Slot missing for %s (path=%s)" % [key, path])
			continue
		var rect = slot.get_global_rect()
		var contains = rect.has_point(mouse_pos)
		print("[Balance] Slot %s path=%s visible=%s rect=%s contains_mouse=%s" % [key, slot.get_path(), slot.visible, rect, contains])

const PIEZA_FACTURA_DRAG = preload("res://scenes/Minijuegos/PiezaFacturaDrag.tscn")

func _create_button_from_factura(f: Dictionary, idx: int):
	# Crear botón compacto y minimalista para permitir múltiples fichas en pantalla
	var btn = PIEZA_FACTURA_DRAG.instantiate()
	var concepto_str = str(f.get("concepto", "Sin descripción")).strip_edges()
	var is_adjustment = f.get("_adjustment", false)
	
	if concepto_str.length() > 33:
		concepto_str = concepto_str.substr(0, 30) + "..."
	var importe_val = f.get("importe", 0.0)
	if typeof(importe_val) != TYPE_FLOAT and typeof(importe_val) != TYPE_INT:
		importe_val = float(str(importe_val))
	var lbl = _make_tb_label(btn)
	lbl.text = "%s — €%.2f" % [concepto_str, importe_val]
	btn.set_script(load("res://scripts/ClasificacionBotones.gd"))
	# Guardar metadata (usar id real si existe)
	btn.factura_id = str(f.get("id", idx))
	btn.importe = importe_val
	btn.base = f.get("base", importe_val)
	btn.iva = f.get("iva", 21.0)
	btn.naturaleza = f.get("naturaleza", "deudor")
	btn.naturaleza_contable = f.get("naturaleza_contable", str(f.get("tipo", "Activo")).strip_edges().to_upper())
	btn.tipo = str(f.get("tipo", "Activo")).strip_edges()
	btn.concepto = concepto_str
	btn.is_adjustment = is_adjustment
	btn.set_label_text(lbl.text)

	# Inicialmente gris; el color aparece al primer intento fallido
	btn.modulate = Color(0.7, 0.7, 0.7)

	# Tamaño fijo para todas las fichas del pool
	btn.custom_minimum_size = Vector2(147, 24)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.focus_mode = Control.FOCUS_NONE
	btn.disabled = false
	btn.visible = true
	return btn

func _spawn_next_factura() -> void:
	# Mostrar hasta max_visible facturas en el panel para facilitar clasificación simultánea
	if pending_facturas.size() == 0:
		if remaining_label:
			_safe_set_text(remaining_label, "Restantes: 0")
		if debug:
			print("[Balance] No hay facturas pendientes")
		return
	# Asegurar que el contenedor permite input a los hijos
	if piezas_container:
		piezas_container.mouse_filter = Control.MOUSE_FILTER_PASS
	var scroll_parent = piezas_container.get_parent()
	if scroll_parent and scroll_parent is ScrollContainer:
		scroll_parent.mouse_filter = Control.MOUSE_FILTER_PASS
	# Añadir nuevas fichas hasta llenar la visibilidad máxima
	while next_index < pending_facturas.size() and piezas_container.get_child_count() < max_visible:
		var btn = _create_button_from_factura(pending_facturas[next_index], next_index)
		piezas_container.add_child(btn)
		if btn.has_method("connect"):
			btn.connect("classified", Callable(self, "_on_factura_classified"))
		next_index += 1
	# Actualizar contador
	var remaining = max(0, pending_facturas.size() - next_index)
	if remaining_label:
		_safe_set_text(remaining_label, "Restantes: %d" % remaining)
	if debug:
		print("[Balance] Spawned up to index:%d remaining:%d visible:%d" % [next_index-1, remaining, piezas_container.get_child_count()])

func _on_factura_classified(factura_id: String, column_name: String, btn_ref) -> void:
	if debug:
		print("[Balance] Recibida señal classified: id=%s column=%s" % [factura_id, column_name])

	# Registrar intento en FacturaManager
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("registrar_intento"):
		var correcto = (btn_ref.tipo == column_name)
		fm.registrar_intento(factura_id, "Balance", correcto)

	var slot = col_map.get(column_name)
	var btn_tipo = btn_ref.tipo
	if debug:
		print("[Balance] Comparación: btn_tipo='%s' column_name='%s' igual=%s" % [btn_tipo, column_name, btn_tipo == column_name])
	if btn_tipo == column_name:
		btn_ref.set_label_text("€%.2f" % float(btn_ref.importe))
		btn_ref.custom_minimum_size = Vector2(100, 24)
		btn_ref.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if slot is Container:
			slot.queue_sort()
		if COLORS.has(btn_tipo):
			btn_ref.modulate = COLORS[btn_tipo]
		if debug:
			print("[Balance] Correcto: %s en %s — texto='%s' size=%s" % [factura_id, column_name, btn_ref.get_label_text() if btn_ref.has_method(&"get_label_text") else str(btn_ref.importe), btn_ref.custom_minimum_size])
	else:
		if slot:
			slot.remove_child(btn_ref)
		btn_ref.custom_minimum_size = Vector2(147, 24)
		btn_ref.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if COLORS.has(btn_tipo):
			btn_ref.modulate = COLORS[btn_tipo]
		piezas_container.add_child(btn_ref)
		_play_button_vibration(btn_ref)
		if debug:
			print("[Balance] Incorrecto: %s (%s) en %s, devuelto al pool" % [factura_id, btn_tipo, column_name])

	_update_totals_and_marking()
	_spawn_next_factura()

# Calcular totales y resaltar fichas según clasificación (llamar tras cada movimiento o al validar)
func _update_totals_and_marking() -> Dictionary:
	var totals = {"Activo": 0.0, "Pasivo": 0.0, "Patrimonio": 0.0, "Ingresos": 0.0, "Gastos": 0.0}
	var all_correct = true
	# Recorrer columnas y sus slots
	for key in col_map.keys():
		var slot = col_map[key]
		if slot == null:
			if debug:
				print("[Balance] Warning: no slot for key: %s" % key)
			continue
		for child in slot.get_children():
			if child is BaseButton:
				# Obtener importe de forma segura (intentar property 'importe' o fallback a 0.0)
				var v = null
				if child.has_method("get"):
					v = child.get("importe")
				else:
					v = child.importe if "importe" in child else null
				var imp = 0.0
				if v != null:
					if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
						imp = float(v)
					else:
						imp = float(str(v))
				# Sumar al total de la columna
				totals[key] += imp
				# Verificar clasificación correcta según tipo original
				var child_tipo = ""
				if child.has_method("get"):
					child_tipo = str(child.get("tipo"))
				else:
					child_tipo = str(child.tipo) if "tipo" in child else ""
				if child_tipo != key:
					all_correct = false
					if child is Control:
						child.modulate = AGENTS_PALETTE["error"]
				else:
					# correcto — restaurar color según tipo
					if child is Control:
						if COLORS.has(child_tipo):
							child.modulate = COLORS[child_tipo]
						else:
							child.modulate = Color.WHITE
	# Actualizar labels y placeholders
	_safe_set_text(total_activo_label, "Total Activo: €%.2f" % totals["Activo"])
	_safe_set_text(total_pasivo_label, "Total Pasivo: €%.2f" % totals["Pasivo"])
	_safe_set_text(total_patrimonio_label, "Total Patrimonio: €%.2f" % totals["Patrimonio"])
	_safe_set_text(total_ingresos_label, "Ingresos: €%.2f" % totals["Ingresos"])
	_safe_set_text(total_gastos_label, "Gastos: €%.2f" % totals["Gastos"])

	# Actualizar visibilidad de placeholders en columnas
	for key in col_map.keys():
		var slot = col_map[key]
		if slot != null:
			_update_placeholder_visibility(slot)
	# Comprobar ecuación contable: Activo = Pasivo + Patrimonio
	var activo_val = totals["Activo"]
	var pasivo_patrimonio_val = totals["Pasivo"] + totals["Patrimonio"]
	var accounting_valid = is_equal_approx(activo_val, pasivo_patrimonio_val)
	# Colorear feedback y totales según validez
	if accounting_valid and all_correct:
		_safe_set_text(feedback, "✅ ¡Correcto! Ecuación balanceada y todas clasificadas.")
		if feedback != null:
			feedback.modulate = AGENTS_PALETTE["correcto"]
	else:
		_safe_set_text(feedback, "❌ Verifica la clasificación o el balance.")
		if feedback != null:
			feedback.modulate = AGENTS_PALETTE["error"]
	if debug:
		print("[Balance] Totales:", totals, "accounting_valid:", accounting_valid, "all_correct:", all_correct)
	return {"totals": totals, "accounting_valid": accounting_valid, "all_correct": all_correct}


func _on_boton_validar_pressed() -> void:
	var res = _update_totals_and_marking()
	if res["accounting_valid"] and res["all_correct"]:
		# VICTORIA: Minijuego completado correctamente
		# Preparar payload con estado detallado
		var estado = get_estado_actual()
		var payload = {
			"totales": res["totals"],
			"clasificaciones": estado["clasificaciones"],
			"success": true
		}
		# Guardar resultado en GameState (solo el Siguiente botón emite la señal)
		var gs = get_node_or_null("/root/GameState")
		if gs != null and gs.has_method("set_minigame_result"):
			gs.set_minigame_result(payload)
			if debug:
				print("[Balance] Resultado guardado en GameState:", payload)
		_safe_set_text(feedback, "🎉 ¡VICTORIA! Ecuación balanceada.")
		if feedback != null:
			feedback.modulate = AGENTS_PALETTE["correcto"]
		# Mostrar botón "Siguiente minijuego"
		if boton_siguiente != null:
			boton_siguiente.visible = true
			if debug:
				print("[Balance] Botón 'Siguiente minijuego' mostrado")
		# Deshabilitar botón de validar para evitar múltiples clicks
		if boton_validar != null:
			boton_validar.disabled = true
		return
	# No generar facturas en validar: el botón solo valida. Si no cuadra, mostrar mensaje y usar pool de ajustes iniciales.
	var activo = float(res["totals"]["Activo"])
	var pasivo = float(res["totals"]["Pasivo"])
	var patrimonio = float(res["totals"]["Patrimonio"])
	var diff = activo - (pasivo + patrimonio)
	if abs(diff) <= 0.01:
		_safe_set_text(feedback, "❌ Revisa clasificaciones. Diferencia mínima: €%.2f" % diff)
		if feedback != null:
			feedback.modulate = AGENTS_PALETTE["error"]
		return
	_safe_set_text(feedback, "❌ El balance no cuadra: diferencia €%.2f. Reclasifica las facturas." % diff)
	if feedback != null:
		feedback.modulate = AGENTS_PALETTE["error"]
	return

# Helper para depuración: recolección de estado actual
func get_estado_actual() -> Dictionary:
	var estado = {"totales": {}, "clasificaciones": []}
	for key in col_map.keys():
		estado["totales"][key] = 0.0
		var slot = col_map[key]
		if slot == null:
			if debug:
				print("[Balance] Warning: get_estado_actual() slot missing for %s" % key)
			continue
		for child in slot.get_children():
			if child is BaseButton:
				var v = child.get("importe") if child.has_method("get") else (child.importe if "importe" in child else 0.0)
				var imp = 0.0
				if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
					imp = float(v)
				else:
					imp = float(str(v))
				estado["totales"][key] += imp
				# Recolectar clasificación con todos los campos necesarios
				var base_v = child.base if "base" in child else imp
				var iva_v = child.iva if "iva" in child else 21.0
				var naturaleza_v = child.naturaleza if "naturaleza" in child else "deudor"
				var naturaleza_contable_val = str(child.naturaleza_contable) if "naturaleza_contable" in child else key.to_upper()
				var clasificacion = {
					"id": child.factura_id if "factura_id" in child else "—",
					"concepto": child.get("concepto") if child.has_method("get") else (child.concepto if "concepto" in child else "—"),
					"tipo": key,
					"naturaleza_contable": naturaleza_contable_val,
					"importe": imp,
					"base": base_v,
					"iva": iva_v,
					"naturaleza": naturaleza_v
				}
				estado["clasificaciones"].append(clasificacion)
	return estado

func _apply_column_styles():
	var col_palette = {
		"Col_Activo": COLORS["Activo"],
		"Col_Pasivo": COLORS["Pasivo"],
		"Col_Patrimonio": COLORS["Patrimonio"],
		"Col_Ingresos": COLORS["Ingresos"],
		"Col_Gastos": COLORS["Gastos"]
	}
	for col_name in col_palette:
		var panel = contenedor_ui.get_node_or_null(col_name) as Panel
		if panel == null:
			continue
		var color = col_palette[col_name]
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(color, 0.1)
		sb.border_color = Color(color, 0.45)
		sb.border_width_left = 2
		sb.border_width_top = 2
		sb.border_width_right = 2
		sb.border_width_bottom = 2
		sb.set_corner_radius_all(8)
		panel.add_theme_stylebox_override("panel", sb)
		var tipo = str(col_name).replace("Col_", "")
		var label = panel.get_node_or_null("Label_" + tipo) as Label
		if label:
			label.add_theme_color_override("font_color", color)
			label.add_theme_font_size_override("font_size", 10)
		var slot = panel.get_node_or_null("Slot")
		if slot:
			var placeholder = slot.get_node_or_null("_drop_placeholder")
			if placeholder == null:
				placeholder = Label.new()
				placeholder.name = "_drop_placeholder"
				placeholder.text = "Arrastra aquí"
				placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				placeholder.add_theme_color_override("font_color", Color(color, 0.3))
				placeholder.add_theme_font_size_override("font_size", 8)
				placeholder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				placeholder.size_flags_vertical = Control.SIZE_EXPAND_FILL
				placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
				slot.add_child(placeholder)
			_update_placeholder_visibility(slot)

	if boton_validar:
		boton_validar.custom_minimum_size = Vector2(160, 45)
		var blue = Color8(33, 150, 243)
		var sb_n = StyleBoxFlat.new()
		sb_n.bg_color = blue
		sb_n.set_corner_radius_all(6)
		boton_validar.add_theme_stylebox_override("normal", sb_n)
		boton_validar.add_theme_color_override("font_color", Color.WHITE)
		boton_validar.add_theme_font_size_override("font_size", 10)
		var sb_h = StyleBoxFlat.new()
		sb_h.bg_color = Color8(25, 118, 210)
		sb_h.set_corner_radius_all(6)
		boton_validar.add_theme_stylebox_override("hover", sb_h)
		var sb_p = StyleBoxFlat.new()
		sb_p.bg_color = Color8(13, 71, 161)
		sb_p.set_corner_radius_all(6)
		boton_validar.add_theme_stylebox_override("pressed", sb_p)

func _update_placeholder_visibility(slot: Node):
	var placeholder = slot.get_node_or_null("_drop_placeholder")
	if placeholder == null:
		return
	var has_button = false
	for c in slot.get_children():
		if c is BaseButton:
			has_button = true
			break
	placeholder.visible = not has_button

func _play_button_vibration(btn: Control) -> void:
	var original_x = btn.position.x
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(btn, "position:x", original_x - 6, 0.03)
	tween.tween_property(btn, "position:x", original_x + 6, 0.03)
	tween.tween_property(btn, "position:x", original_x - 4, 0.03)
	tween.tween_property(btn, "position:x", original_x + 4, 0.03)
	tween.tween_property(btn, "position:x", original_x, 0.03)
