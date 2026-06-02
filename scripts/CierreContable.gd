extends "res://scripts/MinigameBase.gd"

const PIEZA_FACTURA_DRAG = preload("res://scenes/Minijuegos/PiezaFacturaDrag.tscn")
const SLOT_PANEL = preload("res://scenes/Minijuegos/SlotPanel.tscn")

var all_facturas: Dictionary = {}
var factura_ids: Array = []
var _payload_loaded: bool = false
var _navigating_away: bool = false

var paso_actual: int = 1
var resultado_bruto: float = 0.0
var resultado_ejercicio: float = 0.0
var total_ingresos: float = 0.0
var total_gastos: float = 0.0
var is_amount: float = 0.0

var cuentas_cerradas_count: int = 0
var total_cuentas_paso: int = 0

const CARD_SCENE = preload("res://scenes/Minijuegos/CardCuenta.tscn")
const DRAG_BUTTON_SCRIPT = preload("res://scripts/DragButton.gd")

var _drop_slot_script = null

func _get_drop_slot_script():
	if _drop_slot_script == null:
		_drop_slot_script = load("res://scripts/DropSlot.gd")
	return _drop_slot_script

var cuentas_container_1: VBoxContainer
var cuentas_container_2: VBoxContainer
var drop_zone_1: Panel
var drop_zone_2: Panel
var label_cerrado_1: Label
var label_cerrado_2: Label
var label_resumen: Label
var step_contents: Dictionary = {}
var hint_label: Label
var boton_ayuda
var boton_siguiente_paso
var progress_blocks: Array = []

# Paso 3 — IS
var is_slots: Array = []
var is_pool_container: Container
var is_progress_label: Label
var is_resultado_bruto_label: Label
var is_resultado_neto_label: Label
var is_label_instrucciones: Label

# Paso 4 — Asiento de cierre (3 bloques)
var paso4_block_container: VBoxContainer
var paso4_pool_container: Container
var paso4_block_title: Label
var paso4_block_progress: Label
var paso4_dots: Array = []
var paso4_resumen_bar: HBoxContainer
var boton_siguiente_bloque
var paso4_label_instrucciones: Label

var block_data: Array = []
var current_block_index: int = 0
var current_block_slots: Array = []
var drop_index_counter: int = 0

const CUENTA_LABELS = {
	700: "700 Ventas",
	705: "705 Prestaciones",
	600: "600 Compras",
	621: "621 Alquiler",
	623: "623 Suministros",
	629: "629 Otros Gastos",
	640: "640 Nóminas",
	100: "100 Capital",
	129: "129 Resultado",
	630: "630 Impuesto Sociedades",
	475: "475 Hda. Pda. IS"
}

func _ready():
	print("[CC] _ready()")
	_cache_ui()
	_wire_signals()
	_apply_styles()
	call_deferred("_deferred_init")
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)

func _deferred_init():
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("get_minigame_result"):
		var mr = gs.get_minigame_result()
		if typeof(mr) == TYPE_DICTIONARY and mr.has("processed_facturas"):
			var pf = mr["processed_facturas"]
			print("[CC] Found %d facturas via GameState" % len(pf))
			set_payload({"processed_facturas": pf, "stats": mr.get("stats", {})})
			return
	print("[CC] No hay datos en GameState. Esperando set_payload()...")
	_update_feedback("Cargando datos...", AGENTS_PALETTE["neutro"])

func _cache_ui():
	var vbox = get_node_or_null("MainMargin/PanelCierre/VBox")
	if vbox == null:
		return
	step_contents[1] = vbox.get_node_or_null("StepContainer/Step1Content")
	step_contents[2] = vbox.get_node_or_null("StepContainer/Step2Content")
	step_contents[3] = vbox.get_node_or_null("StepContainer/Step3Content")
	step_contents[4] = vbox.get_node_or_null("StepContainer/Step4Content")
	hint_label = vbox.get_node_or_null("HintLabel")
	boton_ayuda = vbox.get_node_or_null("HBoxAyuda/BotonAyuda")
	feedback_label = vbox.get_node_or_null("HBoxAyuda/FeedbackLabel")
	boton_siguiente_paso = vbox.get_node_or_null("HBoxSiguiente/BotonSiguientePaso")
	var pi = vbox.get_node_or_null("ProgressIndicator")
	if pi != null:
		progress_blocks = [
			pi.get_node_or_null("PasoBlock1"), pi.get_node_or_null("PasoBlock2"),
			pi.get_node_or_null("PasoBlock3"), pi.get_node_or_null("PasoBlock4")
		]

	if step_contents[1] != null:
		var h1 = step_contents[1].get_node_or_null("HBoxMain1")
		if h1 != null:
			var pc = h1.get_node_or_null("PanelCuentas1")
			if pc != null:
				var sc = pc.get_node_or_null("Scroll1")
				if sc != null:
					cuentas_container_1 = sc.get_node_or_null("CuentasContainer")
			var pd = h1.get_node_or_null("PanelDrop1")
			if pd != null:
				drop_zone_1 = pd.get_node_or_null("DropZone1")
				label_cerrado_1 = pd.get_node_or_null("LabelTotalCerrado")

	if step_contents[2] != null:
		var h2 = step_contents[2].get_node_or_null("HBoxMain2")
		if h2 != null:
			var pc2 = h2.get_node_or_null("PanelCuentas2")
			if pc2 != null:
				var sc2 = pc2.get_node_or_null("Scroll2")
				if sc2 != null:
					cuentas_container_2 = sc2.get_node_or_null("CuentasContainer")
			var pd2 = h2.get_node_or_null("PanelDrop2")
			if pd2 != null:
				drop_zone_2 = pd2.get_node_or_null("DropZone2")
				label_cerrado_2 = pd2.get_node_or_null("LabelTotalCerrado2")
		label_resumen = step_contents[2].get_node_or_null("LabelResumen")

	if step_contents[3] != null:
		is_label_instrucciones = step_contents[3].get_node_or_null("LabelInstrucciones3")
		is_resultado_bruto_label = step_contents[3].get_node_or_null("LabelResultadoBruto")
		is_resultado_neto_label = step_contents[3].get_node_or_null("LabelResultadoNeto")
		is_progress_label = step_contents[3].get_node_or_null("LabelProgresoIS")
		var asiento_is = step_contents[3].get_node_or_null("HBoxAsientoIS")
		if asiento_is != null:
			var debe = asiento_is.get_node_or_null("ColumnaDebeIS")
			if debe != null:
				var s1 = debe.get_node_or_null("SlotCuenta630")
				var s2 = debe.get_node_or_null("SlotImporte630")
				if s1 != null: is_slots.append(s1)
				if s2 != null: is_slots.append(s2)
			var haber = asiento_is.get_node_or_null("ColumnaHaberIS")
			if haber != null:
				var s3 = haber.get_node_or_null("SlotCuenta475")
				var s4 = haber.get_node_or_null("SlotImporte475")
				if s3 != null: is_slots.append(s3)
				if s4 != null: is_slots.append(s4)
		var pool_scroll = step_contents[3].get_node_or_null("PoolScrollIS")
		if pool_scroll != null:
			is_pool_container = pool_scroll.get_node_or_null("PoolContainerIS")

	if step_contents[4] != null:
		paso4_label_instrucciones = step_contents[4].get_node_or_null("LabelInstrucciones4")
		paso4_resumen_bar = step_contents[4].get_node_or_null("HBoxResumenBar4")
		paso4_block_title = step_contents[4].get_node_or_null("LabelBlockTitle")
		var sc4 = step_contents[4].get_node_or_null("ScrollBlock4")
		if sc4 != null:
			paso4_block_container = sc4.get_node_or_null("BlockRowsContainer4")
		var pool_scroll = step_contents[4].get_node_or_null("PoolScroll4")
		if pool_scroll != null:
			paso4_pool_container = pool_scroll.get_node_or_null("PoolContainer4")
		paso4_block_progress = step_contents[4].get_node_or_null("LabelBlockProgress4")
		boton_siguiente_bloque = step_contents[4].get_node_or_null("HBoxBlockNav4/BotonSiguienteBloque4")
		var bi = step_contents[4].get_node_or_null("HBoxBlockIndicator4")
		if bi != null:
			paso4_dots = [bi.get_node_or_null("BlockDot4_1"), bi.get_node_or_null("BlockDot4_2"), bi.get_node_or_null("BlockDot4_3")]

