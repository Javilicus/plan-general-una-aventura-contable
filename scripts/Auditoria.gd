extends "res://scripts/MinigameBase.gd"

const CARD_AUDITORIA = preload("res://scenes/Minijuegos/CardAuditoria.tscn")

var all_facturas: Dictionary = {}
var factura_ids: Array = []
var _payload_loaded: bool = false
var _navigating_away: bool = false
var boton_siguiente = null
var auditoria_completada: bool = false

var marcadas_como_error: Array = []
var errores_reales: Dictionary = {}  # fid -> true si tiene error

var facturas_container: VBoxContainer
var btn_finalizar
var lbl_resultado: Label

func _ready():
	_cache_ui()
	_wire_buttons()
	_apply_styles()
	_cargar_payload_desde_gamestate()
	_setup_next_button(boton_siguiente)
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)

func _cache_ui():
	var mm = get_node_or_null("MainMargin")
	if mm == null:
		return
	var sf = mm.get_node_or_null("ScrollFacturas")
	if sf != null:
		facturas_container = sf.get_node_or_null("FacturasContainer") as VBoxContainer
	btn_finalizar = mm.get_node_or_null("BtnFinalizar")
	lbl_resultado = mm.get_node_or_null("LabelResultado") as Label
	feedback_label = mm.get_node_or_null("FeedbackLabel") as Label
	var cui = get_node_or_null("ContenedorUi")
	if cui != null:
		boton_siguiente = cui.get_node_or_null("BotonSiguiente")

func _wire_buttons():
	if btn_finalizar != null:
		btn_finalizar.pressed.connect(_on_btn_finalizar)

func _apply_styles():
	var white = Color8(255, 255, 255)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color8(30, 30, 40)
	bg.set_corner_radius_all(6)
	var mm = get_node_or_null("MainMargin")
	if mm == null:
		return
	for n in [mm.get_node_or_null("PanelAuditoria"), mm.get_node_or_null("PanelResultado")]:
		if n != null and n is Panel:
			n.add_theme_stylebox_override("panel", bg)
	if lbl_resultado != null:
		lbl_resultado.add_theme_color_override("font_color", white)
	if feedback_label != null:
		feedback_label.add_theme_color_override("font_color", Color8(180, 180, 180))

func _cargar_payload_desde_gamestate():
	if _payload_loaded:
		return
	var gs = get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method("get_minigame_result"):
		return
	var mr = gs.get_minigame_result()
	if typeof(mr) == TYPE_DICTIONARY and mr.has("processed_facturas"):
		set_payload({"processed_facturas": mr["processed_facturas"], "stats": mr.get("stats", {})})

func _detectar_errores_reales():
	errores_reales.clear()
	for fid in all_facturas:
		var f = all_facturas[fid]
		var tiene_error = false
		var nc = str(f.get("naturaleza_contable", "")).to_upper()
		var cta = f.get("cuenta_pgc", 0)
		var to = str(f.get("tipo_operacion", ""))
		var ti = str(f.get("tratamiento_iva", ""))
		var concepto = str(f.get("concepto", f.get("descripcion", ""))).to_lower()
		var conc_es_venta = "venta" in concepto or "venta" in str(f.get("proveedor_cliente", "")).to_lower()
		var conc_es_compra = "compra" in concepto or "proveedor" in str(f.get("proveedor_cliente", "")).to_lower()

		# Error 1: naturaleza INGRESO pero cuenta de GASTO
		if nc == "INGRESO" and cta in [600, 623, 629, 621, 640]:
			tiene_error = true
			f["error_tipo"] = "cuenta_no_coincide_con_naturaleza"
		# Error 2: naturaleza GASTO pero cuenta de INGRESO
		elif nc == "GASTO" and cta in [700, 705]:
			tiene_error = true
			f["error_tipo"] = "cuenta_no_coincide_con_naturaleza"
		# Error 3: concepto venta pero tipo_operacion no coincide
		elif conc_es_venta and to == "":
			tiene_error = true
			f["error_tipo"] = "tipo_operacion_no_asignado"
		# Error 4: IVA 0_EXENTO pero no es exenta
		elif ti == "0_EXENTO" and to != "EXENTA":
			tiene_error = true
			f["error_tipo"] = "iva_no_coincide_con_operacion"

		if tiene_error:
			errores_reales[fid] = true
		f["tiene_error_auditoria"] = tiene_error
		all_facturas[fid] = f

func set_payload(data: Dictionary):
	if _payload_loaded:
		return
	_payload_loaded = true
	var incoming = data.get("processed_facturas", [])
	all_facturas.clear()
	factura_ids.clear()
	marcadas_como_error.clear()
	for f in incoming:
		if typeof(f) != TYPE_DICTIONARY:
			continue
		var fid = str(f.get("id", ""))
		if fid == "":
			continue
		all_facturas[fid] = f.duplicate(true)
		factura_ids.append(fid)
	if all_facturas.size() == 0:
		_update_feedback("No hay facturas para auditar.", AGENTS_PALETTE["neutro"])
		return
	_detectar_errores_reales()
	_build_cards()
	var total_errores = 0
	for fid in errores_reales:
		if errores_reales[fid]:
			total_errores += 1
	_update_feedback("Auditoria iniciada. Revisa las facturas y marca las que tengan errores. (%d errores detectables)" % total_errores, AGENTS_PALETTE["neutro"])
	if lbl_resultado != null:
		lbl_resultado.text = "Errores reales: %d | Marcados: 0" % total_errores

