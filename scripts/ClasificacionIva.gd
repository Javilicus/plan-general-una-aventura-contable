extends "res://scripts/MinigameBase.gd"

const PIEZA_FACTURA_DRAG = preload("res://scenes/Minijuegos/PiezaFacturaDrag.tscn")

signal factura_seleccionada(factura_id: String)
signal factura_clasificada(factura_id: String, correcto: bool)

@export var debug: bool = true


const STEP1_NACIONAL := "nacional"
const STEP1_INTRA := "intracomunitaria"
const STEP1_IMPORT := "importacion_no_ue"
const STEP1_EXPORT := "exportacion_no_ue"
const STEP1_EXENTA := "exenta"

const STEP2_NAC_21 := "nac_21"
const STEP2_NAC_10 := "nac_10"
const STEP2_NAC_4 := "nac_4"
const STEP2_0_EXENTO := "cero_exento"
const STEP2_0_INTRA := "cero_intra"
const STEP2_0_EXPORTA := "cero_exporta"
const STEP2_0_FACTURA := "cero_factura"
const STEP2_0_DUA := "cero_dua"

const VALID_STEP2_BY_STEP1 := {
	STEP1_NACIONAL: [STEP2_NAC_21, STEP2_NAC_10, STEP2_NAC_4],
	STEP1_INTRA: [STEP2_0_INTRA],
	STEP1_EXPORT: [STEP2_0_EXPORTA],
	STEP1_EXENTA: [STEP2_0_EXENTO],
	STEP1_IMPORT: [STEP2_0_FACTURA, STEP2_0_DUA]
}

const STEP1_LABELS := {
	STEP1_NACIONAL: "Operación Nacional",
	STEP1_INTRA: "Intracomunitaria",
	STEP1_IMPORT: "Importación No-UE",
	STEP1_EXPORT: "Exportación No-UE",
	STEP1_EXENTA: "Exenta"
}

const STEP2_LABELS := {
	STEP2_NAC_21: "21%",
	STEP2_NAC_10: "10%",
	STEP2_NAC_4: "4%",
	STEP2_0_EXENTO: "0% Exento",
	STEP2_0_INTRA: "0% Intra",
	STEP2_0_EXPORTA: "0% Exporta",
	STEP2_0_FACTURA: "0% Factura",
	STEP2_0_DUA: "0% + DUA"
}

# Mapeo: palabra clave en concepto -> [step1, step2]
const CONCEPTO_TO_IVA: Dictionary = {
	"importacion servicios": [STEP1_IMPORT, STEP2_0_FACTURA],
	"seguridad social": [STEP1_EXENTA, STEP2_0_EXENTO],
	"exportacion": [STEP1_EXPORT, STEP2_0_EXPORTA],
	"prestacion": [STEP1_EXPORT, STEP2_0_EXPORTA],
	"importacion": [STEP1_IMPORT, STEP2_0_DUA],
	"intracomunitario": [STEP1_INTRA, STEP2_0_INTRA],
	"aportacion": [STEP1_EXENTA, STEP2_0_EXENTO],
	"capital": [STEP1_EXENTA, STEP2_0_EXENTO],
	"inmueble": [STEP1_NACIONAL, STEP2_NAC_4],
	"alquiler": [STEP1_NACIONAL, STEP2_NAC_10],
	"venta": [STEP1_NACIONAL, STEP2_NAC_21],
	"servicio": [STEP1_INTRA, STEP2_0_INTRA],
	"equipo": [STEP1_IMPORT, STEP2_0_DUA],
	"suministro": [STEP1_NACIONAL, STEP2_NAC_21],
	"publicidad": [STEP1_NACIONAL, STEP2_NAC_21],
	"proveedor": [STEP1_NACIONAL, STEP2_NAC_21],
	"deuda": [STEP1_NACIONAL, STEP2_NAC_21],
	"cliente": [STEP1_NACIONAL, STEP2_NAC_21],
	"banco": [STEP1_NACIONAL, STEP2_NAC_21],
	"caja": [STEP1_NACIONAL, STEP2_NAC_21],
	"socio": [STEP1_EXENTA, STEP2_0_EXENTO],
}

