extends "res://scripts/MinigameBase.gd"

signal pregunta_respondida(id_factura: String, pregunta_id: String, respuesta: String)
signal presentar_pressed()
signal guardar_borrador()

const PIEZA_FACTURA_DRAG = preload("res://scenes/Minijuegos/PiezaFacturaDrag.tscn")

const NATURALEZA_TO_CUENTAS := {
	"ACTIVO": [300, 217, 218, 430, 572, 570],
	"PASIVO": [400, 410, 520],
	"PATRIMONIO": [100, 551],
	"INGRESO": [700, 705],
	"GASTO": [600, 623, 629, 621, 640]
}

const ALL_CUENTAS := [100, 217, 218, 300, 400, 410, 430, 520, 551, 570, 572, 600, 621, 623, 629, 640, 700, 705]

const CONCEPTO_TO_CUENTA := {
	"venta": 700, "ventas": 700, "compra": 600, "compras": 600,
	"suministro": 629, "luz": 629, "agua": 629, "electricidad": 629,
	"alquiler": 621, "alquileres": 621,
	"publicidad": 623, "marketing": 623,
	"sueldo": 640, "nomina": 640, "sueldos": 640, "salario": 640,
	"servicio": 705, "servicios": 705, "prestacion": 705,
	"cliente": 430, "clientes": 430,
	"banco": 572, "bancos": 572,
	"caja": 570, "efectivo": 570,
	"proveedor": 400, "proveedores": 400,
	"acreedor": 410, "deuda": 520, "deudas": 520,
	"capital": 100, "aportacion": 100, "socio": 551, "socios": 551,
	"mercaderia": 300, "material": 300,
	"inmueble": 217, "maquinaria": 217, "equipo": 217,
	"utillaje": 218, "herramienta": 218
}

var all_facturas: Dictionary = {}
var payload: Dictionary = {}
var _payload_loaded: bool = false
var _navigating_away: bool = false

var respuestas_por_factura: Dictionary = {}
var respuestas_correctas: Dictionary = {}
var facturas_pendientes: Array = []
var liquidacion: Dictionary = {
	"estado": "borrador",
	"total_base": 0.0, "iva_soportado": 0.0, "iva_repercutido": 0.0, "iva_resultado": 0.0,
	"facturas_pendientes": []
}
var historial_acciones: Array = []

var total_base: float = 0.0
var total_iva_soportado: float = 0.0
var total_iva_repercutido: float = 0.0
var iva_resultado: float = 0.0

var _current_index: int = 0
var _current_fid: String = ""
var _fids_orden: Array = []

# Resumen fiscal
var lbl_base_imponible: Label
var lbl_iva_soportado: Label
var lbl_iva_repercutido: Label
var lbl_resultado: Label
var lbl_facturas_incluidas: Label

# Factura actual
var lbl_contador: Label
var lbl_proveedor: Label
var lbl_info_linea1: Label
var lbl_info_linea2: Label

# Preguntas
var btn_p1_si
var btn_p1_no
var btn_p2_venta
var btn_p2_compra
var btn_p3_usar
var btn_p3_21
var btn_p3_10
var btn_p3_4
var btn_p3_0
var btn_p4_usar
var btn_p4_cambiar
var p4_alt_grid: GridContainer

# Acciones
var btn_presentar
var btn_siguiente_factura
var lbl_estado_liquidacion: Label
var boton_siguiente

# Labels de preguntas (para estilo)
var lbl_p1: Label
var lbl_p2: Label
var lbl_p3: Label
var lbl_p4: Label


func _ready():
	_cache_ui_nodes()
	_wire_buttons()
	_apply_styles()
	_setup_next_button(boton_siguiente)
	_cargar_payload_desde_gamestate()
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)