func _wire_signals():
	if boton_ayuda != null:
		boton_ayuda.pressed.connect(_on_boton_ayuda)
	if boton_siguiente_paso != null:
		boton_siguiente_paso.pressed.connect(_on_boton_siguiente_paso)
	if boton_siguiente_bloque != null:
		boton_siguiente_bloque.pressed.connect(_on_boton_siguiente_bloque)
	if drop_zone_1 != null and drop_zone_1.has_signal("ficha_colocada"):
		drop_zone_1.ficha_colocada.connect(_on_paso1_drop)
	if drop_zone_2 != null and drop_zone_2.has_signal("ficha_colocada"):
		drop_zone_2.ficha_colocada.connect(_on_paso2_drop)
	# IS slots wired dynamically

func _apply_styles():
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color8(30, 30, 40)
	bg.set_corner_radius_all(6)
	var panel = get_node_or_null("MainMargin/PanelCierre")
	if panel != null:
		panel.add_theme_stylebox_override("panel", bg)
	if feedback_label != null:
		feedback_label.add_theme_color_override("font_color", Color8(180, 180, 180))
	if boton_siguiente_paso != null:
		_setup_next_button(boton_siguiente_paso)
	if boton_siguiente_bloque != null:
		var lbl = boton_siguiente_bloque.get_node_or_null("Lbl_SiguienteTexto") as Label
		if lbl != null:
			lbl.add_theme_color_override("font_color", Color8(255, 255, 255))
		boton_siguiente_bloque.add_theme_stylebox_override("normal", _create_blue_stylebox())
		boton_siguiente_bloque.add_theme_stylebox_override("hover", _create_blue_stylebox(0.1))
		boton_siguiente_bloque.add_theme_stylebox_override("pressed", _create_blue_stylebox(0.2))

func _actualizar_progress_blocks():
	for i in range(progress_blocks.size()):
		var block = progress_blocks[i]
		if block == null:
			continue
		var sb := StyleBoxFlat.new()
		if i + 1 == paso_actual:
			sb.bg_color = Color8(33, 150, 243)
		elif i + 1 < paso_actual:
			sb.bg_color = Color8(76, 175, 80)
		else:
			sb.bg_color = Color8(80, 80, 90)
		sb.set_corner_radius_all(4)
		block.add_theme_stylebox_override("panel", sb)

# ==================== PAYLOAD ====================

func set_payload(data: Dictionary):
	if _payload_loaded:
		return
	_payload_loaded = true
	var incoming = data.get("processed_facturas", [])
	all_facturas.clear()
	factura_ids.clear()
	for f in incoming:
		if typeof(f) != TYPE_DICTIONARY:
			continue
		var fid = str(f.get("id", ""))
		if fid == "":
			continue
		all_facturas[fid] = f.duplicate(true)
		factura_ids.append(fid)
	print("[CC] Almacenadas %d facturas" % all_facturas.size())
	_calcular_totales()
	_setup_paso1()
	_mostrar_paso(1)

func _calcular_totales():
	total_ingresos = 0.0
	total_gastos = 0.0
	for fid in all_facturas:
		var f = all_facturas[fid]
		var nc = str(f.get("naturaleza_contable", "")).to_upper()
		var base = float(f.get("base_imponible", f.get("base", 0.0)))
		if nc in ["INGRESO", "INGRESOS"]:
			total_ingresos += base
		elif nc in ["GASTO", "GASTOS"]:
			total_gastos += base
	resultado_bruto = total_ingresos - total_gastos

	# Garantizar beneficio positivo para que el jugador siempre tenga IS que calcular
	if resultado_bruto <= 0.0:
		_generar_factura_relleno_beneficio()
		# Recalcular
		total_ingresos = 0.0
		total_gastos = 0.0
		for fid in all_facturas:
			var f = all_facturas[fid]
			var nc = str(f.get("naturaleza_contable", "")).to_upper()
			var base = float(f.get("base_imponible", f.get("base", 0.0)))
			if nc in ["INGRESO", "INGRESOS"]:
				total_ingresos += base
			elif nc in ["GASTO", "GASTOS"]:
				total_gastos += base
		resultado_bruto = total_ingresos - total_gastos

	print("[CC] Totales: Ingresos=%.2f, Gastos=%.2f, Resultado bruto=%.2f" % [total_ingresos, total_gastos, resultado_bruto])