# Mapeo: cuenta_pgc -> [step1, step2] (fallback para facturas sin keyword)
const CUENTA_TO_IVA: Dictionary = {
	100: [STEP1_EXENTA, STEP2_0_EXENTO],
	300: [STEP1_NACIONAL, STEP2_NAC_21],
	217: [STEP1_IMPORT, STEP2_0_DUA],
	218: [STEP1_NACIONAL, STEP2_NAC_4],
	430: [STEP1_NACIONAL, STEP2_NAC_21],
	572: [STEP1_NACIONAL, STEP2_NAC_21],
	570: [STEP1_NACIONAL, STEP2_NAC_21],
	400: [STEP1_NACIONAL, STEP2_NAC_21],
	410: [STEP1_NACIONAL, STEP2_NAC_21],
	520: [STEP1_NACIONAL, STEP2_NAC_21],
	551: [STEP1_EXENTA, STEP2_0_EXENTO],
	700: [STEP1_NACIONAL, STEP2_NAC_21],
	705: [STEP1_EXPORT, STEP2_0_EXPORTA],
	600: [STEP1_INTRA, STEP2_0_INTRA],
	621: [STEP1_NACIONAL, STEP2_NAC_10],
	623: [STEP1_NACIONAL, STEP2_NAC_21],
	629: [STEP1_NACIONAL, STEP2_NAC_21],
	640: [STEP1_EXENTA, STEP2_0_EXENTO],
}

var payload: Dictionary = {}
var processed_facturas: Array = []
var all_facturas: Dictionary = {}
var visible_factura_ids: Array = []
var factura_buttons: Dictionary = {}
var resultados_iva: Dictionary = {}

var selected_factura_id: String = ""
var selected_step1: String = ""
var selected_step2: String = ""

var facturas_container: VBoxContainer = null
var lbl_factura_id: Label = null
var lbl_factura_concepto: Label = null
var lbl_factura_importes: Label = null
var lbl_factura_naturaleza: Label = null
var boton_validar = null
var boton_siguiente = null
var step1_buttons: Dictionary = {}
var step2_buttons: Dictionary = {}

func _ready() -> void:
	_cache_nodes()
	_wire_buttons()
	_update_top_panel()
	_update_feedback("Clasifica cada factura en PASO 1 y PASO 2, luego pulsa Validar.", Color(0.9, 0.9, 0.9))
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)

func set_payload(data: Dictionary) -> void:
	payload = data.duplicate(true)
	var incoming = payload.get("processed_facturas", [])
	processed_facturas = incoming.duplicate(true) if typeof(incoming) == TYPE_ARRAY else []
	_load_facturas()
	_rebuild_factura_list()
	_select_first_visible_factura()
	if debug:
		print("[ClasificacionIva] Payload recibido. Facturas:", processed_facturas.size())
		_print_soluciones()