func _build_cards():
	if facturas_container == null:
		return
	for c in facturas_container.get_children():
		c.queue_free()
	for fid in all_facturas:
		var card = _make_card(fid)
		if card != null:
			facturas_container.add_child(card)

func _make_btn_style(r: int, g: int, b: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(r, g, b)
	sb.set_corner_radius_all(4)
	return sb

func _make_card(fid: String) -> Panel:
	var f = all_facturas.get(fid, {})
	if f.is_empty():
		return null
	var card := CARD_AUDITORIA.instantiate()
	card.name = "AuditCard_%s" % fid
	var vb := card.get_node("VBox") as VBoxContainer
	var hb := card.get_node("VBox/HBox") as HBoxContainer
	var lbl := card.get_node("VBox/HBox/Lbl_ID") as Label
	var prov = str(f.get("proveedor_cliente", f.get("proveedor", "-")))
	lbl.text = "%s | %s" % [fid, prov]
	var nc = str(f.get("naturaleza_contable", "?"))
	var cta = f.get("cuenta_pgc", "?")
	var ti = str(f.get("tratamiento_iva", "?"))
	var to = str(f.get("tipo_operacion", "?"))
	var info := card.get_node("VBox/Lbl_Info") as Label
	info.text = "Naturaleza: %s | Cuenta: %s | IVA: %s | Operacion: %s" % [nc, cta, ti, to]
	var btn_err := card.get_node("VBox/HBox/BtnError") as TextureButton
	btn_err.name = "BtnError_%s" % fid
	var lbl_btn := card.get_node("VBox/HBox/BtnError/Lbl_Valor") as Label
	lbl_btn.text = "Marcar error" if fid not in marcadas_como_error else "Error marcado"
	var is_marked = fid in marcadas_como_error
	btn_err.add_theme_stylebox_override("normal", _make_btn_style(140 if is_marked else 50, 50 if is_marked else 50, 50 if is_marked else 70))
	btn_err.pressed.connect(_on_marcar_error.bind(fid, btn_err, lbl_btn))
	return card


func _on_marcar_error(fid: String, btn, lbl_btn: Label):
	if auditoria_completada:
		return
	if fid in marcadas_como_error:
		marcadas_como_error.erase(fid)
		lbl_btn.text = "Marcar error"
		btn.add_theme_stylebox_override("normal", _make_btn_style(50, 50, 70))
	else:
		marcadas_como_error.append(fid)
		lbl_btn.text = "Error marcado"
		btn.add_theme_stylebox_override("normal", _make_btn_style(140, 50, 50))
	var total = 0
	for efid in errores_reales:
		if errores_reales[efid]:
			total += 1
	if lbl_resultado != null:
		lbl_resultado.text = "Errores reales: %d | Marcados: %d" % [total, marcadas_como_error.size()]

func _on_btn_finalizar():
	if auditoria_completada:
		return
	var aciertos = 0
	var total_reales = 0
	for fid in errores_reales:
		if errores_reales[fid]:
			total_reales += 1
			if fid in marcadas_como_error:
				aciertos += 1
	var falsos_positivos = 0
	for fid in marcadas_como_error:
		if not errores_reales.get(fid, false):
			falsos_positivos += 1
	var precision = float(aciertos) / float(total_reales) if total_reales > 0 else 1.0
	if precision >= 0.5 and falsos_positivos <= total_reales:
		auditoria_completada = true
		for fid in all_facturas:
			all_facturas[fid]["auditoria_completada"] = true
			all_facturas[fid]["errores_detectados"] = fid in marcadas_como_error
		var msg = "Auditoria completada. Errores encontrados: %d/%d (prec: %d%%)" % [aciertos, total_reales, int(precision * 100)]
		_update_feedback(msg, AGENTS_PALETTE["correcto"])
		if lbl_resultado != null:
			lbl_resultado.text = msg
		if btn_finalizar != null:
			btn_finalizar.disabled = true
	else:
		_update_feedback("Resultado insuficiente. Aciertos: %d/%d, Falsos positivos: %d. Revisa de nuevo." % [aciertos, total_reales, falsos_positivos], AGENTS_PALETTE["error"])

func _on_boton_siguiente_pressed():
	if _navigating_away:
		return
	_navigating_away = true
	var out_payload: Dictionary = {
		"success": auditoria_completada,
		"processed_facturas": _facturas_as_array(all_facturas),
		"auditoria_result": {
			"completada": auditoria_completada,
			"errores_detectados": marcadas_como_error.duplicate()
		}
	}
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(out_payload.duplicate(true))
	emit_signal("minijuego_completado", out_payload)

