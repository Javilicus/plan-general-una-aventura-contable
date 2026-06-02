extends "res://scripts/MinigameBase.gd"

const BATCH_SIZE: int = 6
const CONCEPTO_BANK_ES = {
	"REPERCUTIDO": "Cobro",
	"SOPORTADO": "Pago"
}
const PIEZA_FACTURA_DRAG = preload("res://scenes/Minijuegos/PiezaFacturaDrag.tscn")

@export var debug: bool = true

var all_facturas: Dictionary = {}
var visible_factura_ids: Array = []
var movimientos: Array = []
var pendientes_idx: Array = []
var conciliaciones: Dictionary = {}
var selected_factura_id: String = ""
var selected_mov_idx: int = -1

var main_margin: Control
var texture_rect: TextureRect
var facturas_container: VBoxContainer
var movimientos_container: Container
var conciliadas_container: VBoxContainer
var detail_concepto: Label
var detail_importes: Label
var detail_info: Label
var boton_validar
var boton_siguiente
var arrow_overlay: Control = null
var _drop_button_script: GDScript = null
var _animating: bool = false
var _pending_factura_ids: Array = []

func _ready():
	_cache_nodes()
	arrow_overlay = _create_arrow_overlay()
	if arrow_overlay != null:
		arrow_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://scripts/DropButton.gd"):
		_drop_button_script = load("res://scripts/DropButton.gd")
	_wire_buttons()
	_update_top_panel({})
	_update_feedback("Selecciona una factura, luego un movimiento bancario.", AGENTS_PALETTE["neutro"])
	_ensure_next_button()
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)

func _cache_nodes():
	main_margin = get_node_or_null("MainMargin") as Control
	if main_margin == null:
		return
	texture_rect = main_margin.get_node_or_null("TextureRect") as TextureRect
	facturas_container = main_margin.get_node_or_null("PanelFacturas/Scroll/FacturasContainer") as VBoxContainer
	movimientos_container = main_margin.get_node_or_null("PanelMovimientos/Scroll/MovimientosContainer") as Container
	conciliadas_container = main_margin.get_node_or_null("PanelConciliadas/Scroll/ConciliadasContainer") as VBoxContainer
	feedback_label = main_margin.get_node_or_null("FeedbackLabel") as Label
	detail_concepto = main_margin.get_node_or_null("PanelDetalleFactura/LabelFacturaConcepto") as Label
	detail_importes = main_margin.get_node_or_null("PanelDetalleFactura/LabelFacturaImportes") as Label
	detail_info = main_margin.get_node_or_null("PanelDetalleFactura/LabelFacturaInfo") as Label

	var cui = get_node_or_null("ContenedorUi")
	if cui != null:
		boton_validar = cui.get_node_or_null("BotonValidar")
		boton_siguiente = cui.get_node_or_null("BotonSiguiente")
	var lbl_pendientes = main_margin.get_node_or_null("PanelFacturas/LabelTitulo") as Label
	if lbl_pendientes != null:
		lbl_pendientes.add_theme_color_override("font_color", Color8(33, 150, 242))
	var lbl_movimientos = main_margin.get_node_or_null("PanelMovimientos/LabelTitulo") as Label
	if lbl_movimientos != null:
		lbl_movimientos.add_theme_color_override("font_color", Color8(242, 150, 33))
	var lbl_conciliadas = main_margin.get_node_or_null("PanelConciliadas/LabelTitulo") as Label
	if lbl_conciliadas != null:
		lbl_conciliadas.add_theme_color_override("font_color", Color8(76, 176, 79))

func _wire_buttons():
	if boton_validar != null:
		boton_validar.pressed.connect(_on_boton_validar_pressed)
	if boton_siguiente != null:
		boton_siguiente.pressed.connect(_on_boton_siguiente_pressed)

func _create_arrow_overlay() -> Control:
	var overlay = Control.new()
	overlay.name = "ArrowOverlay"
	overlay.anchor_left = 0.0
	overlay.anchor_top = 0.0
	overlay.anchor_right = 1.0
	overlay.anchor_bottom = 1.0
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://scripts/ArrowOverlay.gd"):
		overlay.set_script(load("res://scripts/ArrowOverlay.gd"))
	if main_margin != null:
		main_margin.add_child(overlay)
	return overlay