func _cache_nodes() -> void:
	# --- Fondo: ignorar clics ---
	var tex_rect = get_node_or_null("MainMargin/TextureRect")
	if tex_rect != null:
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# --- Lista de facturas ---
	facturas_container = get_node_or_null("MainMargin/ListaVBox/ScrollFacturas/FacturasContainer")
	# Asegurar que el contenedor de facturas permite clics en sus hijos
	if facturas_container != null:
		facturas_container.mouse_filter = Control.MOUSE_FILTER_PASS
	
	# --- Labels de detalle ---
	lbl_factura_id = get_node_or_null("MainMargin/PanelDetalleFactura/LabelFacturaId")
	lbl_factura_concepto = get_node_or_null("MainMargin/PanelDetalleFactura/LabelFacturaConcepto")
	lbl_factura_importes = get_node_or_null("MainMargin/PanelDetalleFactura/LabelFacturaImportes")
	lbl_factura_naturaleza = get_node_or_null("MainMargin/PanelDetalleFactura/LabelFacturaNaturaleza")
	
	# --- Feedback ---
	feedback_label = get_node_or_null("MainMargin/FeedbackLabel")
	
	# --- Botones ---
	boton_validar = get_node_or_null("ContenedorUi/BotonValidar")
	boton_siguiente = get_node_or_null("ContenedorUi/BotonSiguiente")
	
	# --- Paso 1 ---
	step1_buttons = {
		STEP1_NACIONAL: get_node_or_null("ContenedorUi/BtnPaso1Nacional"),
		STEP1_INTRA: get_node_or_null("ContenedorUi/BtnPaso1Intra"),
		STEP1_IMPORT: get_node_or_null("ContenedorUi/BtnPaso1Import"),
		STEP1_EXPORT: get_node_or_null("ContenedorUi/BtnPaso1Export"),
		STEP1_EXENTA: get_node_or_null("ContenedorUi/BtnPaso1Exenta")
	}
	
	# --- Paso 2 ---
	step2_buttons = {
		STEP2_NAC_21: get_node_or_null("ContenedorUi/BtnNac21"),
		STEP2_NAC_10: get_node_or_null("ContenedorUi/BtnNac10"),
		STEP2_NAC_4: get_node_or_null("ContenedorUi/BtnNac4"),
		STEP2_0_EXENTO: get_node_or_null("ContenedorUi/BtnCeroExento"),
		STEP2_0_INTRA: get_node_or_null("ContenedorUi/BtnCeroIntra"),
		STEP2_0_EXPORTA: get_node_or_null("ContenedorUi/BtnCeroExporta"),
		STEP2_0_FACTURA: get_node_or_null("ContenedorUi/BtnCeroFactura"),
		STEP2_0_DUA: get_node_or_null("ContenedorUi/BtnCeroDua")
	}
	
	if debug:
		print("[ClasificacionIva] _cache_nodes OK")

func _wire_buttons() -> void:
	for key in step1_buttons.keys():
		var btn = step1_buttons[key]
		if btn != null and btn is BaseButton:
			btn.pressed.connect(Callable(self, "_on_step1_selected").bind(str(key)))
	for key in step2_buttons.keys():
		var btn2 = step2_buttons[key]
		if btn2 != null and btn2 is BaseButton:
			btn2.pressed.connect(Callable(self, "_on_step2_selected").bind(str(key)))
	if boton_validar != null:
		boton_validar.pressed.connect(_on_boton_validar_pressed)
	if boton_siguiente != null:
		boton_siguiente.pressed.connect(_on_boton_siguiente_pressed)
		_setup_next_button(boton_siguiente)

func _load_facturas() -> void:
	all_facturas.clear()
	visible_factura_ids.clear()
	factura_buttons.clear()
	resultados_iva.clear()
	for i in range(processed_facturas.size()):
		var f = processed_facturas[i]
		if typeof(f) != TYPE_DICTIONARY:
			continue
		var fc: Dictionary = f.duplicate(true)
		var fid: String = str(fc.get("id", ""))
		if fid == "":
			fid = "IVA-%d" % i
			fc["id"] = fid
			processed_facturas[i] = fc
		_resolve_iva_for_factura(fc)
		all_facturas[fid] = fc
		visible_factura_ids.append(fid)


func _rebuild_factura_list() -> void:
	if facturas_container == null:
		return
	for child in facturas_container.get_children():
		child.queue_free()
	factura_buttons.clear()
	
	# Mostrar únicamente la factura actualmente seleccionada (o la primera disponible)
	var fid_to_show := ""
	if selected_factura_id != "" and visible_factura_ids.has(selected_factura_id):
		fid_to_show = selected_factura_id
	elif visible_factura_ids.size() > 0:
		fid_to_show = str(visible_factura_ids[0])
	if fid_to_show == "":
		return
	
	var f = all_facturas.get(fid_to_show, {})
	var btn := PIEZA_FACTURA_DRAG.instantiate()
	btn.name = "Factura_%s" % fid_to_show
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	var lbl = btn.get_node_or_null("Lbl_Valor") as Label
	if not lbl:
		lbl = _make_tb_label(btn)
	lbl.text = _factura_button_text(f)
	btn.pressed.connect(Callable(self, "_on_factura_selected").bind(str(fid_to_show)))
	facturas_container.add_child(btn)
	factura_buttons[fid_to_show] = btn