func _generar_factura_relleno_beneficio():
	var deficit = total_gastos - total_ingresos
	var cantidad = max(deficit + 1.0, 10.0)
	var relleno_id = "RELLENO-%s" % Time.get_date_string_from_system().replace("-", "")
	var factura: Dictionary = {
		"id": relleno_id,
		"concepto": "Venta extra",
		"cuenta_pgc": 700,
		"naturaleza_contable": "INGRESO",
		"base_imponible": cantidad,
		"cuenta_cerrada": false,
		"iva_declarado": 21,
		"estado_validacion": "valida",
		"generado_por": "relleno_beneficio"
	}
	all_facturas[relleno_id] = factura
	factura_ids.append(relleno_id)
	print("[CC] Factura relleno beneficio generada: %s, cantidad=%.2f" % [relleno_id, cantidad])

# ==================== MOSTRAR PASO ====================

func _mostrar_paso(paso: int):
	paso_actual = paso
	for p in [1, 2, 3, 4]:
		if step_contents.has(p) and step_contents[p] != null:
			step_contents[p].visible = (p == paso)
	_actualizar_progress_blocks()

# ==================== PASO 1 — CERRAR INGRESOS ====================

func _setup_paso1():
	_limpiar_cuentas(1)
	cuentas_cerradas_count = 0
	total_cuentas_paso = 0
	var container = cuentas_container_1
	if container == null:
		return

	var grupos = _agrupar_por_cuenta("INGRESO")
	for g in grupos:
		var cta = g.cuenta
		var total = g.total
		# Check if all invoices for this cuenta are already closed
		var todas_cerradas = true
		for fid in all_facturas:
			var f = all_facturas[fid]
			var nc = str(f.get("naturaleza_contable", "")).to_upper()
			if nc not in ["INGRESO", "INGRESOS"]:
				continue
			if int(f.get("cuenta_pgc", 0)) != cta:
				continue
			if not f.get("cuenta_cerrada", false):
				todas_cerradas = false
				break
		if todas_cerradas:
			cuentas_cerradas_count += 1
			continue
		total_cuentas_paso += 1
		_crear_card_grupo(cta, total, container, false)

	_set_text(label_cerrado_1, "Cerrados: %d / %d" % [cuentas_cerradas_count, cuentas_cerradas_count + total_cuentas_paso])
	_set_text(step_contents[1].get_node_or_null("LabelInstrucciones1"), "Arrastra cada grupo de INGRESO al recuadro CIERRE")
	_update_feedback("Paso 1 — Cierra los ingresos por grupo contable", AGENTS_PALETTE["neutro"])
	print("[CC] Paso1: %d grupos ingreso, %d ya cerrados" % [total_cuentas_paso, cuentas_cerradas_count])

func _on_paso1_drop(slot_index: int, correcta: bool, data: Dictionary):
	if not correcta:
		return
	var cuenta = int(data.get("cuenta", 0))
	if cuenta == 0:
		return
	var fm = get_node_or_null("/root/FacturaManager")
	# Mark all invoices with this cuenta as closed
	for fid in all_facturas:
		var f = all_facturas[fid]
		var nc = str(f.get("naturaleza_contable", "")).to_upper()
		if nc not in ["INGRESO", "INGRESOS"]:
			continue
		if int(f.get("cuenta_pgc", 0)) != cuenta:
			continue
		f["cuenta_cerrada"] = true
		f["fecha_cierre"] = Time.get_date_string_from_system()
		all_facturas[fid] = f
		# Registrar intento por cada factura del grupo
		if fm != null and fm.has_method("registrar_intento"):
			fm.registrar_intento(fid, "CierreContable", true)
	cuentas_cerradas_count += 1
	total_cuentas_paso -= 1
	_remove_card_for_cuenta(cuenta, cuentas_container_1)
	_set_text(label_cerrado_1, "Cerrados: %d / %d" % [cuentas_cerradas_count, cuentas_cerradas_count + total_cuentas_paso])
	if total_cuentas_paso <= 0:
		_update_feedback("Todos los ingresos cerrados. Presiona Siguiente →", AGENTS_PALETTE["correcto"])
	else:
		_update_feedback("Grupo cerrado. Quedan %d." % total_cuentas_paso, AGENTS_PALETTE["neutro"])

# ==================== PASO 2 — CERRAR GASTOS ====================

func _setup_paso2():
	_limpiar_cuentas(2)
	cuentas_cerradas_count = 0
	total_cuentas_paso = 0
	var container = cuentas_container_2
	if container == null:
		return

	var grupos = _agrupar_por_cuenta("GASTO")
	for g in grupos:
		var cta = g.cuenta
		var total = g.total
		var todas_cerradas = true
		for fid in all_facturas:
			var f = all_facturas[fid]
			var nc = str(f.get("naturaleza_contable", "")).to_upper()
			if nc not in ["GASTO", "GASTOS"]:
				continue
			if int(f.get("cuenta_pgc", 0)) != cta:
				continue
			if not f.get("cuenta_cerrada", false):
				todas_cerradas = false
				break
		if todas_cerradas:
			cuentas_cerradas_count += 1
			continue
		total_cuentas_paso += 1
		_crear_card_grupo(cta, total, container, false)

	_set_text(label_cerrado_2, "Cerrados: %d / %d" % [cuentas_cerradas_count, cuentas_cerradas_count + total_cuentas_paso])
	_set_text(step_contents[2].get_node_or_null("LabelInstrucciones2"), "Arrastra cada grupo de GASTO al recuadro CIERRE")
	_set_text(label_resumen, "Ingresos: %.2f€  |  Gastos: %.2f€  |  Resultado bruto: %.2f€ (%s)" % [
		total_ingresos, total_gastos, abs(resultado_bruto),
		"Beneficio" if resultado_bruto >= 0 else "Perdida"
	])
	_update_feedback("Paso 2 — Cierra los gastos por grupo contable", AGENTS_PALETTE["neutro"])
	print("[CC] Paso2: %d grupos gasto, %d ya cerrados" % [total_cuentas_paso, cuentas_cerradas_count])

