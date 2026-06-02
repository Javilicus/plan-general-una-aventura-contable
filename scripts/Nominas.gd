extends "res://scripts/MinigameBase.gd"

const FICHA_NOMINA = preload("res://scenes/Minijuegos/FichaNomina.tscn")

const ORDEN_OFICIAL := [
	"salario_base", "complementos", "horas_extra", "prorrata", "especie",
	"bonus", "vacaciones", "complemento_it",
	"anticipo", "embargo", "cotizaciones", "irpf"
]

const CONCEPTOS := {
	"salario_base":   {"label": "Salario Base",       "tipo": "devengo",   "bc": true,  "bi": true},
	"complementos":   {"label": "Complementos",        "tipo": "devengo",   "bc": true,  "bi": true},
	"horas_extra":    {"label": "Horas Extra",         "tipo": "devengo",   "bc": true,  "bi": true},
	"prorrata":       {"label": "Prorrata Pagas",      "tipo": "devengo",   "bc": true,  "bi": true},
	"especie":        {"label": "Retrib. Especie",     "tipo": "devengo",   "bc": true,  "bi": true},
	"bonus":          {"label": "Bonus",               "tipo": "devengo",   "bc": false, "bi": true},
	"vacaciones":     {"label": "Vacaciones no disfr.", "tipo": "devengo",  "bc": true,  "bi": true},
	"complemento_it": {"label": "Compl. IT",           "tipo": "devengo",   "bc": false, "bi": true},
	"anticipo":       {"label": "Anticipo",            "tipo": "deduccion"},
	"embargo":        {"label": "Embargo",             "tipo": "deduccion"},
	"cotizaciones":   {"label": "Cotizaciones SS",     "tipo": "deduccion"},
	"irpf":           {"label": "IRPF",                "tipo": "deduccion"},
}

var pipeline_facturas: Array = []
var facturas_generadas: Array = []
var npcs: Array = []
var current_idx: int = 0
var _payload_loaded: bool = false
var _navigating_away: bool = false
var boton_siguiente = null

var lbl_factura_info: Label
var lbl_factura_conc: Label
var lbl_factura_base: Label
var feedback_label_interno: Label
var grid: VBoxContainer
var btn_validar
var lbl_tipo: Label

var lbl_bruto: Label
var lbl_base_cot: Label
var lbl_base_irpf: Label
var lbl_irpf_val: Label
var lbl_deducc: Label
var lbl_liquido: Label
var lbl_coste: Label

var fichas: Array = []
var secuencia_esperada: Array = []
var importes: Dictionary = {}

func _ready():
	_cache_ui()
	_wire_buttons()
	_cargar_payload_desde_gamestate()
	_setup_next_button(boton_siguiente)
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)

func _cache_ui():
	var mm = get_node_or_null("MainMargin")
	if mm == null:
		return
	var pf = mm.get_node_or_null("PanelFactura")
	if pf != null:
		var vbox = pf.get_node_or_null("VBox")
		if vbox != null:
			lbl_factura_info = vbox.get_node_or_null("LabelInfo") as Label
			lbl_factura_conc = vbox.get_node_or_null("LabelConcepto") as Label
			lbl_factura_base = vbox.get_node_or_null("LabelBase") as Label
	var pn = mm.get_node_or_null("PanelNomina")
	if pn != null:
		var vn = pn.get_node_or_null("VBoxNomina")
		if vn != null:
			grid = vn.get_node_or_null("Grid") as VBoxContainer
			var pt = vn.get_node_or_null("PanelTotales")
			if pt != null:
				var gt = pt.get_node_or_null("GridTotales")
				if gt != null:
					lbl_bruto = gt.get_node_or_null("LblBrutoValor") as Label
					lbl_base_cot = gt.get_node_or_null("LblBaseCotValor") as Label
					lbl_base_irpf = gt.get_node_or_null("LblBaseIrpfValor") as Label
					lbl_irpf_val = gt.get_node_or_null("LblIrpfValor") as Label
					lbl_deducc = gt.get_node_or_null("LblDeduccValor") as Label
					lbl_liquido = gt.get_node_or_null("LblLiquidoValor") as Label
					lbl_coste = gt.get_node_or_null("LblCosteValor") as Label
		var hbox = pn.get_node_or_null("HBoxInferior")
		if hbox != null:
			btn_validar = hbox.get_node_or_null("BtnValidar")
			lbl_tipo = hbox.get_node_or_null("LabelTipo") as Label
	feedback_label_interno = mm.get_node_or_null("FeedbackLabel") as Label
	feedback_label = feedback_label_interno
	var cui = get_node_or_null("ContenedorUi")
	if cui != null:
		boton_siguiente = cui.get_node_or_null("BotonSiguiente")
		var saltar = cui.get_node_or_null("BotonSaltar")
		if saltar != null and not saltar.is_connected("pressed", _on_boton_siguiente_pressed):
			saltar.pressed.connect(_on_boton_siguiente_pressed)