func _factura_button_text(f: Dictionary) -> String:
	var fid = str(f.get("id", ""))
	var concepto = str(f.get("concepto", f.get("descripcion", "Factura")))
	var importe = _to_float(f.get("importe", 0.0))
	return "[%s] %s - €%.2f" % [fid, concepto, importe]

func _select_first_visible_factura() -> void:
	if visible_factura_ids.size() == 0:
		selected_factura_id = ""
		_update_top_panel()
		return
	# Seleccionar la primera factura visible y recargar la UI
	selected_factura_id = str(visible_factura_ids[0])
	_rebuild_factura_list() # Asegurarse de que el único botón visible sea para esta factura
	_update_top_panel()
	_refresh_selection_styles()
	emit_signal("factura_seleccionada", selected_factura_id)

func _on_factura_selected(fid: String) -> void:
	if not all_facturas.has(fid):
		return
	selected_factura_id = fid
	selected_step1 = ""
	selected_step2 = ""
	# Reconstruir la lista para mostrar solo la factura actual
	_rebuild_factura_list()
	_refresh_selection_styles()
	_update_top_panel()
	emit_signal("factura_seleccionada", fid)

func _on_step1_selected(step_key: String) -> void:
	selected_step1 = step_key
	if selected_step2 != "" and not _is_step2_allowed_for_step1(selected_step2, selected_step1):
		selected_step2 = ""
	_refresh_selection_styles()

func _on_step2_selected(step_key: String) -> void:
	selected_step2 = step_key
	_refresh_selection_styles()

func _refresh_selection_styles() -> void:
	for fid in factura_buttons.keys():
		var btn = factura_buttons[fid]
		if btn == null:
			continue
		btn.modulate = Color(1, 1, 1)
		if str(fid) == selected_factura_id:
			btn.modulate = Color(0.85, 0.95, 1.0)

	for k in step1_buttons.keys():
		var b = step1_buttons[k]
		if b != null:
			b.modulate = Color(1, 1, 1)
	if step1_buttons.has(selected_step1):
		var s1 = step1_buttons[selected_step1]
		if s1 != null:
			s1.modulate = Color(1.0, 0.95, 0.6)

	for k2 in step2_buttons.keys():
		var b2 = step2_buttons[k2]
		if b2 != null:
			b2.modulate = Color(1, 1, 1)
	if step2_buttons.has(selected_step2):
		var s2 = step2_buttons[selected_step2]
		if s2 != null:
			s2.modulate = Color(1.0, 0.95, 0.6)

func _update_top_panel() -> void:
	if selected_factura_id == "" or not all_facturas.has(selected_factura_id):
		_set_label(lbl_factura_id, "Factura: -")
		_set_label(lbl_factura_concepto, "Concepto: -")
		_set_label(lbl_factura_importes, "Base: -")
		_set_label(lbl_factura_naturaleza, "Naturaleza IVA: -")
		return

	var f: Dictionary = all_facturas[selected_factura_id]
	var base = _to_float(f.get("base", 0.0))
	var importe = _to_float(f.get("importe", base))
	var naturaleza_iva = _resolve_naturaleza_iva(f)
	var cuenta_pgc = f.get("cuenta_pgc", f.get("cuenta_contable", "—"))

	_set_label(lbl_factura_id, "Factura: %s" % selected_factura_id)
	_set_label(lbl_factura_concepto, "Concepto: %s" % str(f.get("concepto", f.get("descripcion", "Sin concepto"))))
	_set_label(lbl_factura_importes, "Base: €%.2f | Total: €%.2f | Cuenta PGC: %s" % [base, importe, cuenta_pgc])
	_set_label(lbl_factura_naturaleza, "Naturaleza IVA: %s" % naturaleza_iva)