func _on_paso2_drop(slot_index: int, correcta: bool, data: Dictionary):
	if not correcta:
		return
	var cuenta = int(data.get("cuenta", 0))
	if cuenta == 0:
		return
	var fm = get_node_or_null("/root/FacturaManager")
	for fid in all_facturas:
		var f = all_facturas[fid]
		var nc = str(f.get("naturaleza_contable", "")).to_upper()
		if nc not in ["GASTO", "GASTOS"]:
			continue
		if int(f.get("cuenta_pgc", 0)) != cuenta:
			continue
		f["cuenta_cerrada"] = true
		f["fecha_cierre"] = Time.get_date_string_from_system()
		all_facturas[fid] = f
		if fm != null and fm.has_method("registrar_intento"):
			fm.registrar_intento(fid, "CierreContable", true)
	cuentas_cerradas_count += 1
	total_cuentas_paso -= 1
	_remove_card_for_cuenta(cuenta, cuentas_container_2)
	_set_text(label_cerrado_2, "Cerrados: %d / %d" % [cuentas_cerradas_count, cuentas_cerradas_count + total_cuentas_paso])
	if total_cuentas_paso <= 0:
		_update_feedback("Todos los gastos cerrados. Presiona Siguiente →", AGENTS_PALETTE["correcto"])
	else:
		_update_feedback("Grupo cerrado. Quedan %d." % total_cuentas_paso, AGENTS_PALETTE["neutro"])

# ==================== HELPERS COMPARTIDOS ====================

func _crear_card_grupo(cuenta: int, total: float, container: VBoxContainer, es_senuelo: bool):
	if container == null:
		return
	var card = CARD_SCENE.instantiate()
	var label = CUENTA_LABELS.get(cuenta, "Cuenta %d" % cuenta)
	card.set_label_text("%s: %.2f€" % [label, total])
	card.set_drag_payload({"type": "cierre_cuenta", "label": label, "cuenta": cuenta, "total": total, "senuelo": es_senuelo})
	container.add_child(card)

func _remove_card_for_cuenta(cuenta: int, container: VBoxContainer):
	if container == null:
		return
	for child in container.get_children():
		if not "drag_payload" in child:
			continue
		var pd = child.get("drag_payload")
		if typeof(pd) == TYPE_DICTIONARY and int(pd.get("cuenta", 0)) == cuenta:
			child.queue_free()
			return

func _find_card_for_cuenta(cuenta: int, container: VBoxContainer):
	if container == null:
		return null
	for child in container.get_children():
		if not "drag_payload" in child:
			continue
		var pd = child.get("drag_payload")
		if typeof(pd) == TYPE_DICTIONARY and int(pd.get("cuenta", 0)) == cuenta:
			return child
	return null

func _shake_card_cuenta(cuenta: int):
	for c in [cuentas_container_1, cuentas_container_2]:
		var card = _find_card_for_cuenta(cuenta, c)
		if card != null:
			_shake_card(card)
			return


func _shake_card(card):
	var original_color = card.modulate
	card.modulate = Color8(229, 57, 53)
	var tween = create_tween()
	tween.tween_property(card, "rotation_degrees", -4.0, 0.04)
	tween.tween_property(card, "rotation_degrees", 4.0, 0.04)
	tween.tween_property(card, "rotation_degrees", -4.0, 0.04)
	tween.tween_property(card, "rotation_degrees", 4.0, 0.04)
	tween.tween_property(card, "rotation_degrees", 0.0, 0.04)
	await get_tree().create_timer(0.5).timeout
	if is_instance_valid(card):
		card.modulate = original_color

func _obtener_senuelos(tipo_excluir: String, max_count: int) -> Array:
	var result: Array = []
	var candidates: Array = []
	for fid in all_facturas:
		var f = all_facturas[fid]
		var nc = str(f.get("naturaleza_contable", "")).to_upper()
		if nc in [tipo_excluir, tipo_excluir + "S"]:
			continue
		if f.get("cuenta_cerrada", false):
			continue
		candidates.append({"fid": fid, "f": f})
	candidates.shuffle()
	var count = min(max_count, candidates.size())
	for i in range(count):
		result.append(candidates[i])
	return result

func _limpiar_cuentas(paso: int):
	var container = cuentas_container_1 if paso == 1 else cuentas_container_2
	if container == null:
		return
	for child in container.get_children():
		child.queue_free()

func _set_text(lbl: Label, txt: String):
	if lbl != null:
		lbl.text = txt

# ==================== PASO 3 — IMPUESTO DE SOCIEDADES ====================