func set_payload(data: Dictionary) -> void:
	if debug:
		print("[Conciliacion] set_payload recibido: %d keys" % data.size())
	var incoming = data.get("processed_facturas", [])
	if typeof(incoming) != TYPE_ARRAY:
		incoming = []
	all_facturas.clear()
	visible_factura_ids.clear()
	selected_factura_id = ""
	selected_mov_idx = -1
	conciliaciones.clear()
	movimientos.clear()
	pendientes_idx.clear()
	_pending_factura_ids.clear()
	for f in incoming:
		if typeof(f) != TYPE_DICTIONARY:
			continue
		var fc: Dictionary = f.duplicate(true)
		var fid: String = str(fc.get("id", ""))
		if fid == "":
			fid = "C-%d" % randi()
			fc["id"] = fid
		if not fc.has("base"):
			fc["base"] = fc.get("importe", 0.0) / 1.21
		if not fc.has("iva"):
			fc["iva"] = 21.0
		if not fc.has("tipo_iva_soportado_repercutido"):
			var tipo = str(fc.get("tipo", "Activo")).to_upper()
			fc["tipo_iva_soportado_repercutido"] = "SOPORTADO" if tipo in ["ACTIVO", "GASTO"] else "REPERCUTIDO"
		if not fc.has("concepto"):
			fc["concepto"] = fc.get("descripcion", "Factura")
		all_facturas[fid] = fc
	for fid in all_facturas.keys():
		_pending_factura_ids.append(fid)
	_pending_factura_ids.shuffle()
	_load_next_batch()

func _load_next_batch():
	movimientos.clear()
	pendientes_idx.clear()
	visible_factura_ids.clear()
	selected_factura_id = ""
	selected_mov_idx = -1
	var take = mini(BATCH_SIZE, _pending_factura_ids.size())
	if take == 0:
		return
	for i in range(take):
		var fid = _pending_factura_ids[i] as String
		visible_factura_ids.append(fid)
	_pending_factura_ids = _pending_factura_ids.slice(take)
	_generar_movimientos_para_batch()
	_rebuild_factura_list()
	_rebuild_movimientos_list()
	_rebuild_conciliadas_list()
	_update_arrow()
	if visible_factura_ids.size() > 0:
		_on_factura_pressed(visible_factura_ids[0])
	if debug:
		print("[Conciliacion] Nueva tanda: %d facturas, %d pendientes fuera" % [visible_factura_ids.size(), _pending_factura_ids.size()])

func _generar_movimientos_para_batch():
	movimientos.clear()
	pendientes_idx.clear()
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	for fid in visible_factura_ids:
		var f = all_facturas.get(fid, {})
		if typeof(f) != TYPE_DICTIONARY:
			continue
		var base = float(f.get("base", 0.0))
		var iva_pct = float(f.get("iva", 21.0))
		var total = base + (base * iva_pct / 100.0)
		var iva_signo = f.get("tipo_iva_soportado_repercutido", "SOPORTADO")
		var signo = -1.0 if iva_signo == "SOPORTADO" else 1.0
		var expected = round(total * signo * 100.0) / 100.0
		var concepto = str(f.get("concepto", ""))
		var fecha = f.get("fecha", Time.get_date_string_from_system())
		var tipo_mov = "INGRESO" if signo > 0 else "GASTO"
		var matching_mov = {
			"id": "BM-%s-COINCIDE" % fid,
			"factura_id_esperada": fid,
			"concepto": concepto,
			"importe_esperado": expected,
			"importe": expected,
			"fecha": fecha,
			"tipo": tipo_mov,
			"conciliado": false
		}
		movimientos.append(matching_mov)
		var decoy_diff = 0.0
		while abs(decoy_diff) <= 0.01:
			decoy_diff = round((rng.randf_range(-8.0, 8.0)) * 100.0) / 100.0
		var decoy_import = round((expected + decoy_diff) * 100.0) / 100.0
		var decoy = {
			"id": "BM-%s-SENUELO" % fid,
			"factura_id_esperada": "",
			"concepto": concepto,
			"importe_esperado": expected,
			"importe": decoy_import,
			"fecha": fecha,
			"tipo": tipo_mov,
			"conciliado": false
		}
		movimientos.append(decoy)
	var perm = []
	for i in range(movimientos.size()):
		perm.append(i)
	perm.shuffle()
	var reordered = []
	for i in perm:
		reordered.append(movimientos[i])
	pendientes_idx = []
	for i in range(reordered.size()):
		pendientes_idx.append(i)
		reordered[i]["_original_idx"] = i
	movimientos = reordered
	if debug:
		print("[Conciliacion] Tanda: %d facturas -> %d movimientos (%d correctos + %d señuelos)" % [visible_factura_ids.size(), movimientos.size(), visible_factura_ids.size(), visible_factura_ids.size()])