func _cache_ui_nodes():
	var mm = get_node_or_null("MainMargin")
	if mm == null:
		return
	var rf = mm.get_node_or_null("PanelResumenFiscal")
	if rf != null:
		var rg = rf.get_node_or_null("ResumenGrid")
		if rg != null:
			lbl_base_imponible = rg.get_node_or_null("LabelBaseImponible") as Label
			lbl_iva_soportado = rg.get_node_or_null("LabelIvaSoportado") as Label
			lbl_iva_repercutido = rg.get_node_or_null("LabelIvaRepercutido") as Label
			lbl_resultado = rg.get_node_or_null("LabelResultado") as Label
			lbl_facturas_incluidas = rg.get_node_or_null("LabelFacturasIncluidas") as Label
	var pfa = mm.get_node_or_null("PanelFacturaActual")
	if pfa != null:
		var fv = pfa.get_node_or_null("FacturaVBox")
		if fv != null:
			lbl_contador = fv.get_node_or_null("LabelContador") as Label
			lbl_proveedor = fv.get_node_or_null("LabelProveedor") as Label
			lbl_info_linea1 = fv.get_node_or_null("LabelInfoLinea1") as Label
			lbl_info_linea2 = fv.get_node_or_null("LabelInfoLinea2") as Label
	var pp = mm.get_node_or_null("PanelPreguntas")
	if pp != null:
		var pv = pp.get_node_or_null("PreguntasVBox")
		if pv != null:
			lbl_p1 = pv.get_node_or_null("P1_HBox/P1_Label") as Label
			lbl_p2 = pv.get_node_or_null("P2_HBox/P2_Label") as Label
			lbl_p3 = pv.get_node_or_null("P3_HBox/P3_Label") as Label
			btn_p1_si = pv.get_node_or_null("P1_HBox/BtnP1_Si")
			btn_p1_no = pv.get_node_or_null("P1_HBox/BtnP1_No")
			btn_p2_venta = pv.get_node_or_null("P2_HBox/BtnP2_Venta")
			btn_p2_compra = pv.get_node_or_null("P2_HBox/BtnP2_Compra")
			btn_p3_usar = pv.get_node_or_null("P3_HBox/BtnP3_Usar")
			btn_p3_21 = pv.get_node_or_null("P3_HBox/BtnP3_21")
			btn_p3_10 = pv.get_node_or_null("P3_HBox/BtnP3_10")
			btn_p3_4 = pv.get_node_or_null("P3_HBox/BtnP3_4")
			btn_p3_0 = pv.get_node_or_null("P3_HBox/BtnP3_0")
			var p4v = pv.get_node_or_null("P4_VBox")
			if p4v != null:
				lbl_p4 = p4v.get_node_or_null("P4_HBox/P4_Label") as Label
				btn_p4_usar = p4v.get_node_or_null("P4_HBox/BtnP4_Usar")
				btn_p4_cambiar = p4v.get_node_or_null("P4_HBox/BtnP4_Cambiar")
				p4_alt_grid = p4v.get_node_or_null("P4_AltHBox") as GridContainer
	var ha = mm.get_node_or_null("HBoxAcciones")
	if ha != null:
		feedback_label = ha.get_node_or_null("FeedbackLabel") as Label
		btn_siguiente_factura = ha.get_node_or_null("BtnSiguienteFactura")
		btn_presentar = ha.get_node_or_null("BtnPresentar")
	var pe = mm.get_node_or_null("PanelExcepciones")
	if pe != null:
		lbl_estado_liquidacion = pe.get_node_or_null("LabelEstadoLiquidacion") as Label
	boton_siguiente = get_node_or_null("ContenedorUi/BotonSiguiente")
	var boton_saltar = get_node_or_null("ContenedorUi/BotonSaltar")
	if boton_saltar != null and not boton_saltar.is_connected("pressed", _on_boton_siguiente_pressed):
		boton_saltar.pressed.connect(_on_boton_siguiente_pressed)