func _setup_paso3_is():
	is_amount = resultado_bruto * 0.25
	if is_amount < 0: is_amount = 0

	_set_text(is_label_instrucciones, "Calcula el Impuesto de Sociedades")
	_set_text(is_resultado_bruto_label, "Resultado antes de IS: %.2f€  |  Tipo: 25%%" % resultado_bruto)
	_set_text(is_resultado_neto_label, "")
	_set_text(is_progress_label, "Colocadas: 0 / %d" % _is_hidden_count())

	# Zero IS: auto-complete
	if is_amount == 0.0:
		resultado_ejercicio = resultado_bruto
		_set_text(is_resultado_neto_label, "Resultado neto: %.2f€ (sin IS)" % resultado_ejercicio)
		_update_feedback("No hay IS que pagar. Presiona Siguiente →", AGENTS_PALETTE["correcto"])
		return

	# Reset slots
	for s in is_slots:
		if s == null: continue
		s.slot_ocupado = false
		s.remove_theme_stylebox_override("panel")
		_set_slot_child_text(s, "?")

	# Set expected values
	var importe_str = "%.2f" % is_amount
	if is_slots.size() >= 1 and is_slots[0] != null:
		is_slots[0].texto_esperado = "630"
		is_slots[0].set_meta("is_hidden", str("630") != "630")  # always visible
	if is_slots.size() >= 2 and is_slots[1] != null:
		is_slots[1].texto_esperado = importe_str
		is_slots[1].set_meta("is_hidden", true)
	if is_slots.size() >= 3 and is_slots[2] != null:
		is_slots[2].texto_esperado = "475"
		is_slots[2].set_meta("is_hidden", str("475") != "475")
	if is_slots.size() >= 4 and is_slots[3] != null:
		is_slots[3].texto_esperado = importe_str
		is_slots[3].set_meta("is_hidden", true)

	# Build fichas pool
	for c in is_pool_container.get_children():
		c.queue_free()
	var used: Dictionary = {}
	for s in is_slots:
		if s == null: continue
		if !s.get_meta("is_hidden", false): continue
		var label = s.texto_esperado
		if used.has(label): continue
		used[label] = true
		var btn = PIEZA_FACTURA_DRAG.instantiate()
		btn.script = DRAG_BUTTON_SCRIPT
		var display_str = "%s€" % label if label.find(".") >= 0 else CUENTA_LABELS.get(int(label), label)
		var lbl = _make_tb_label(btn)
		lbl.text = display_str
		btn.custom_minimum_size = Vector2(120, 32)
		btn.set_drag_payload({"type": "cierre_ficha", "label": label, "value": label, "senuelo": false})
		is_pool_container.add_child(btn)
		# Add a second copy of importe (same value needed on both sides)
		if label == importe_str:
			var btn2 = PIEZA_FACTURA_DRAG.instantiate()
			btn2.script = DRAG_BUTTON_SCRIPT
			var lbl2 = _make_tb_label(btn2)
			lbl2.text = display_str
			btn2.custom_minimum_size = Vector2(120, 32)
			btn2.set_drag_payload({"type": "cierre_ficha", "label": label, "value": label, "senuelo": false})
			is_pool_container.add_child(btn2)

	# Add señuelos (wrong amounts)
	var senuelos_importes = [is_amount * 0.5, is_amount * 0.1, is_amount * 1.5, is_amount * 0.75]
	for v in senuelos_importes:
		var label_str = "%.2f" % v
		if used.has(label_str) or v == is_amount:
			continue
		used[label_str] = true
		var btn = PIEZA_FACTURA_DRAG.instantiate()
		btn.script = DRAG_BUTTON_SCRIPT
		var lbl = _make_tb_label(btn)
		lbl.text = "%s€" % label_str
		btn.custom_minimum_size = Vector2(120, 32)
		btn.set_drag_payload({"type": "cierre_ficha", "label": label_str, "value": label_str, "senuelo": true})
		is_pool_container.add_child(btn)
		if is_pool_container.get_child_count() >= 6:
			break

	# Non-hidden slots: pre-fill and lock
	for s in is_slots:
		if s == null: continue
		if !s.get_meta("is_hidden", false):
			s.slot_ocupado = true
			_set_slot_child_text(s, s.texto_esperado)

	# Wire slot signals
	for s in is_slots:
		if s == null: continue
		if s.has_signal("ficha_colocada"):
			if not s.ficha_colocada.is_connected(_on_paso3_is_drop):
				s.ficha_colocada.connect(_on_paso3_is_drop)

	print("[CC] IS: amount=%.2f, hidden=%d" % [is_amount, _is_hidden_count()])

func _is_hidden_count() -> int:
	var c = 0
	for s in is_slots:
		if s != null and s.get_meta("is_hidden", false):
			c += 1
	return c

func _set_slot_child_text(slot: Panel, txt: String):
	for c in slot.get_children():
		if c is Label:
			c.text = txt
			return
	var lbl = Label.new()
	lbl.text = txt
	lbl.add_theme_color_override("font_color", Color8(120, 120, 120))
	lbl.add_theme_font_size_override("font_size", 9)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slot.add_child(lbl)

func _on_paso3_is_drop(slot_index: int, correcta: bool, data: Dictionary):
	if not correcta:
		_update_feedback("Importe incorrecto", AGENTS_PALETTE["error"])
		return
	var placed = 0
	var total_hidden = _is_hidden_count()
	for s in is_slots:
		if s != null and s.get_meta("is_hidden", false) and s.slot_ocupado:
			placed += 1
	_set_text(is_progress_label, "Colocadas: %d / %d" % [placed, total_hidden])
	if placed >= total_hidden:
		_generar_factura_is()
		_set_text(is_resultado_neto_label, "Resultado neto: %.2f€" % resultado_ejercicio)
		_update_feedback("IS calculado: %.2f€. Resultado neto: %.2f€. Presiona Siguiente →" % [is_amount, resultado_ejercicio], AGENTS_PALETTE["correcto"])

	# Also show the placed value on the slot for better UX
	for s in is_slots:
		if s == null: continue
		if s.slot_ocupado and s.get_meta("is_hidden", false):
			_set_slot_child_text(s, s.texto_esperado)

func _generar_factura_is():
	is_amount = resultado_bruto * 0.25
	if is_amount < 0: is_amount = 0
	var is_id = "IS-%s" % Time.get_date_string_from_system().replace("-", "")
	var factura_is: Dictionary = {
		"id": is_id,
		"concepto": "Impuesto de Sociedades",
		"cuenta_pgc": 630,
		"naturaleza_contable": "GASTO",
		"base_imponible": is_amount,
		"cuenta_cerrada": true,
		"fecha_cierre": Time.get_date_string_from_system(),
		"generado_por": "cierre_is",
		"iva_declarado": 0,
		"estado_validacion": "valida"
	}
	all_facturas[is_id] = factura_is
	factura_ids.append(is_id)
	resultado_ejercicio = resultado_bruto - is_amount
	print("[CC] IS factura generada: %s, amount=%.2f, resultado neto=%.2f" % [is_id, is_amount, resultado_ejercicio])

# ==================== PASO 4 — ASIENTO DE CIERRE (3 BLOQUES) ====================

func _setup_paso4_asiento():
	drop_index_counter = 0
	current_block_index = 0
	block_data = _compute_block_data()
	_set_resumen_bar_p4()
	_render_current_block()

func _set_resumen_bar_p4():
	if paso4_resumen_bar == null:
		return
	var parts = paso4_resumen_bar.get_children()
	if parts.size() >= 5:
		_set_text(parts[0], "Ingresos: %.2f€" % total_ingresos)
		_set_text(parts[2], "Gastos: %.2f€" % total_gastos)
		var signo = "Beneficio" if resultado_ejercicio >= 0 else "Perdida"
		_set_text(parts[4], "Resultado: %.2f€ (%s)" % [abs(resultado_ejercicio), signo])