func _wire_buttons():
	if btn_validar != null:
		btn_validar.pressed.connect(_on_btn_validar)
	if boton_siguiente != null:
		boton_siguiente.pressed.connect(_on_boton_siguiente_pressed)

func _cargar_payload_desde_gamestate():
	if _payload_loaded:
		return
	var gs = get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method("get_minigame_result"):
		_sin_payload_fallback()
		return
	var mr = gs.get_minigame_result()
	if typeof(mr) == TYPE_DICTIONARY and mr.has("processed_facturas"):
		set_payload({"processed_facturas": mr["processed_facturas"], "stats": mr.get("stats", {})})
	else:
		_sin_payload_fallback()

func _sin_payload_fallback():
	var nd = load("res://Resources/Nominas/npc_data.gd")
	if nd == null:
		_mostrar_sin_facturas()
		_update_feedback("Error: no se pudo cargar datos de NPCs.", AGENTS_PALETTE["error"])
		return
	npcs = nd.get_all()
	pipeline_facturas = []
	facturas_generadas = []
	current_idx = 0
	if npcs.size() > 0:
		_mostrar_npc(0)
		_update_feedback("Ordena las fichas de la nómina.", AGENTS_PALETTE["neutro"])
	else:
		_mostrar_sin_facturas()

func set_payload(data: Dictionary):
	if _payload_loaded:
		return
	_payload_loaded = true
	pipeline_facturas = data.get("processed_facturas", [])
	var nd = load("res://Resources/Nominas/npc_data.gd")
	if nd == null:
		_mostrar_sin_facturas()
		_update_feedback("Error: no se pudo cargar datos de NPCs.", AGENTS_PALETTE["error"])
		return
	npcs = nd.get_all()
	facturas_generadas = []
	current_idx = 0
	if npcs.size() > 0:
		_mostrar_npc(0)
		_update_feedback("%d nominas pendientes." % npcs.size(), AGENTS_PALETTE["neutro"])
	else:
		_mostrar_sin_facturas()

func _calcular_importes(npc: Dictionary) -> Dictionary:
	var base = int(npc.get("sueldo_base", 0))
	var res = {}
	res["salario_base"] = base

	if npc.get("tiene_complemento", false):
		res["complementos"] = int(base * 0.10)
	if npc.get("horas_extra", false):
		res["horas_extra"] = int(base * 0.06)
	if npc.get("tiene_prorrata", false):
		res["prorrata"] = int(base * 0.0833)
	if npc.get("tiene_especie", false):
		res["especie"] = int(base * 0.04)
	if npc.get("tiene_bonus", false):
		res["bonus"] = int(base * 0.12)
	if npc.get("tiene_vacaciones", false):
		res["vacaciones"] = int(base * 0.05)
	if npc.get("tiene_complemento_it", false):
		res["complemento_it"] = int(base * 0.06)
	if npc.get("tiene_anticipo", false):
		res["anticipo"] = int(base * 0.08)
	if npc.get("tiene_embargo", false):
		res["embargo"] = int(base * 0.12)
	return res

func _construir_secuencia(npc: Dictionary, imp: Dictionary) -> Array:
	var seq: Array = []
	for cid in ORDEN_OFICIAL:
		if imp.has(cid):
			seq.append(cid)
	return seq

func _mostrar_sin_facturas():
	_set_text(lbl_factura_info, "No hay nominas disponibles")
	_set_text(lbl_factura_conc, "")
	_set_text(lbl_factura_base, "")
	_set_text(lbl_tipo, "")
	if btn_validar != null:
		btn_validar.disabled = true
	for f in fichas:
		if is_instance_valid(f):
			f.queue_free()
	fichas.clear()
	_actualizar_totales()