func _on_boton_validar_pressed() -> void:
	if selected_factura_id == "":
		_update_feedback("Selecciona una factura antes de validar.", AGENTS_PALETTE["error"])
		return
	if selected_step1 == "" or selected_step2 == "":
		_update_feedback("Debes elegir una opción en PASO 1 y otra en PASO 2.", AGENTS_PALETTE["error"])
		return
	if not _is_step2_allowed_for_step1(selected_step2, selected_step1):
		_update_feedback("El PASO 2 elegido no pertenece al bloque válido del PASO 1.", AGENTS_PALETTE["error"])
		return

	var factura: Dictionary = all_facturas.get(selected_factura_id, {})
	var expected_step1 = _infer_step1_for_factura(factura)
	var expected_step2 = _infer_step2_for_factura(factura, expected_step1)
	var ok = (selected_step1 == expected_step1 and selected_step2 == expected_step2)
	var naturaleza_iva = _resolve_naturaleza_iva(factura)
	var fm = get_node_or_null("/root/FacturaManager")

	if ok:
		if fm != null:
			fm.registrar_intento(selected_factura_id, "ClasificacionIva", true)
		resultados_iva[selected_factura_id] = {
			"ok": true,
			"step1": selected_step1,
			"step2": selected_step2,
			"expected_step1": expected_step1,
			"expected_step2": expected_step2,
			"naturaleza_iva": naturaleza_iva
		}
		factura["tipo_operacion"] = selected_step1
		factura["tratamiento_iva"] = selected_step2
		factura["tipo_iva_soportado_repercutido"] = naturaleza_iva
		factura["iva_clasificado"] = true
		all_facturas[selected_factura_id] = factura
		emit_signal("factura_clasificada", selected_factura_id, true)
		_mark_factura_correcta_and_hide(selected_factura_id)
		_update_feedback("✅ Correcto: %s + %s" % [STEP1_LABELS.get(selected_step1, "Desconocido"), STEP2_LABELS.get(selected_step2, "Desconocido")], AGENTS_PALETTE["correcto"])
	else:
		var res = fm.registrar_intento(selected_factura_id, "ClasificacionIva", false)
		resultados_iva[selected_factura_id] = {
			"ok": res.correcto,
			"step1": selected_step1,
			"step2": selected_step2,
			"expected_step1": expected_step1,
			"expected_step2": expected_step2,
			"naturaleza_iva": naturaleza_iva
		}
		if res.force_advance:
			factura["tipo_operacion"] = expected_step1
			factura["tratamiento_iva"] = expected_step2
			factura["tipo_iva_soportado_repercutido"] = naturaleza_iva
			factura["iva_clasificado"] = true
			all_facturas[selected_factura_id] = factura
			emit_signal("factura_clasificada", selected_factura_id, true)
			_mark_factura_correcta_and_hide(selected_factura_id)
			_update_feedback("⚠️ Avance forzado (recompensa 50%)", Color8(255, 200, 50))
		else:
			emit_signal("factura_clasificada", selected_factura_id, false)
			_update_feedback("❌ Incorrecto. Revisa PASO 1 y PASO 2 para esta factura.", AGENTS_PALETTE["error"])

func _mark_factura_correcta_and_hide(fid: String) -> void:
	# Eliminar la factura de las visibles
	visible_factura_ids.erase(fid)
	selected_factura_id = "" # Deseleccionar la actual
	selected_step1 = "" # Limpiar selecciones de paso
	selected_step2 = ""
	_refresh_selection_styles()

	if visible_factura_ids.size() > 0:
		# Si quedan facturas, seleccionar la siguiente y actualizar la UI
		_on_factura_selected(str(visible_factura_ids[0]))
	else:
		# Si no quedan facturas, el minijuego ha terminado
		_update_top_panel() # Limpiar detalles de factura
		if _is_minigame_completed():
			_update_feedback("🎉 Todas las facturas están clasificadas correctamente.", AGENTS_PALETTE["correcto"])
			if boton_siguiente != null:
				boton_siguiente.grab_focus()
		else:
			_update_feedback("Error: Minijuego no completado correctamente al final.", AGENTS_PALETTE["error"])

	# Opcional: limpiar facturas_container si aún hay nodos para evitar errores
	if facturas_container != null:
		for child in facturas_container.get_children():
			child.queue_free()
	factura_buttons.clear()

func _is_step2_allowed_for_step1(step2_key: String, step1_key: String) -> bool:
	if not VALID_STEP2_BY_STEP1.has(step1_key):
		return false
	return step2_key in VALID_STEP2_BY_STEP1[step1_key]