func _compute_block_data() -> Array:
	var grupos_ingreso = _agrupar_por_cuenta("INGRESO")
	var grupos_gasto = _agrupar_por_cuenta("GASTO")

	# Compute real totals including any IS factura generated in paso 3
	var total_ingresos_cierre = 0.0
	for g in grupos_ingreso:
		total_ingresos_cierre += g.total
	var total_gastos_cierre = 0.0
	for g in grupos_gasto:
		total_gastos_cierre += g.total

	var signo = 1 if resultado_ejercicio >= 0 else -1
	var r_abs = abs(resultado_ejercicio)

	var blocks: Array = []

	# Bloque 1: Cierre de Ingresos
	var b1_entries: Array = []
	for g in grupos_ingreso:
		b1_entries.append({
			"side": "debe",
			"cuenta": str(g.cuenta),
			"importe": g.total,
			"cuenta_label": CUENTA_LABELS.get(g.cuenta, str(g.cuenta))
		})
	b1_entries.append({
		"side": "haber",
		"cuenta": "129",
		"importe": total_ingresos_cierre,
		"cuenta_label": CUENTA_LABELS[129]
	})
	var s1 = _obtener_senuelos_cuentas_para_bloque(["ACTIVO", "PASIVO"], 2)
	blocks.append({"title": "Bloque 1: Cierre de Ingresos", "entries": b1_entries, "senuelos_cuenta": s1})

	# Bloque 2: Cierre de Gastos
	var b2_entries: Array = []
	b2_entries.append({
		"side": "debe",
		"cuenta": "129",
		"importe": total_gastos_cierre,
		"cuenta_label": CUENTA_LABELS[129]
	})
	for g in grupos_gasto:
		b2_entries.append({
			"side": "haber",
			"cuenta": str(g.cuenta),
			"importe": g.total,
			"cuenta_label": CUENTA_LABELS.get(g.cuenta, str(g.cuenta))
		})
	var s2 = _obtener_senuelos_cuentas_para_bloque(["PATRIMONIO", "ACTIVO"], 2)
	blocks.append({"title": "Bloque 2: Cierre de Gastos", "entries": b2_entries, "senuelos_cuenta": s2})

	# Bloque 3: Traspaso a Patrimonio
	var b3_entries: Array = []
	if signo >= 0:
		b3_entries.append({"side": "debe", "cuenta": "129", "importe": r_abs, "cuenta_label": CUENTA_LABELS[129]})
		b3_entries.append({"side": "haber", "cuenta": "100", "importe": r_abs, "cuenta_label": CUENTA_LABELS[100]})
	else:
		b3_entries.append({"side": "debe", "cuenta": "100", "importe": r_abs, "cuenta_label": CUENTA_LABELS[100]})
		b3_entries.append({"side": "haber", "cuenta": "129", "importe": r_abs, "cuenta_label": CUENTA_LABELS[129]})
	var s3 = _obtener_senuelos_cuentas_para_bloque(["PASIVO"], 2)
	blocks.append({"title": "Bloque 3: Traspaso a Patrimonio", "entries": b3_entries, "senuelos_cuenta": s3})

	print("[CC] Blocks computed: %d, %d, %d entries" % [b1_entries.size(), b2_entries.size(), b3_entries.size()])
	return blocks

func _agrupar_por_cuenta(naturaleza: String) -> Array:
	var grupos: Dictionary = {}
	for fid in all_facturas:
		var f = all_facturas[fid]
		var nc = str(f.get("naturaleza_contable", "")).to_upper()
		if nc not in [naturaleza, naturaleza + "S"]:
			continue
		var cta = int(f.get("cuenta_pgc", 0))
		if cta == 0:
			continue
		var base = float(f.get("base_imponible", f.get("base", 0.0)))
		if not grupos.has(cta):
			grupos[cta] = 0.0
		grupos[cta] += base
	var result: Array = []
	for cta in grupos:
		result.append({"cuenta": cta, "total": grupos[cta]})
	result.sort_custom(func(a, b): return a.cuenta < b.cuenta)
	return result

func _obtener_senuelos_cuentas_para_bloque(tipos: Array, max_count: int) -> Array:
	var used: Dictionary = {}
	var result: Array = []
	var candidates: Array = []
	for fid in all_facturas:
		var f = all_facturas[fid]
		var nc = str(f.get("naturaleza_contable", "")).to_upper()
		var found = false
		for t in tipos:
			if nc == t or nc == t + "S":
				found = true
				break
		if not found:
			continue
		var cta = int(f.get("cuenta_pgc", 0))
		if cta == 0 or used.has(cta):
			continue
		used[cta] = true
		candidates.append({"cuenta": cta, "label": CUENTA_LABELS.get(cta, str(cta))})
	candidates.shuffle()
	for i in range(min(max_count, candidates.size())):
		result.append(candidates[i])
	return result

func _render_current_block():
	_clear_block_ui()
	if current_block_index >= block_data.size():
		return
	var block = block_data[current_block_index]

	_set_text(paso4_block_title, block.title)
	current_block_slots.clear()
	_update_dot_indicator()

	var debe_entries: Array = []
	var haber_entries: Array = []
	for e in block.entries:
		if e.side == "debe":
			debe_entries.append(e)
		else:
			haber_entries.append(e)

	var num_rows = max(debe_entries.size(), haber_entries.size())

	var col_debe = paso4_block_container.get_node("TableHBox/ColDebe") as VBoxContainer
	var col_sep = paso4_block_container.get_node("TableHBox/ColSep") as VBoxContainer
	var col_haber = paso4_block_container.get_node("TableHBox/ColHaber") as VBoxContainer
	# Limpiar filas anteriores (dejar cabeceras)
	while col_debe.get_child_count() > 1:
		col_debe.get_child(col_debe.get_child_count() - 1).queue_free()
	while col_sep.get_child_count() > 1:
		col_sep.get_child(col_sep.get_child_count() - 1).queue_free()
	while col_haber.get_child_count() > 1:
		col_haber.get_child(col_haber.get_child_count() - 1).queue_free()

	for i in range(num_rows):
		if i < debe_entries.size():
			col_debe.add_child(_crear_fila_entrada(debe_entries[i]))
		else:
			var spacer = Control.new()
			spacer.custom_minimum_size = Vector2(0, 36)
			col_debe.add_child(spacer)

		var sep_lbl = Label.new()
		sep_lbl.text = "  →  "
		sep_lbl.add_theme_color_override("font_color", Color8(150, 150, 150))
		sep_lbl.add_theme_font_size_override("font_size", 9)
		sep_lbl.custom_minimum_size = Vector2(40, 24)
		col_sep.add_child(sep_lbl)

		if i < haber_entries.size():
			col_haber.add_child(_crear_fila_entrada(haber_entries[i]))
		else:
			var spacer = Control.new()
			spacer.custom_minimum_size = Vector2(0, 36)
			col_haber.add_child(spacer)

	var hidden_in_block = 0
	for s in current_block_slots:
		if s.get_meta("is_hidden", false):
			hidden_in_block += 1
	_set_text(paso4_block_progress, "Colocadas: 0 / %d" % hidden_in_block)

	var pool_fichas = _build_fichas_for_block(block)
	for fb in pool_fichas:
		if paso4_pool_container != null:
			paso4_pool_container.add_child(fb)

	for s in current_block_slots:
		if s.has_signal("ficha_colocada"):
			if not s.ficha_colocada.is_connected(_on_paso4_drop):
				s.ficha_colocada.connect(_on_paso4_drop)

	if boton_siguiente_bloque != null:
		var lbl = boton_siguiente_bloque.get_node_or_null("Lbl_SiguienteTexto") as Label
		if lbl != null:
			if current_block_index >= block_data.size() - 1:
				lbl.text = "Validar y terminar"
			else:
				lbl.text = "Siguiente bloque →"

	print("[CC] Render block %d: %d slots, %d fichas" % [current_block_index, current_block_slots.size(), pool_fichas.size()])