func _update_selection_visuals():
	_update_factura_selection()
	_update_movimiento_selection()

func _update_factura_selection():
	if facturas_container == null:
		return
	for child in facturas_container.get_children():
		if not (child is BaseButton):
			continue
		if child.name == "FacturaBtn_%s" % selected_factura_id:
			child.modulate = AGENTS_PALETTE["azul"]
		elif child.modulate != AGENTS_PALETTE["correcto"]:
			child.modulate = Color(1, 1, 1)

func _update_movimiento_selection():
	if movimientos_container == null:
		return
	for child in movimientos_container.get_children():
		if not (child is BaseButton):
			continue
		if selected_mov_idx >= 0 and child.name == "MovBtn_%d" % selected_mov_idx:
			child.modulate = AGENTS_PALETTE["azul"]
		elif child.modulate != AGENTS_PALETTE["correcto"]:
			child.modulate = Color(1, 1, 1)

func _rebuild_factura_list():
	if facturas_container == null:
		return
	for c in facturas_container.get_children():
		c.queue_free()
	if visible_factura_ids.size() == 0:
		var lbl = Label.new()
		lbl.text = "✓ Todas conciliadas"
		lbl.modulate = AGENTS_PALETTE["correcto"]
		facturas_container.add_child(lbl)
		return
	for fid in visible_factura_ids:
		var f = all_facturas.get(fid, {})
		if typeof(f) != TYPE_DICTIONARY:
			continue
		var btn := PIEZA_FACTURA_DRAG.instantiate()
		var concepto = str(f.get("concepto", "—"))
		var total = _calcular_total(f)
		var iva_signo = str(f.get("tipo_iva_soportado_repercutido", "SOPORTADO"))
		var tipo_txt = CONCEPTO_BANK_ES.get(iva_signo, iva_signo)
		var lbl = _make_tb_label(btn)
		lbl.text = "%s — €%.2f (%s)" % [concepto, total, tipo_txt]
		btn.custom_minimum_size = Vector2(130, 28)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.name = "FacturaBtn_%s" % fid
		btn.pressed.connect(_on_factura_pressed.bind(fid))
		if fid == selected_factura_id:
			btn.modulate = AGENTS_PALETTE["azul"]
		facturas_container.add_child(btn)
	if debug:
		print("[Conciliacion] Panel facturas: %d visibles" % visible_factura_ids.size())

func _rebuild_movimientos_list():
	if movimientos_container == null:
		return
	for c in movimientos_container.get_children():
		c.queue_free()
	if pendientes_idx.size() == 0:
		var lbl = Label.new()
		lbl.text = "✓ Todos conciliados"
		lbl.modulate = AGENTS_PALETTE["correcto"]
		movimientos_container.add_child(lbl)
		return
	for idx in pendientes_idx:
		if idx < 0 or idx >= movimientos.size():
			continue
		var m = movimientos[idx]
		if typeof(m) != TYPE_DICTIONARY:
			continue
		var conc = m.get("conciliado", false)
		if conc:
			continue
		var btn
		if _drop_button_script != null:
			btn = _drop_button_script.new()
			btn.set("drop_idx", idx)
			if btn.has_signal("dropped_on_me"):
				btn.dropped_on_me.connect(_on_dropped_on_movimiento)
		else:
			btn = PIEZA_FACTURA_DRAG.instantiate()
		var importe = float(m.get("importe", 0.0))
		var concepto = str(m.get("concepto", "—"))
		var tipo = str(m.get("tipo", "GASTO"))
		var signo_str = "+" if tipo == "INGRESO" else ""
		var lbl = _make_tb_label(btn)
		lbl.text = "%s%s %.2f — %s" % [signo_str, "€", importe, concepto]
		btn.custom_minimum_size = Vector2(140, 28)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.name = "MovBtn_%d" % idx
		btn.pressed.connect(_on_movimiento_pressed.bind(idx))
		if idx == selected_mov_idx:
			btn.modulate = AGENTS_PALETTE["azul"]
		movimientos_container.add_child(btn)