func _mostrar_npc(idx: int):
	if idx < 0 or idx >= npcs.size():
		_mostrar_sin_facturas()
		return
	var npc = npcs[idx]
	if npc.is_empty():
		return

	# Limpiar fichas anteriores
	for f in fichas:
		if is_instance_valid(f):
			f.queue_free()
	fichas.clear()

	importes = _calcular_importes(npc)
	secuencia_esperada = _construir_secuencia(npc, importes)

	_set_text(lbl_factura_info, "%s — %s" % [npc.get("nombre", "?"), npc.get("tipo_empleado", "Fijo")])
	_set_text(lbl_factura_conc, "Sueldo base: %d €" % npc.get("sueldo_base", 0))
	_set_text(lbl_factura_base, "Nomina %d de %d" % [idx + 1, npcs.size()])
	_set_text(lbl_tipo, _hint_para_tipo(npc))

	# Crear fichas
	for cid in secuencia_esperada:
		var ficha = FICHA_NOMINA.instantiate()
		var cd = CONCEPTOS.get(cid, {})
		var imp = importes.get(cid, 0)
		var lbl_val = ficha.get_node("Lbl_Valor") as Label
		var lbl_imp = ficha.get_node("Lbl_Importe") as Label
		lbl_val.text = cd.get("label", cid)
		lbl_imp.text = "%d€" % imp
		ficha.set_label_text("%s: %d€" % [cd.get("label", cid), imp])
		ficha.set_meta("concepto_id", cid)
		ficha.set_meta("importe", imp)
		fichas.append(ficha)

	# Barajar
	fichas.shuffle()
	for f in fichas:
		grid.add_child(f)

	_conectar_reorder()
	_actualizar_totales()

	if btn_validar != null:
		btn_validar.disabled = false

func _hint_para_tipo(npc: Dictionary) -> String:
	var tipo = str(npc.get("tipo_empleado", "Fijo"))
	return tipo

func _conectar_reorder():
	for f in fichas:
		if is_instance_valid(f) and f.has_signal("dropped_on_me"):
			if not f.dropped_on_me.is_connected(_on_ficha_dropped):
				f.dropped_on_me.connect(_on_ficha_dropped.bind(f))

func _on_ficha_dropped(source_label: String, target_btn):
	var source_btn = null
	for child in grid.get_children():
		if child is TextureButton and child.has_method("get_label_text") and child.get_label_text() == source_label:
			source_btn = child
			break
	if source_btn == null or target_btn == null or source_btn == target_btn:
		return
	var parent = source_btn.get_parent()
	if parent != target_btn.get_parent():
		return
	var target_idx = target_btn.get_index()
	parent.move_child(source_btn, target_idx)
	_actualizar_totales()

func _actualizar_totales():
	var bruto = 0
	var base_cot = 0
	var base_irpf = 0
	var cotizaciones = 0
	var irpf_val = 0
	var deducciones = 0
	var found_cotiz = false
	var found_irpf = false

	for child in grid.get_children():
		if not (child is TextureButton) or not child.visible:
			continue
		if not child.has_meta("concepto_id"):
			continue
		var cid = child.get_meta("concepto_id", "")
		var data = CONCEPTOS.get(cid)
		if data == null:
			continue
		var imp = child.get_meta("importe", 0)
		if data.tipo == "devengo":
			bruto += imp
			if data.get("bc", false) and not found_cotiz:
				base_cot += imp
			if data.get("bi", false) and not found_irpf:
				base_irpf += imp
		elif data.tipo == "deduccion":
			if cid == "cotizaciones":
				cotizaciones = int(base_cot * 0.0635)
				found_cotiz = true
			elif cid == "irpf":
				irpf_val = int(base_irpf * 0.15)
				found_irpf = true
			else:
				deducciones += imp

	var total_deducc = deducciones + cotizaciones + irpf_val
	var liquido = bruto - total_deducc
	var coste = bruto + cotizaciones

	_set_text(lbl_bruto, "%d€" % bruto)
	_set_text(lbl_base_cot, "%d€" % base_cot)
	_set_text(lbl_base_irpf, "%d€" % base_irpf)
	_set_text(lbl_irpf_val, "%d€" % irpf_val)
	_set_text(lbl_deducc, "%d€" % total_deducc)
	_set_text(lbl_liquido, "%d€" % liquido)
	_set_text(lbl_coste, "%d€" % coste)