func _crear_fila_entrada(entry: Dictionary) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.custom_minimum_size = Vector2(0, 36)

	var is_cuenta_hidden = (randi() % 100) < 55
	var is_importe_hidden = (randi() % 100) < 55
	if entry.cuenta == "129" and (randi() % 100) < 30:
		is_cuenta_hidden = false
	if entry.cuenta == "129" and (randi() % 100) < 30:
		is_importe_hidden = false
	if not is_cuenta_hidden and not is_importe_hidden:
		if randi() % 2 == 0:
			is_cuenta_hidden = true
		else:
			is_importe_hidden = true

	var cuenta_str = entry.cuenta_label
	var importe_str = "%.2f" % entry.importe

	if is_cuenta_hidden:
		var slot = SLOT_PANEL.instantiate()
		slot.texto_esperado = entry.cuenta
		slot.slot_index = drop_index_counter
		slot.custom_minimum_size = Vector2(140, 32)
		slot.set_meta("block_index", current_block_index)
		slot.set_meta("entry_label", entry.cuenta)
		slot.set_meta("es_cuenta", true)
		slot.set_meta("is_hidden", true)
		current_block_slots.append(slot)
		drop_index_counter += 1
		row.add_child(slot)
	else:
		var lbl = Label.new()
		lbl.text = cuenta_str
		lbl.add_theme_font_size_override("font_size", 9)
		lbl.custom_minimum_size = Vector2(140, 32)
		lbl.valign = 1
		row.add_child(lbl)

	var arrow = Label.new()
	arrow.text = " → "
	arrow.add_theme_color_override("font_color", Color8(180, 180, 180))
	arrow.add_theme_font_size_override("font_size", 9)
	row.add_child(arrow)

	if is_importe_hidden:
		var slot = SLOT_PANEL.instantiate()
		slot.texto_esperado = importe_str
		slot.slot_index = drop_index_counter
		slot.custom_minimum_size = Vector2(100, 32)
		slot.set_meta("block_index", current_block_index)
		slot.set_meta("entry_label", importe_str)
		slot.set_meta("es_cuenta", false)
		slot.set_meta("is_hidden", true)
		current_block_slots.append(slot)
		drop_index_counter += 1
		row.add_child(slot)
	else:
		var lbl = Label.new()
		lbl.text = "%s€" % importe_str
		lbl.add_theme_font_size_override("font_size", 9)
		lbl.custom_minimum_size = Vector2(100, 32)
		lbl.valign = 1
		row.add_child(lbl)

	return row

func _build_fichas_for_block(block: Dictionary) -> Array:
	var fichas: Array = []
	var used_labels: Dictionary = {}

	for s in current_block_slots:
		if not s.get_meta("is_hidden", false):
			continue
		var label = s.texto_esperado
		if used_labels.has(label):
			continue
		used_labels[label] = true
		var is_cuenta = s.get_meta("es_cuenta", false)
		var display_str = label
		if is_cuenta:
			if label.is_valid_int():
				var l_int = int(label)
				if CUENTA_LABELS.has(l_int):
					display_str = CUENTA_LABELS[l_int]
		else:
			display_str = "%s€" % label
		var btn = PIEZA_FACTURA_DRAG.instantiate()
		btn.script = DRAG_BUTTON_SCRIPT
		var lbl = _make_tb_label(btn)
		lbl.text = display_str
		btn.custom_minimum_size = Vector2(120, 32)
		btn.set_drag_payload({"type": "cierre_ficha", "label": label, "value": label, "es_cuenta": is_cuenta, "senuelo": false})
		fichas.append(btn)

	for s in block.get("senuelos_cuenta", []):
		var label_str = str(s.cuenta)
		if used_labels.has(label_str):
			continue
		used_labels[label_str] = true
		var btn = PIEZA_FACTURA_DRAG.instantiate()
		btn.script = DRAG_BUTTON_SCRIPT
		var lbl = _make_tb_label(btn)
		lbl.text = s.label
		btn.custom_minimum_size = Vector2(120, 32)
		btn.set_drag_payload({"type": "cierre_ficha", "label": label_str, "value": label_str, "es_cuenta": true, "senuelo": true})
		fichas.append(btn)

	fichas.shuffle()
	return fichas

func _clear_block_ui():
	if paso4_block_container != null:
		var col_debe = paso4_block_container.get_node_or_null("TableHBox/ColDebe") as VBoxContainer
		var col_sep = paso4_block_container.get_node_or_null("TableHBox/ColSep") as VBoxContainer
		var col_haber = paso4_block_container.get_node_or_null("TableHBox/ColHaber") as VBoxContainer
		for col in [col_debe, col_sep, col_haber]:
			if col == null:
				continue
			while col.get_child_count() > 1:
				col.get_child(col.get_child_count() - 1).queue_free()
	if paso4_pool_container != null:
		for c in paso4_pool_container.get_children():
			c.queue_free()
	current_block_slots.clear()