func _rebuild_conciliadas_list():
	if conciliadas_container == null:
		return
	for c in conciliadas_container.get_children():
		c.queue_free()
	for fid in conciliaciones.keys():
		var info = conciliaciones[fid]
		if typeof(info) != TYPE_DICTIONARY:
			continue
		var f = all_facturas.get(fid, {})
		var midx = info.get("mov_idx", -1)
		var m = {}
		if midx >= 0 and midx < movimientos.size():
			m = movimientos[midx]
		var total = _calcular_total(f)
		var importe_mov = float(m.get("importe", 0.0))
		var lbl = Label.new()
		lbl.text = "✓ %s — €%.2f ↔ €%.2f" % [str(f.get("concepto", "—")), total, abs(importe_mov)]
		lbl.modulate = AGENTS_PALETTE["correcto"]
		lbl.custom_minimum_size = Vector2(200, 20)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		conciliadas_container.add_child(lbl)
	var count = conciliaciones.keys().size()
	var total_f = all_facturas.keys().size()
	if debug:
		print("[Conciliacion] Conciliadas: %d / %d" % [count, total_f])

func _update_arrow():
	if arrow_overlay == null:
		return
	if selected_factura_id == "" or selected_mov_idx < 0:
		arrow_overlay.hide_arrow()
		return
	var factura_btn = _find_button_named("FacturaBtn_%s" % selected_factura_id)
	var mov_btn = _find_button_named("MovBtn_%d" % selected_mov_idx)
	if factura_btn == null or mov_btn == null:
		arrow_overlay.hide_arrow()
		return
	if not (is_instance_valid(factura_btn) and is_instance_valid(mov_btn)):
		arrow_overlay.hide_arrow()
		return
	var from_g = factura_btn.get_global_rect().end
	from_g.y -= factura_btn.get_global_rect().size.y / 2
	var to_g = mov_btn.get_global_rect().position
	to_g.y += mov_btn.get_global_rect().size.y / 2
	var overlay_pos = arrow_overlay.get_global_rect().position
	var from_l = from_g - overlay_pos
	var to_l = to_g - overlay_pos
	arrow_overlay.set_arrow(from_l, to_l)

func _find_button_named(name: String) -> TextureButton:
	for container in [facturas_container, movimientos_container]:
		if container == null:
			continue
		for child in container.get_children():
			if child is BaseButton and child.name == name:
				return child
	return null

func _on_factura_pressed(fid: String):
	if _animating or conciliaciones.has(fid):
		return
	selected_factura_id = fid
	selected_mov_idx = -1
	var f = all_facturas.get(fid, {})
	_update_top_panel(f)
	_update_feedback("Factura seleccionada. Ahora elige un movimiento bancario.", AGENTS_PALETTE["azul"])
	_update_selection_visuals()
	_update_arrow()

func _on_dropped_on_movimiento(idx: int, data: Dictionary):
	var fid = data.get("id", "")
	if fid == "":
		return
	selected_factura_id = fid
	_on_movimiento_pressed(idx)

func _on_movimiento_pressed(idx: int):
	if _animating or idx < 0 or idx >= movimientos.size():
		return
	var m = movimientos[idx]
	if m.get("conciliado", false):
		return
	if selected_factura_id == "":
		selected_mov_idx = idx
		_update_feedback("Movimiento seleccionado. Primero elige una factura.", AGENTS_PALETTE["naranja"])
		_update_movimiento_selection()
		_update_arrow()
		return
	if conciliaciones.has(selected_factura_id):
		selected_factura_id = ""
		selected_mov_idx = -1
		_update_selection_visuals()
		_update_arrow()
		return
	_intentar_conciliar(selected_factura_id, idx)