func _make_btn_bg(r: int, g: int, b: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(r, g, b)
	sb.set_corner_radius_all(4)
	return sb


func _apply_styles():
	var style_bg := StyleBoxFlat.new()
	style_bg.bg_color = Color8(30, 30, 40)
	style_bg.set_corner_radius_all(6)
	var mm = get_node_or_null("MainMargin")
	if mm == null:
		return
	for p in ["PanelResumenFiscal", "PanelFacturaActual", "PanelPreguntas", "PanelExcepciones"]:
		var pan = mm.get_node_or_null(p) as Panel
		if pan != null:
			pan.add_theme_stylebox_override("panel", style_bg)
	var white = Color8(255, 255, 255)
	var gray = Color8(180, 180, 180)
	for lbl in [lbl_base_imponible, lbl_iva_soportado, lbl_iva_repercutido, lbl_resultado, lbl_facturas_incluidas,
			lbl_contador, lbl_proveedor, lbl_info_linea1, lbl_info_linea2]:
		if lbl != null:
			lbl.add_theme_color_override("font_color", white)
	for lbl in [lbl_p1, lbl_p2, lbl_p3, lbl_p4]:
		if lbl != null:
			lbl.add_theme_color_override("font_color", Color8(200, 200, 220))
	if feedback_label != null:
		feedback_label.add_theme_color_override("font_color", gray)
	if btn_presentar != null:
		btn_presentar.add_theme_color_override("font_color", white)
		btn_presentar.add_theme_stylebox_override("normal", _make_btn_bg(50, 140, 50))
		btn_presentar.add_theme_stylebox_override("hover", _make_btn_bg(60, 160, 60))
		btn_presentar.add_theme_stylebox_override("pressed", _make_btn_bg(40, 120, 40))
	if btn_siguiente_factura != null:
		btn_siguiente_factura.add_theme_color_override("font_color", white)
		btn_siguiente_factura.add_theme_stylebox_override("normal", _make_btn_bg(50, 100, 180))
		btn_siguiente_factura.add_theme_stylebox_override("hover", _make_btn_bg(60, 120, 200))
		btn_siguiente_factura.add_theme_stylebox_override("pressed", _make_btn_bg(40, 80, 160))
	if lbl_estado_liquidacion != null:
		lbl_estado_liquidacion.add_theme_color_override("font_color", white)


func _wire_buttons():
	if btn_presentar != null:
		btn_presentar.pressed.connect(_on_btn_presentar)
	if boton_siguiente != null:
		boton_siguiente.pressed.connect(_on_boton_siguiente_pressed)
	if btn_siguiente_factura != null:
		btn_siguiente_factura.pressed.connect(_on_btn_siguiente_factura_pressed)
	if btn_p1_si != null:
		btn_p1_si.pressed.connect(_on_inline_question.bind("p1", "si"))
	if btn_p1_no != null:
		btn_p1_no.pressed.connect(_on_inline_question.bind("p1", "no"))
	if btn_p2_venta != null:
		btn_p2_venta.pressed.connect(_on_inline_question.bind("p2", "venta"))
	if btn_p2_compra != null:
		btn_p2_compra.pressed.connect(_on_inline_question.bind("p2", "compra"))
	if btn_p3_usar != null:
		btn_p3_usar.pressed.connect(_on_inline_question.bind("p3", "si"))
	if btn_p3_21 != null:
		btn_p3_21.pressed.connect(_on_inline_question.bind("p3_alternativa", "21"))
	if btn_p3_10 != null:
		btn_p3_10.pressed.connect(_on_inline_question.bind("p3_alternativa", "10"))
	if btn_p3_4 != null:
		btn_p3_4.pressed.connect(_on_inline_question.bind("p3_alternativa", "4"))
	if btn_p3_0 != null:
		btn_p3_0.pressed.connect(_on_inline_question.bind("p3_alternativa", "0"))
	if btn_p4_usar != null:
		btn_p4_usar.pressed.connect(_on_inline_question.bind("p4", "si"))
	if btn_p4_cambiar != null:
		btn_p4_cambiar.pressed.connect(_on_inline_question.bind("p4", "no"))


func _cargar_payload_desde_gamestate():
	if _payload_loaded:
		return
	var gs = get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method("get_minigame_result"):
		return
	var mr = gs.get_minigame_result()
	if typeof(mr) == TYPE_DICTIONARY and mr.has("processed_facturas"):
		set_payload({"processed_facturas": mr["processed_facturas"], "stats": mr.get("stats", {})})


func set_payload(data: Dictionary):
	if _payload_loaded:
		return
	_payload_loaded = true
	payload = data.duplicate(true)
	var incoming = payload.get("processed_facturas", [])
	all_facturas.clear()
	respuestas_por_factura.clear()
	facturas_pendientes.clear()
	_fids_orden.clear()
	for f in incoming:
		if typeof(f) != TYPE_DICTIONARY:
			continue
		var fid = str(f.get("id", ""))
		if fid == "":
			continue
		all_facturas[fid] = f.duplicate(true)
		var nat = str(all_facturas[fid].get("naturaleza_contable", "")).to_upper()
		var sug_p2 = "venta" if nat == "INGRESO" else "compra"
		respuestas_por_factura[fid] = {"p1": "si", "p2": sug_p2, "p3": "si", "p3_alternativa": "", "p4": "si", "p4_alternativa": 0}
		facturas_pendientes.append(fid)
		_fids_orden.append(fid)
	_determinar_todas_correctas()
	_introducir_errores_defaults()
	_apply_pendientes_to_facturas()
	_recalcular_resumen()
	_show_factura(0)
	_update_feedback("%d facturas cargadas." % all_facturas.size(), AGENTS_PALETTE["neutro"])


func _apply_pendientes_to_facturas():
	for fid in facturas_pendientes:
		var r = respuestas_por_factura.get(fid, {})
		if r.is_empty():
			continue
		var f = all_facturas[fid]
		f["impuestos_flag"] = "incluida" if r.get("p1", "si") == "si" else "fuera_periodo"
		f["tipo_iva_soportado_repercutido"] = "REPERCUTIDO" if r.get("p2", "venta") == "venta" else "SOPORTADO"
		if r.get("p3") == "no" and r.get("p3_alternativa", "") != "":
			f["tratamiento_iva"] = r["p3_alternativa"]
		if r.get("p4") == "no" and r.get("p4_alternativa", 0) > 0:
			f["cuenta_pgc"] = r["p4_alternativa"]


func _inferir_cuenta_correcta(fid: String) -> int:
	var f = all_facturas.get(fid, {})
	var concepto = str(f.get("concepto", "")).to_lower()
	for kw in CONCEPTO_TO_CUENTA:
		if kw in concepto:
			return CONCEPTO_TO_CUENTA[kw]
	var nat = str(f.get("naturaleza_contable", "")).to_upper()
	var cuentas = NATURALEZA_TO_CUENTAS.get(nat, [700])
	if cuentas.size() > 0:
		return cuentas[0]
	return 700

func _determinar_todas_correctas():
	for fid in all_facturas:
		respuestas_correctas[fid] = _determinar_correctas(fid)


func _determinar_correctas(fid: String) -> Dictionary:
	var f = all_facturas.get(fid, {})
	var concepto = str(f.get("concepto", "")).to_lower()
	var nat = str(f.get("naturaleza_contable", "")).to_upper()
	var p1 = "si"
	var p2 = "compra"
	if "venta" in concepto or "ingreso" in concepto or "cliente" in concepto or "export" in concepto:
		p2 = "venta"
	elif nat == "INGRESO":
		p2 = "venta"
	var p3 = "si"
	var p3_alt = ""
	var p4 = "no"
	var p4_alt = _inferir_cuenta_correcta(fid)
	return {"p1": p1, "p2": p2, "p3": p3, "p3_alternativa": p3_alt, "p4": p4, "p4_alternativa": p4_alt}


func _introducir_errores_defaults():
	var preguntas := ["p1", "p2", "p3", "p4"]
	for fid in all_facturas:
		var r = respuestas_por_factura[fid]
		var c = respuestas_correctas[fid]
		var f = all_facturas[fid]
		var h = abs(fid.hash())
		var num_errors = 1
		var mod = h % 12
		if mod < 2: num_errors = 0
		elif mod < 6: num_errors = 1
		elif mod < 10: num_errors = 2
		else: num_errors = 3
		if num_errors == 0:
			continue
		var indices := [0, 1, 2, 3]
		var s := (h / 13) as int
		for i in range(indices.size()):
			var j := (s + i) % indices.size()
			var tmp = indices[i]
			indices[i] = indices[j]
			indices[j] = tmp
			s += 1
		for i in range(min(num_errors, 3)):
			var idx = indices[i]
			var pq = preguntas[idx]
			match pq:
				"p1":
					r["p1"] = "no"
				"p2":
					r["p2"] = "compra" if c["p2"] == "venta" else "venta"
				"p3":
					r["p3"] = "no"
					var iva_actual = str(f.get("tratamiento_iva", "21"))
					var alts := ["21", "10", "4"]
					var ai = (h / 17) % alts.size()
					if alts[ai] == iva_actual:
						ai = (ai + 1) % alts.size()
					r["p3_alternativa"] = alts[ai]
				"p4":
					if h % 2 == 0:
						r["p4"] = "si"
						r["p4_alternativa"] = 0
					else:
						r["p4"] = "no"
						var cuentas = ALL_CUENTAS
						var correcta = _inferir_cuenta_correcta(fid)
						var cta_incorrecta = cuentas[(h / 19) as int % cuentas.size()]
						if cta_incorrecta == correcta:
							cta_incorrecta = cuentas[((h / 19) + 1) % cuentas.size()]
						r["p4_alternativa"] = cta_incorrecta
		respuestas_por_factura[fid] = r


func _show_factura(idx: int):
	if _fids_orden.is_empty() or idx < 0 or idx >= _fids_orden.size():
		return
	_current_index = idx
	_current_fid = _fids_orden[idx]
	var f = all_facturas.get(_current_fid, {})
	var base = float(f.get("base_imponible", f.get("base", 0.0)))
	var pais = str(f.get("pais", "-"))
	var iva_actual = str(f.get("tratamiento_iva", f.get("iva", "?")))
	var concepto = str(f.get("concepto", f.get("descripcion", "-")))
	var cta = f.get("cuenta_pgc", "?")
	var prov = str(f.get("proveedor_cliente", f.get("proveedor", "-")))
	_set_text(lbl_contador, "Factura %d de %d" % [idx + 1, _fids_orden.size()])
	_set_text(lbl_proveedor, "Proveedor: %s" % prov)
	_set_text(lbl_info_linea1, "Base: %.2f | IVA: %s | Pais: %s" % [base, iva_actual, pais])
	_set_text(lbl_info_linea2, "Concepto: %s | Cuenta: %s" % [concepto, str(cta)])
	_refresh_question_buttons()
	if idx >= _fids_orden.size() - 1 and btn_siguiente_factura != null:
		btn_siguiente_factura.visible = false
	elif btn_siguiente_factura != null:
		btn_siguiente_factura.visible = true


func _color_pregunta_label(lbl: Label, correcta: bool):
	if lbl == null:
		return
	if correcta:
		lbl.add_theme_color_override("font_color", Color8(80, 255, 120))
	else:
		lbl.add_theme_color_override("font_color", Color8(255, 80, 80))


func _refresh_question_buttons():
	if _current_fid == "":
		return
	var r = respuestas_por_factura.get(_current_fid, {})
	if r.is_empty():
		return
	var f = all_facturas.get(_current_fid, {})
	var c = respuestas_correctas.get(_current_fid, {})
	if not c.is_empty():
		_color_pregunta_label(lbl_p1, r.get("p1") == c.get("p1"))
		_color_pregunta_label(lbl_p2, r.get("p2") == c.get("p2"))
		var p3_ok = r.get("p3") == c.get("p3") and r.get("p3_alternativa", "") == c.get("p3_alternativa", "")
		_color_pregunta_label(lbl_p3, p3_ok)
		var p4_ok = r.get("p4") == c.get("p4") and r.get("p4_alternativa", 0) == c.get("p4_alternativa", 0)
		_color_pregunta_label(lbl_p4, p4_ok)
	_style_card_btn(btn_p1_si, r.get("p1", "si") == "si")
	_style_card_btn(btn_p1_no, r.get("p1", "si") == "no")
	_style_card_btn(btn_p2_venta, r.get("p2", "venta") == "venta")
	_style_card_btn(btn_p2_compra, r.get("p2", "venta") == "compra")
	var iva_actual = str(f.get("tratamiento_iva", f.get("iva", "?")))
	if btn_p3_usar != null:
		var p3_lbl = btn_p3_usar.get_node_or_null("Lbl_Valor")
		if p3_lbl: p3_lbl.text = "Usar %s" % iva_actual
		_style_card_btn(btn_p3_usar, r.get("p3", "si") == "si")
	var p3_sel = r.get("p3_alternativa", "")
	_style_card_btn(btn_p3_21, p3_sel == "21")
	_style_card_btn(btn_p3_10, p3_sel == "10")
	_style_card_btn(btn_p3_4, p3_sel == "4")
	_style_card_btn(btn_p3_0, p3_sel == "0")
	var cta_actual = f.get("cuenta_pgc", "?")
	if btn_p4_usar != null:
		var p4_lbl = btn_p4_usar.get_node_or_null("Lbl_Valor")
		if p4_lbl: p4_lbl.text = "Usar %s" % str(cta_actual)
		_style_card_btn(btn_p4_usar, r.get("p4", "si") == "si")
	_style_card_btn(btn_p4_cambiar, r.get("p4", "si") == "no")
	var todas_ok = r.get("p1", "") != "" and r.get("p2", "") != "" and r.get("p3", "") != "" and r.get("p4", "") != ""
	if btn_siguiente_factura != null:
		btn_siguiente_factura.disabled = not todas_ok
	_populate_p4_alt_buttons(r)


func _populate_p4_alt_buttons(r: Dictionary):
	if p4_alt_grid == null:
		return
	for c in p4_alt_grid.get_children():
		c.queue_free()
	p4_alt_grid.visible = (r.get("p4", "si") == "no")
	if p4_alt_grid.visible:
		var f = all_facturas.get(_current_fid, {})
		var cuentas = ALL_CUENTAS
		var p4_alt_selected = r.get("p4_alternativa", 0)
		var cta_correcta = _inferir_cuenta_correcta(_current_fid)
		for cta in cuentas:
			var btn := PIEZA_FACTURA_DRAG.instantiate()
			btn.name = "BtnP4Alt_%s" % cta
			var lbl = btn.get_node("Lbl_Valor") as Label
			lbl.text = str(cta)
			lbl.add_theme_color_override("font_color", Color8(255, 255, 255))
			btn.custom_minimum_size = Vector2(60, 28)
			_style_card_btn(btn, cta == p4_alt_selected)
			if cta == cta_correcta:
				var hl := StyleBoxFlat.new()
				hl.bg_color = Color8(30, 70, 30)
				hl.set_border_width_all(2)
				hl.border_color = Color8(80, 255, 120)
				btn.add_theme_stylebox_override("normal", hl)
				btn.add_theme_stylebox_override("hover", hl)
				btn.add_theme_stylebox_override("pressed", hl)
			btn.pressed.connect(_on_inline_question.bind("p4_alternativa", cta))
			p4_alt_grid.add_child(btn)


func _style_card_btn(btn, selected: bool):
	if btn == null:
		return
	btn.add_theme_color_override("font_color", Color8(255, 255, 255))
	if selected:
		btn.add_theme_stylebox_override("normal", _make_btn_bg(25, 75, 130))
		btn.modulate = Color(0.3, 0.7, 1.0)
	else:
		btn.add_theme_stylebox_override("normal", _make_btn_bg(50, 50, 70))
		btn.modulate = Color(1, 1, 1)
	btn.add_theme_stylebox_override("hover", _make_btn_bg(60, 60, 80))
	btn.add_theme_stylebox_override("pressed", _make_btn_bg(40, 40, 60))


func _on_inline_question(pregunta: String, valor):
	var fid = _current_fid
	if fid == "" or not respuestas_por_factura.has(fid):
		return
	var r = respuestas_por_factura[fid]
	if pregunta == "p1":
		r["p1"] = valor
	elif pregunta == "p2":
		r["p2"] = valor
	elif pregunta == "p3":
		r["p3"] = valor
		if valor == "si":
			r["p3_alternativa"] = ""
	elif pregunta == "p4":
		r["p4"] = valor
		if valor == "si":
			r["p4_alternativa"] = 0
	elif pregunta == "p3_alternativa":
		r["p3"] = "no"
		r["p3_alternativa"] = valor
	elif pregunta == "p4_alternativa":
		r["p4"] = "no"
		r["p4_alternativa"] = valor
	respuestas_por_factura[fid] = r
	_apply_single_factura(fid)
	_recalcular_resumen()
	_refresh_question_buttons()
	_actualizar_estado_liquidacion()
	emit_signal("pregunta_respondida", fid, pregunta, str(valor))


func _apply_single_factura(fid: String):
	var r = respuestas_por_factura.get(fid, {})
	if r.is_empty():
		return
	var f = all_facturas[fid]
	f["impuestos_flag"] = "incluida" if r.get("p1", "si") == "si" else "fuera_periodo"
	if r.get("p1") == "no":
		f["impuestos_notas"] = "Excluida por el jugador (fuera de periodo)"
	f["tipo_iva_soportado_repercutido"] = "REPERCUTIDO" if r.get("p2", "venta") == "venta" else "SOPORTADO"
	if r.get("p3") == "no" and r.get("p3_alternativa", "") != "":
		f["tratamiento_iva"] = r["p3_alternativa"]
		f["impuestos_notas"] = "IVA sobrescrito por el jugador: %s" % r["p3_alternativa"]
	if r.get("p4") == "no" and r.get("p4_alternativa", 0) > 0:
		f["cuenta_pgc"] = r["p4_alternativa"]
		f["impuestos_notas"] = "Cuenta sobrescrita por el jugador: %s" % r["p4_alternativa"]
	f["respuestas"] = r.duplicate()
	f["impuestos_origen"] = "Impuestos"
	f["usuario_accion"] = "respondio_preguntas"
	all_facturas[fid] = f
	var pendiente = true
	var pr = respuestas_por_factura.get(fid, {})
	if pr.get("p1", "") != "" and pr.get("p2", "") != "" and pr.get("p3", "") != "" and pr.get("p4", "") != "":
		pendiente = false
	if pendiente:
		if fid not in facturas_pendientes:
			facturas_pendientes.append(fid)
	else:
		facturas_pendientes.erase(fid)
		var acc = {"fid": fid, "respuestas": pr.duplicate(), "timestamp": Time.get_date_string_from_system()}
		historial_acciones.append(acc)
		# Registrar intento (todas las preguntas respondidas = correcto)
		var fm = get_node_or_null("/root/FacturaManager")
		if fm != null and fm.has_method("registrar_intento"):
			fm.registrar_intento(fid, "Impuestos", true)


func _on_btn_siguiente_factura_pressed():
	var next = _current_index + 1
	if next >= _fids_orden.size():
		if btn_siguiente_factura != null:
			btn_siguiente_factura.visible = false
		return
	_show_factura(next)
	_update_feedback("Factura %d de %d" % [next + 1, _fids_orden.size()], AGENTS_PALETTE["neutro"])


func _recalcular_resumen():
	total_base = 0.0
	total_iva_soportado = 0.0
	total_iva_repercutido = 0.0
	var incluidas := 0
	for fid in all_facturas:
		var r = respuestas_por_factura.get(fid, {})
		if r.get("p1") == "no":
			continue
		if r.get("p1", "") == "":
			continue
		incluidas += 1
		var f = all_facturas[fid]
		var base = float(f.get("base_imponible", f.get("base", 0.0)))
		var iva_tasa_str = ""
		if r.get("p3") == "no" and r.get("p3_alternativa", "") != "":
			iva_tasa_str = r["p3_alternativa"]
		else:
			iva_tasa_str = str(f.get("tratamiento_iva", "0"))
		var tasa = 0.0
		if iva_tasa_str == "21" or iva_tasa_str == "10" or iva_tasa_str == "4":
			tasa = float(iva_tasa_str)
		elif iva_tasa_str == "0_EXENTO" or iva_tasa_str == "0_INTRA" or iva_tasa_str == "0_EXPORTA" or iva_tasa_str == "0_FACTURA" or iva_tasa_str == "0_MAS_DUA":
			tasa = 0.0
		else:
			tasa = float(iva_tasa_str) if iva_tasa_str.is_valid_float() else float(f.get("iva", 0))
		var iva_monto = base * (tasa / 100.0)
		var tipo = r.get("p2", str(f.get("tipo_iva_soportado_repercutido", "")))
		if tipo == "venta" or tipo == "REPERCUTIDO":
			total_iva_repercutido += iva_monto
		else:
			total_iva_soportado += iva_monto
		total_base += base
	iva_resultado = total_iva_repercutido - total_iva_soportado
	liquidacion.total_base = total_base
	liquidacion.iva_soportado = total_iva_soportado
	liquidacion.iva_repercutido = total_iva_repercutido
	liquidacion.iva_resultado = iva_resultado
	_mostrar_resumen(incluidas)


func _mostrar_resumen(incluidas: int):
	var total = all_facturas.size()
	_set_text(lbl_base_imponible, "Base Imponible Total:  %.2f" % total_base)
	_set_text(lbl_iva_soportado, "IVA Soportado:  %.2f" % total_iva_soportado)
	_set_text(lbl_iva_repercutido, "IVA Repercutido:  %.2f" % total_iva_repercutido)
	var signo = "a ingresar" if iva_resultado >= 0 else "a devolver"
	_set_text(lbl_resultado, "Resultado:  %.2f (%s)" % [abs(iva_resultado), signo])
	_set_text(lbl_facturas_incluidas, "Facturas incluidas: %d / %d" % [incluidas, total])


func _on_btn_presentar():
	if liquidacion.estado == "presentada":
		_update_feedback("La liquidacion ya ha sido presentada.", AGENTS_PALETTE["neutro"])
		return
	if facturas_pendientes.size() > 0:
		_update_feedback("Hay %d factura(s) pendiente(s). Responde todas antes de presentar." % facturas_pendientes.size(), AGENTS_PALETTE["error"])
		return
	liquidacion.estado = "presentada"
	_actualizar_estado_liquidacion()
	_update_feedback("Liquidacion presentada correctamente.", AGENTS_PALETTE["correcto"])
	if btn_presentar != null:
		btn_presentar.disabled = true
	emit_signal("presentar_pressed")


func _actualizar_estado_liquidacion():
	if lbl_estado_liquidacion == null:
		return
	if liquidacion.estado == "presentada":
		lbl_estado_liquidacion.text = "Estado: Presentada"
		lbl_estado_liquidacion.add_theme_color_override("font_color", Color8(80, 255, 120))
	elif facturas_pendientes.size() > 0:
		lbl_estado_liquidacion.text = "Estado: Borrador — %d pendiente(s)" % facturas_pendientes.size()
		lbl_estado_liquidacion.add_theme_color_override("font_color", Color8(255, 200, 80))
	else:
		lbl_estado_liquidacion.text = "Estado: Completo — listo para presentar"
		lbl_estado_liquidacion.add_theme_color_override("font_color", Color8(180, 220, 255))


func _on_boton_siguiente_pressed():
	if _navigating_away:
		return
	_navigating_away = true
	# Registrar skip para facturas pendientes
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("registrar_skip"):
		for fid in facturas_pendientes:
			fm.registrar_skip(fid, "Impuestos")
	if facturas_pendientes.size() > 0:
		liquidacion.estado = "borrador"
		liquidacion.facturas_pendientes = facturas_pendientes.duplicate()
		emit_signal("guardar_borrador")
	var out_payload: Dictionary = {
		"success": liquidacion.estado == "presentada",
		"processed_facturas": _facturas_as_array(all_facturas),
		"impuestos_result": {
			"liquidacion": liquidacion.duplicate(true),
			"historial_acciones": historial_acciones.duplicate(true)
		}
	}
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(out_payload.duplicate(true))
	emit_signal("minijuego_completado", out_payload)


func _set_text(lbl: Label, txt: String):
	if lbl != null:
		lbl.text = txt