func _is_minigame_completed() -> bool:
	if visible_factura_ids.size() != 0:
		return false
	if resultados_iva.size() != all_facturas.size():
		return false
	for fid in resultados_iva.keys():
		var item = resultados_iva[fid]
		if typeof(item) != TYPE_DICTIONARY or not bool(item.get("ok", false)):
			return false
	return true

func _on_boton_siguiente_pressed() -> void:
	var fm = get_node_or_null("/root/FacturaManager")
	for fid in all_facturas.keys():
		if not all_facturas[fid].get("iva_clasificado", false):
			if fm != null:
				fm.registrar_skip(fid, "ClasificacionIva")
	var out_payload: Dictionary = {
		"success": true,
		"processed_facturas": _facturas_as_array(all_facturas),
		"iva_results": resultados_iva.duplicate(true)
	}

	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(out_payload.duplicate(true))
	emit_signal("minijuego_completado", out_payload)

func _resolve_iva_for_factura(f: Dictionary) -> void:
	var concepto = str(f.get("concepto", f.get("descripcion", "")))
	var lower = concepto.to_lower()
	var sorted_kws = CONCEPTO_TO_IVA.keys().duplicate()
	sorted_kws.sort_custom(func(a, b): return len(a) > len(b))
	for kw in sorted_kws:
		if lower.find(kw) >= 0:
			var arr = CONCEPTO_TO_IVA[kw]
			f["step1_esperado"] = arr[0]
			f["step2_esperado"] = arr[1]
			return
	var cuenta = f.get("cuenta_pgc", -1)
	if CUENTA_TO_IVA.has(cuenta):
		var arr = CUENTA_TO_IVA[cuenta]
		f["step1_esperado"] = arr[0]
		f["step2_esperado"] = arr[1]
		return
	var tipo = str(f.get("tipo", "Activo"))
	if tipo == "Patrimonio":
		f["step1_esperado"] = STEP1_EXENTA
		f["step2_esperado"] = STEP2_0_EXENTO
	else:
		f["step1_esperado"] = STEP1_NACIONAL
		f["step2_esperado"] = STEP2_NAC_21



func _print_soluciones() -> void:
	print("\n========== SOLUCIONES CLASIFICACION IVA ==========")
	for fid in all_facturas.keys():
		var f = all_facturas[fid]
		var s1 = f.get("step1_esperado", "?")
		var s2 = f.get("step2_esperado", "?")
		print("  [%s] %s" % [fid, f.get("concepto", "—")])
		print("       ├─ Cuenta PGC: %s" % f.get("cuenta_pgc", "—"))
		print("       ├─ PASO 1: %s" % STEP1_LABELS.get(s1, s1))
		print("       └─ PASO 2: %s" % STEP2_LABELS.get(s2, s2))
	print("==================================================\n")

func _infer_step1_for_factura(f: Dictionary) -> String:
	return f.get("step1_esperado", STEP1_NACIONAL)

func _infer_step2_for_factura(f: Dictionary, step1: String) -> String:
	var s2 = f.get("step2_esperado", "")
	if s2 != "":
		return s2
	var valid = VALID_STEP2_BY_STEP1.get(step1, [STEP2_0_EXENTO])
	return valid[0] if valid.size() > 0 else STEP2_0_EXENTO

func _resolve_naturaleza_iva(f: Dictionary) -> String:
	var nc = str(f.get("naturaleza_contable", "")).to_lower()
	if nc == "ingreso":
		return "REPERCUTIDO"
	if nc in ["gasto", "activo", "pasivo", "patrimonio"]:
		return "SOPORTADO"
	var nat = str(f.get("naturaleza", f.get("tipo", ""))).to_lower()
	if nat.find("ingres") >= 0 or nat.find("reper") >= 0:
		return "REPERCUTIDO"
	return "SOPORTADO"

func _to_float(v) -> float:
	if typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT:
		return float(v)
	var s = str(v).strip_edges().replace(",", ".")
	if s == "":
		return 0.0
	if not s.is_valid_float():
		return 0.0
	return float(s)

func _set_label(lbl: Label, text_value: String) -> void:
	if lbl != null:
		lbl.text = text_value

func _update_feedback(msg: String, color_value: Color) -> void:
	if feedback_label != null:
		feedback_label.text = msg
		feedback_label.modulate = color_value