func _intentar_conciliar(fid: String, midx: int):
	if _animating:
		return
	_animating = true
	var f = all_facturas.get(fid, {})
	if typeof(f) != TYPE_DICTIONARY:
		_animating = false
		selected_factura_id = ""
		selected_mov_idx = -1
		return
	var m = movimientos[midx]
	if typeof(m) != TYPE_DICTIONARY:
		_animating = false
		selected_factura_id = ""
		selected_mov_idx = -1
		return
	var total = _calcular_total(f)
	var iva_signo = f.get("tipo_iva_soportado_repercutido", "SOPORTADO")
	var signo = -1.0 if iva_signo == "SOPORTADO" else 1.0
	var importe_esperado = round(total * signo * 100.0) / 100.0
	var importe_real = float(m.get("importe", 0.0))
	var diff = abs(importe_real - importe_esperado)
	var tolerance = 0.01
	var fm = get_node_or_null("/root/FacturaManager")
	if diff <= tolerance:
		if fm != null:
			fm.registrar_intento(fid, "ConciliacionBancaria", true)
		await _marcar_conciliado(fid, midx)
	else:
		var res = fm.registrar_intento(fid, "ConciliacionBancaria", false)
		if res.force_advance:
			if debug:
				print("[ConciliacionBancaria] Avance forzado por penalización: %s" % fid)
			_update_feedback("⚠️ Avance forzado (recompensa 50%%)", Color8(255, 200, 50))
			await _marcar_conciliado(fid, midx)
		else:
			await _mostrar_error_conciliacion(fid, midx, diff)
	_animating = false

func _marcar_conciliado(fid: String, midx: int):
	conciliaciones[fid] = {"mov_idx": midx, "fecha": Time.get_date_string_from_system()}
	var m = movimientos[midx]
	m["conciliado"] = true
	m["factura_id_conciliada"] = fid
	var f = all_facturas[fid]
	f["conciliado"] = true
	f["fecha_conciliacion"] = Time.get_date_string_from_system()
	f["movimiento_bancario_id"] = m.get("id", "")
	_show_success_arrow(fid, midx)
	var fb = _find_button_named("FacturaBtn_%s" % fid)
	var mb = _find_button_named("MovBtn_%d" % midx)
	if fb != null:
		fb.modulate = AGENTS_PALETTE["correcto"]
	if mb != null:
		mb.modulate = AGENTS_PALETTE["correcto"]
	await get_tree().create_timer(0.8).timeout
	var remove_idx = pendientes_idx.find(midx)
	if remove_idx >= 0:
		pendientes_idx.remove_at(remove_idx)
	visible_factura_ids.erase(fid)
	var total_f = all_facturas.keys().size()
	var conc_count = conciliaciones.keys().size()
	_update_feedback("✓ Conciliado! (%d / %d)" % [conc_count, total_f], AGENTS_PALETTE["correcto"])
	selected_factura_id = ""
	selected_mov_idx = -1
	if arrow_overlay != null:
		arrow_overlay.hide_arrow()
	if visible_factura_ids.size() == 0 and _pending_factura_ids.size() > 0:
		await get_tree().create_timer(0.5).timeout
		_load_next_batch()
		return
	_rebuild_factura_list()
	_rebuild_movimientos_list()
	_rebuild_conciliadas_list()
	_update_arrow()
	if _is_minigame_completed():
		_update_feedback("✓ Todas las facturas conciliadas correctamente.", AGENTS_PALETTE["correcto"])
		if boton_validar != null:
			boton_validar.disabled = false

func _mostrar_error_conciliacion(fid: String, midx: int, diff: float):
	_update_feedback("Diferencia de €%.2f — no coincide. Revisa los importes." % diff, AGENTS_PALETTE["error"])
	var fb = _find_button_named("FacturaBtn_%s" % fid)
	var mb = _find_button_named("MovBtn_%d" % midx)
	if fb != null:
		fb.modulate = AGENTS_PALETTE["error"]
		_shake_button(fb)
	if mb != null:
		mb.modulate = AGENTS_PALETTE["error"]
		_shake_button(mb)
	await get_tree().create_timer(0.6).timeout
	if fb != null and is_instance_valid(fb):
		fb.modulate = Color(1, 1, 1)
	if mb != null and is_instance_valid(mb):
		mb.modulate = Color(1, 1, 1)
	selected_factura_id = ""
	selected_mov_idx = -1
	_rebuild_factura_list()
	_rebuild_movimientos_list()
	_update_arrow()