func _update_dot_indicator():
	for i in range(min(paso4_dots.size(), 3)):
		var dot = paso4_dots[i]
		if dot == null:
			continue
		var sb := StyleBoxFlat.new()
		if i < current_block_index:
			sb.bg_color = Color8(76, 175, 80)
		elif i == current_block_index:
			sb.bg_color = Color8(33, 150, 243)
		else:
			sb.bg_color = Color8(80, 80, 90)
		sb.set_corner_radius_all(6)
		dot.add_theme_stylebox_override("panel", sb)

# ---------- PASO 4 DROP HANDLER ----------

func _on_paso4_drop(slot_index: int, correcta: bool, data: Dictionary):
	if not correcta:
		if data.get("senuelo", false):
			_update_feedback("Esa cuenta no pertenece al asiento de cierre", AGENTS_PALETTE["error"])
		return
	if data.get("senuelo", false):
		_update_feedback("Esa cuenta no pertenece al asiento de cierre", AGENTS_PALETTE["error"])
		return

	var hidden_count = 0
	var placed_count = 0
	for s in current_block_slots:
		if s.get_meta("is_hidden", false):
			hidden_count += 1
			if s.slot_ocupado:
				placed_count += 1
	_set_text(paso4_block_progress, "Colocadas: %d / %d" % [placed_count, hidden_count])
	_update_feedback("Correcto! %d/%d" % [placed_count, hidden_count], AGENTS_PALETTE["correcto"])

	if placed_count >= hidden_count:
		_update_feedback("Bloque completado. Presiona 'Siguiente bloque →'", AGENTS_PALETTE["correcto"])

# ---------- BOTON SIGUIENTE BLOQUE ----------

func _on_boton_siguiente_bloque():
	var hidden_count = 0
	var placed_count = 0
	for s in current_block_slots:
		if s.get_meta("is_hidden", false):
			hidden_count += 1
			if s.slot_ocupado:
				placed_count += 1

	if placed_count < hidden_count:
		_update_feedback("Faltan %d fichas por colocar." % (hidden_count - placed_count), AGENTS_PALETTE["error"])
		return

	if current_block_index < block_data.size() - 1:
		current_block_index += 1
		_render_current_block()
		_update_feedback("Bloque %d de %d" % [current_block_index + 1, block_data.size()], AGENTS_PALETTE["neutro"])
	else:
		_completar_cierre()
		_finalizar()

# ==================== BOTON SIGUIENTE PASO ====================

func _on_boton_siguiente_paso():
	print("[CC] BotonSiguientePaso. Paso actual: %d" % paso_actual)
	if paso_actual == 1:
		if total_cuentas_paso > 0:
			_update_feedback("Faltan %d ingresos por cerrar." % total_cuentas_paso, AGENTS_PALETTE["error"])
			return
		_setup_paso2()
		_mostrar_paso(2)
		_update_feedback("Ahora cierra los gastos.", AGENTS_PALETTE["neutro"])
	elif paso_actual == 2:
		if total_cuentas_paso > 0:
			_update_feedback("Faltan %d gastos por cerrar." % total_cuentas_paso, AGENTS_PALETTE["error"])
			return
		_setup_paso3_is()
		_mostrar_paso(3)
		_update_feedback("Calcula el Impuesto de Sociedades.", AGENTS_PALETTE["neutro"])
	elif paso_actual == 3:
		if is_amount > 0:
			var all_filled = true
			for s in is_slots:
				if s != null and s.get_meta("is_hidden", false) and not s.slot_ocupado:
					all_filled = false
					break
			if not all_filled:
				_update_feedback("Completa el asiento del IS primero.", AGENTS_PALETTE["error"])
				return
		_setup_paso4_asiento()
		_mostrar_paso(4)
		_update_feedback("Completa el asiento de cierre bloque por bloque.", AGENTS_PALETTE["neutro"])
	elif paso_actual == 4:
		_update_feedback("Usa 'Siguiente bloque →' dentro del paso 4.", AGENTS_PALETTE["error"])

# ==================== FINALIZAR ====================

func _completar_cierre():
	for fid in all_facturas:
		var f = all_facturas[fid]
		f["cierre_realizado"] = true
		f["resultado_ejercicio"] = resultado_ejercicio
		all_facturas[fid] = f

func _finalizar():
	_update_feedback("Cierre contable completado. Resultado neto: %.2f€" % resultado_ejercicio, AGENTS_PALETTE["correcto"])
	boton_siguiente_bloque.visible = false
	if boton_siguiente_paso != null:
		var lbl = boton_siguiente_paso.get_node_or_null("Lbl_SiguienteTexto") as Label
		if lbl != null:
			lbl.text = "Menu Principal"
		if boton_siguiente_paso.pressed.is_connected(_on_boton_siguiente_paso):
			boton_siguiente_paso.pressed.disconnect(_on_boton_siguiente_paso)
		boton_siguiente_paso.pressed.connect(_on_boton_siguiente_final_pressed)

func _on_boton_siguiente_final_pressed():
	if _navigating_away:
		return
	_navigating_away = true
	# Registrar skip para facturas no cerradas
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("registrar_skip"):
		for fid in all_facturas:
			var f = all_facturas[fid]
			if not f.get("cuenta_cerrada", false):
				fm.registrar_skip(fid, "CierreContable")
	var out_payload: Dictionary = {
		"success": true,
		"processed_facturas": _facturas_as_array(all_facturas),
		"cierre_result": {
			"resultado_ejercicio": resultado_ejercicio,
			"completado": true
		}
	}
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(out_payload.duplicate(true))
	emit_signal("minijuego_completado", out_payload)

# ==================== AYUDA ====================

func _on_boton_ayuda():
	if hint_label == null:
		return
	var msgs = {
		1: "Paso 1: Arrastra cada INGRESO al recuadro azul. Los GASTO son senuelos.",
		2: "Paso 2: Arrastra cada GASTO al recuadro azul. Los INGRESO son senuelos.",
		3: "Paso 3: Calcula el 25%% del resultado bruto. Arrastra el importe correcto al Debe (630) y al Haber (475).",
		4: "Paso 4: Hay 3 bloques. Arrastra las fichas a los huecos '?' para completar el asiento de cierre."
	}
	hint_label.text = msgs.get(paso_actual, "")
	await get_tree().create_timer(4.0).timeout
	if hint_label != null:
		hint_label.text = ""