func _on_btn_validar():
	if current_idx >= npcs.size():
		return
	var orden_actual: Array = []
	for child in grid.get_children():
		if child is TextureButton and child.visible and child.has_meta("concepto_id"):
			orden_actual.append(child.get_meta("concepto_id", ""))

	if orden_actual.size() != secuencia_esperada.size():
		_update_feedback("Faltan fichas.", AGENTS_PALETTE["error"])
		return

	var any_error = false
	for i in range(orden_actual.size()):
		var correcto = (orden_actual[i] == secuencia_esperada[i])
		var btn = grid.get_child(i) as TextureButton
		if btn == null:
			continue
		if correcto:
			btn.modulate = Color(0.3, 0.7, 0.3)
		else:
			any_error = true
			btn.modulate = Color(0.9, 0.2, 0.2)
			_shake_button(btn)

	var npc = npcs[current_idx]
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("registrar_intento"):
		var npc_name = npc.get("nombre", "?")
		fm.registrar_intento("nomina-%s-%s" % [npc_name, Time.get_date_string_from_system()], "Nominas", not any_error)

	if not any_error:
		var factura = _crear_factura_nomina(npc)
		facturas_generadas.append(factura)
		current_idx += 1
		if current_idx >= npcs.size():
			_update_feedback("Todas las nominas generadas.", AGENTS_PALETTE["correcto"])
			if btn_validar != null:
				btn_validar.disabled = true
		else:
			_update_feedback("Nomina correcta para %s." % npc.get("nombre", "?"), AGENTS_PALETTE["correcto"])
			_mostrar_npc(current_idx)
	else:
		var labels := []
		for c in secuencia_esperada:
			labels.append(CONCEPTOS.get(c, {}).get("label", c))
		var esperado_str = " → ".join(labels)
		_update_feedback("Orden incorrecto. El correcto es: %s" % esperado_str, AGENTS_PALETTE["error"])

func _shake_button(btn):
	var tween = create_tween()
	tween.tween_property(btn, "rotation_degrees", -4.0, 0.04)
	tween.tween_property(btn, "rotation_degrees", 4.0, 0.04)
	tween.tween_property(btn, "rotation_degrees", -4.0, 0.04)
	tween.tween_property(btn, "rotation_degrees", 4.0, 0.04)
	tween.tween_property(btn, "rotation_degrees", 0.0, 0.04)

func _crear_factura_nomina(npc: Dictionary) -> Dictionary:
	var base = int(npc.get("sueldo_base", 0))
	var tipo = str(npc.get("tipo_empleado", "Fijo"))
	var total_dev = 0
	var total_ded = 0
	for cid in importes:
		var data = CONCEPTOS.get(cid)
		if data == null:
			continue
		if data.tipo == "devengo":
			total_dev += importes[cid]
		elif data.tipo == "deduccion" and cid not in ["cotizaciones", "irpf"]:
			total_ded += importes[cid]
	var cotiz = int(total_dev * 0.0635)
	var irpf_v = int(total_dev * 0.15)
	var liquido = total_dev - cotiz - irpf_v - total_ded
	var fid = "NOM-%s-%s" % [npc.get("id", "x"), Time.get_unix_time_from_system()]
	return {
		"id": fid,
		"proveedor_cliente": "%s (Nomina)" % npc.get("nombre", "?"),
		"concepto": "Nomina - %s" % npc.get("nombre", "?"),
		"base_imponible": base,
		"base": base,
		"naturaleza_contable": "GASTO",
		"cuenta_pgc": 640,
		"nomina_generada": true,
		"tipo_empleado": tipo,
		"tiene_prorrata": npc.get("tiene_prorrata", false),
		"horas_extra": npc.get("horas_extra", false),
		"tiene_complemento": npc.get("tiene_complemento", false),
		"salario_base": base,
		"cotizaciones": cotiz,
		"irpf": irpf_v,
		"liquido_empleado": liquido,
		"coste_empresa": total_dev + cotiz,
		"npc_id": npc.get("id", "?"),
		"fecha_nomina": Time.get_date_string_from_system(),
		"estado_validacion": "valida"
	}

func _on_boton_siguiente_pressed():
	if _navigating_away:
		return
	_navigating_away = true
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("registrar_skip"):
		for i in range(current_idx, npcs.size()):
			var npc_name = npcs[i].get("nombre", "?")
			fm.registrar_skip("nomina-%s-%s" % [npc_name, Time.get_date_string_from_system()], "Nominas")
	var out_processed: Array = []
	for f in pipeline_facturas:
		if typeof(f) == TYPE_DICTIONARY:
			out_processed.append(f.duplicate(true))
	for f in facturas_generadas:
		out_processed.append(f.duplicate(true))
	var out_payload: Dictionary = {
		"success": current_idx >= npcs.size(),
		"processed_facturas": out_processed,
		"stats": {"total": npcs.size(), "procesadas": current_idx}
	}
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(out_payload.duplicate(true))
	emit_signal("minijuego_completado", out_payload)

func _set_text(lbl: Label, txt: String):
	if lbl != null:
		lbl.text = txt