func _show_success_arrow(fid: String, midx: int):
	if arrow_overlay == null:
		return
	var fb = _find_button_named("FacturaBtn_%s" % fid)
	var mb = _find_button_named("MovBtn_%d" % midx)
	if fb == null or mb == null:
		return
	var from_g = fb.get_global_rect().end
	from_g.y -= fb.get_global_rect().size.y / 2
	var to_g = mb.get_global_rect().position
	to_g.y += mb.get_global_rect().size.y / 2
	var overlay_pos = arrow_overlay.get_global_rect().position
	var from_l = from_g - overlay_pos
	var to_l = to_g - overlay_pos
	arrow_overlay.set_arrow(from_l, to_l, AGENTS_PALETTE["correcto"])

func _shake_button(btn):
	var tween = create_tween()
	tween.set_parallel(false)
	for i in 4:
		tween.tween_property(btn, "rotation_degrees", 4.0, 0.03)
		tween.tween_property(btn, "rotation_degrees", -4.0, 0.03)
	tween.tween_property(btn, "rotation_degrees", 0.0, 0.03)
	tween.set_parallel(true)
	tween.tween_property(btn, "modulate", Color(1, 1, 1), 0.15)

func _calcular_total(f: Dictionary) -> float:
	var base = float(f.get("base", 0.0))
	var iva_pct = float(f.get("iva", 21.0))
	return round((base + base * iva_pct / 100.0) * 100.0) / 100.0

func _update_top_panel(f: Dictionary):
	if detail_concepto != null:
		detail_concepto.text = "Concepto: " + str(f.get("concepto", "—"))
	if detail_importes != null:
		var base = float(f.get("base", 0.0))
		var iva_pct = float(f.get("iva", 21.0))
		var total = _calcular_total(f)
		detail_importes.text = "Base: €%.2f | IVA: %d%% | Total: €%.2f" % [base, int(iva_pct), total]
	if detail_info != null:
		var tipo_iva = str(f.get("tipo_iva_soportado_repercutido", "—"))
		var tipo_op = str(f.get("tipo_operacion", "—"))
		var cuenta = f.get("cuenta_pgc", "—")
		detail_info.text = "IVA: %s | Operación: %s | Cuenta PGC: %s" % [tipo_iva, tipo_op, str(cuenta)]
	_update_feedback_state()

func _update_feedback_state():
	if detail_info == null or detail_importes == null:
		return

func _update_feedback(msg: String, color: Color):
	if feedback_label != null:
		feedback_label.text = msg
		feedback_label.modulate = color

func _is_minigame_completed() -> bool:
	return visible_factura_ids.size() == 0 and _pending_factura_ids.size() == 0

func _conciliacion_facturas_as_array() -> Array:
	var arr: Array = []
	for fid in all_facturas.keys():
		var f = all_facturas[fid]
		if typeof(f) == TYPE_DICTIONARY:
			var out = f.duplicate(true)
			out["conciliado"] = conciliaciones.has(fid)
			if conciliaciones.has(fid):
				var info = conciliaciones[fid]
				out["fecha_conciliacion"] = info.get("fecha", "")
				var midx = info.get("mov_idx", -1)
				if midx >= 0 and midx < movimientos.size():
					out["movimiento_bancario_id"] = movimientos[midx].get("id", "")
			arr.append(out)
	return arr

func _ensure_next_button():
	if boton_siguiente == null:
		return
	_setup_next_button(boton_siguiente)

func _on_boton_validar_pressed():
	if _is_minigame_completed():
		_update_feedback("✓ Todas conciliadas. Puedes continuar.", AGENTS_PALETTE["correcto"])
	else:
		_update_feedback("Faltan %d facturas por conciliar." % visible_factura_ids.size(), AGENTS_PALETTE["error"])

func _on_boton_siguiente_pressed():
	var fm = get_node_or_null("/root/FacturaManager")
	for fid in all_facturas.keys():
		if not all_facturas[fid].get("conciliado", false):
			if fm != null:
				fm.registrar_skip(fid, "ConciliacionBancaria")
	var out_payload: Dictionary = {
		"success": true,
		"processed_facturas": _conciliacion_facturas_as_array(),
		"conciliaciones": conciliaciones.duplicate(true)
	}
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(out_payload.duplicate(true))
	emit_signal("minijuego_completado", out_payload)
	if debug:
		print("[Conciliacion] Minijuego completado: %d facturas conciliadas" % out_payload["processed_facturas"].size())
