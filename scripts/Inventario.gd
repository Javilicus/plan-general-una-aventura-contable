extends "res://scripts/MinigameBase.gd"

const PIEZA_FACTURA_DRAG = preload("res://scenes/Minijuegos/PiezaFacturaDrag.tscn")

@export var debug: bool = true


var factura_manager: Node = null
var all_facturas: Dictionary = {}
var pending_ids: Array = []
var processed_ids: Array = []

var factura_actual_id: String = ""

var _navigating_away: bool = false
var _payload_loaded: bool = false

var producto_widgets: Dictionary = {}

var lbl_factura_id: Label
var lbl_factura_concepto: Label
var lbl_factura_importes: Label
var lbl_factura_info: Label
var lbl_factura_producto: Label
var lbl_factura_cantidad: Label
var productos_container: VBoxContainer
var panel_productos_bg: Panel
var boton_validar
var boton_siguiente

var _main_margin: Control

const PRODUCTOS: Array = ["saco", "caja", "botella", "paquetes", "pale", "bobina"]

const PRODUCTO_SUBCONCEPTOS := {
	"saco": ["Saco portadocumentos plastificado", "Saco acolchado porte pagado", "Saco de custodia documental"],
	"caja": ["Caja de archivo definitivo", "Caja clasificadora carpetas colgantes", "Caja de cartón reforzado"],
	"botella": ["Botella tóner impresora multifunción", "Botella tinta impresora láser", "Botella cartucho tinta color"],
	"paquetes": ["Paquete resmas papel DIN-A4 certificado", "Paquete folios reciclados", "Paquete blocs notas contables"],
	"pale": ["Palé carpetas colgantes color", "Palé material oficina surtido", "Palé archivadores ciegos"],
	"bobina": ["Bobina papel continuo etiquetas", "Bobina papel continuo impresora", "Bobina papel térmico"]
}

func _ready():
	factura_manager = get_node_or_null("/root/FacturaManager")
	_cache_ui_nodes()
	_apply_styles()
	_find_buttons()
	_wire_buttons()
	_ensure_next_button()
	_cargar_payload_desde_gamestate()
	_apply_monogram_to_labels(self)
	_apply_button_bgs(self)
	_apply_panel_bgs(self)

func _cache_ui_nodes():
	_main_margin = get_node_or_null("MainMargin")
	if _main_margin == null:
		return

	var pf = _main_margin.get_node_or_null("PanelFactura")
	if pf != null:
		var fg = pf.get_node_or_null("FacturaGrid")
		if fg != null:
			var r1 = fg.get_node_or_null("HBoxRow1")
			if r1 != null:
				lbl_factura_id = r1.get_node_or_null("LabelFacturaId") as Label
				lbl_factura_info = r1.get_node_or_null("LabelFacturaInfo") as Label
			lbl_factura_concepto = fg.get_node_or_null("LabelFacturaConcepto") as Label
			var r2 = fg.get_node_or_null("HBoxRow2")
			if r2 != null:
				lbl_factura_importes = r2.get_node_or_null("LabelImportes") as Label
				lbl_factura_producto = r2.get_node_or_null("LabelProducto") as Label
				lbl_factura_cantidad = r2.get_node_or_null("LabelCantidad") as Label

	var pb = _main_margin.get_node_or_null("PanelProductosBG")
	if pb != null:
		var pv = pb.get_node_or_null("ProductosVBox")
		if pv != null:
			productos_container = pv.get_node_or_null("ProductosContainer") as VBoxContainer

	feedback_label = _main_margin.get_node_or_null("FeedbackLabel") as Label

	_cache_product_widgets()

func _cache_product_widgets():
	producto_widgets.clear()
	for i in range(PRODUCTOS.size()):
		var prod = PRODUCTOS[i]
		var row_path = "Row_%d" % i
		var row_bg = null
		if productos_container != null:
			row_bg = productos_container.get_node_or_null(row_path) as Panel
		if row_bg == null:
			continue
		var hbox = row_bg.get_node_or_null("HBox") as HBoxContainer
		if hbox == null:
			continue
		var w = {
			"row_bg": row_bg,
			"name_label": hbox.get_node_or_null("LabelName") as Label,
			"btn_menos": hbox.get_node_or_null("BtnMenos") ,
			"stock_label": hbox.get_node_or_null("LabelStock") as Label,
			"btn_mas": hbox.get_node_or_null("BtnMas") ,
		}
		producto_widgets[prod] = w
		if w.btn_menos != null:
			w.btn_menos.pressed.connect(_on_btn_menos.bind(prod))
		if w.btn_mas != null:
			w.btn_mas.pressed.connect(_on_btn_mas.bind(prod))

func _make_btn_bg(r: int, g: int, b: int) -> StyleBoxFlat:
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color8(r, g, b)
	sb.set_corner_radius_all(6)
	return sb

func _apply_styles():
	var style_bg = StyleBoxFlat.new()
	style_bg.bg_color = Color8(30, 30, 40)
	style_bg.set_corner_radius_all(6)

	var pf = _main_margin.get_node_or_null("PanelFactura") as Panel
	if pf != null:
		pf.add_theme_stylebox_override("panel", style_bg)

	var pb = _main_margin.get_node_or_null("PanelProductosBG") as Panel
	if pb != null:
		pb.add_theme_stylebox_override("panel", style_bg)

	if lbl_factura_id != null:
		lbl_factura_id.add_theme_color_override("font_color", Color8(255, 255, 255))
	if lbl_factura_concepto != null:
		lbl_factura_concepto.add_theme_color_override("font_color", Color8(200, 200, 200))
	if lbl_factura_importes != null:
		lbl_factura_importes.add_theme_color_override("font_color", Color8(200, 200, 200))
	if lbl_factura_info != null:
		lbl_factura_info.add_theme_color_override("font_color", Color8(180, 180, 180))
	if lbl_factura_producto != null:
		lbl_factura_producto.add_theme_color_override("font_color", Color8(255, 200, 80))
	if lbl_factura_cantidad != null:
		lbl_factura_cantidad.add_theme_color_override("font_color", Color8(80, 255, 120))
	if feedback_label != null:
		feedback_label.add_theme_color_override("font_color", Color8(180, 180, 180))

	var gh = _main_margin.get_node_or_null("PanelProductosBG/ProductosVBox/GridHeader") as Label
	if gh != null:
		gh.add_theme_color_override("font_color", Color8(100, 180, 255))

	for i in range(PRODUCTOS.size()):
		var row_path = "Row_%d" % i
		var row_bg = null
		if productos_container != null:
			row_bg = productos_container.get_node_or_null(row_path) as Panel
		if row_bg == null:
			continue
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color8(40, 40, 55) if i % 2 == 0 else Color8(35, 35, 48)
		sb.set_corner_radius_all(4)
		row_bg.add_theme_stylebox_override("panel", sb)

		var w = producto_widgets.get(PRODUCTOS[i])
		if w != null:
			if w.btn_menos != null:
				w.btn_menos.add_theme_color_override("font_color", Color8(255, 255, 255))
				w.btn_menos.add_theme_stylebox_override("normal", _make_btn_bg(200, 60, 60))
				w.btn_menos.add_theme_stylebox_override("hover", _make_btn_bg(220, 80, 80))
				w.btn_menos.add_theme_stylebox_override("pressed", _make_btn_bg(160, 40, 40))
				w.btn_menos.add_theme_stylebox_override("disabled", _make_btn_bg(60, 60, 60))
			if w.stock_label != null:
				w.stock_label.add_theme_color_override("font_color", Color8(255, 255, 255))
			if w.btn_mas != null:
				w.btn_mas.add_theme_color_override("font_color", Color8(255, 255, 255))
				w.btn_mas.add_theme_stylebox_override("normal", _make_btn_bg(60, 180, 60))
				w.btn_mas.add_theme_stylebox_override("hover", _make_btn_bg(80, 200, 80))
				w.btn_mas.add_theme_stylebox_override("pressed", _make_btn_bg(40, 140, 40))
				w.btn_mas.add_theme_stylebox_override("disabled", _make_btn_bg(60, 60, 60))


func _find_buttons():
	var cui = get_node_or_null("ContenedorUi")
	if cui != null:
		boton_validar = cui.get_node_or_null("BotonValidar") 
		boton_siguiente = cui.get_node_or_null("BotonSiguiente") 

func _wire_buttons():
	if boton_validar != null:
		boton_validar.pressed.connect(_on_boton_validar_pressed)
	if boton_siguiente != null:
		boton_siguiente.pressed.connect(_on_boton_siguiente_pressed)

func _ensure_next_button():
	if boton_siguiente != null:
		return
	boton_siguiente = PIEZA_FACTURA_DRAG.instantiate()
	boton_siguiente.name = "BotonSiguiente"
	_make_tb_label(boton_siguiente, "Lbl_SiguienteTexto")
	boton_siguiente.size_flags_horizontal = Control.SIZE_SHRINK_END
	boton_siguiente.size_flags_vertical = Control.SIZE_SHRINK_END
	var cui = get_node_or_null("ContenedorUi")
	if cui == null:
		cui = Control.new()
		cui.name = "ContenedorUi"
		add_child(cui)
	cui.add_child(boton_siguiente)
	boton_siguiente.pressed.connect(_on_boton_siguiente_pressed)
	_setup_next_button(boton_siguiente)

func _ensure_inventario_iniciado() -> void:
	if factura_manager != null and factura_manager.has_method("iniciar_inventario"):
		if not factura_manager.has_inventario_data():
			factura_manager.iniciar_inventario()

func _get_cantidad(factura: Dictionary) -> int:
	var c = factura.get("cantidad", factura.get("cantidad_factura", 0))
	if typeof(c) == TYPE_INT or typeof(c) == TYPE_FLOAT:
		return max(1, int(c))
	return 1

func _get_producto(factura: Dictionary) -> String:
	var pid = str(factura.get("producto_id", "")).strip_edges()
	if pid != "" and pid in PRODUCTOS:
		return pid
	var conc = str(factura.get("concepto", ""))
	if factura_manager != null and factura_manager.has_method("inferir_producto"):
		var inferred = factura_manager.inferir_producto(conc)
		if inferred != "" and inferred in PRODUCTOS:
			return inferred
	return "saco"

func _inferir_subconcepto(factura: Dictionary) -> String:
	var prod = _get_producto(factura)
	var opts = PRODUCTO_SUBCONCEPTOS.get(prod, ["Artículo de inventario"])
	var h = abs(str(factura.get("id", "")).hash())
	return opts[h % opts.size()]

func _cargar_payload_desde_gamestate() -> void:
	if _payload_loaded:
		return
	var gs = get_node_or_null("/root/GameState")
	if gs == null:
		return
	if gs.has_method("get_minigame_result"):
		var mr = gs.get_minigame_result()
		if typeof(mr) == TYPE_DICTIONARY and mr.has("processed_facturas") and typeof(mr["processed_facturas"]) == TYPE_ARRAY and mr["processed_facturas"].size() > 0:
			set_payload({"processed_facturas": mr["processed_facturas"], "stats": mr.get("stats", {})})
			return
	if not all_facturas.is_empty():
		return
	_no_payload_fallback()

func _no_payload_fallback() -> void:
	if debug:
		print("[Inventario] No hay facturas disponibles. Esperando payload.")
	_mostrar_panel_completado()

func set_payload(data: Dictionary) -> void:
	if _payload_loaded:
		return
	if debug:
		print("[Inventario] set_payload recibido: %d keys" % data.size())
	var incoming = data.get("processed_facturas", [])
	if typeof(incoming) != TYPE_ARRAY:
		incoming = []

	all_facturas.clear()
	pending_ids.clear()
	processed_ids.clear()
	_payload_loaded = true

	_ensure_inventario_iniciado()

	for f in incoming:
		if typeof(f) != TYPE_DICTIONARY:
			continue
		var fc: Dictionary = f.duplicate(true)
		var fid: String = str(fc.get("id", ""))
		if fid == "":
			fid = "AUTO-%d" % randi()
			fc["id"] = fid
		if not fc.has("concepto") or str(fc.get("concepto", "")).strip_edges() == "":
			fc["concepto"] = fc.get("descripcion", "servicio")
		if not fc.has("producto_id") or str(fc.get("producto_id", "")).strip_edges() == "":
			fc["producto_id"] = "saco"
		if not fc.has("cantidad") and not fc.has("cantidad_factura"):
			fc["cantidad"] = 1
		if fc.get("subconcepto", "") == "":
			fc["subconcepto"] = _inferir_subconcepto(fc)
		all_facturas[fid] = fc

	var sorted = _sort_facturas_by_fecha(all_facturas.values())
	pending_ids = []
	for f in sorted:
		pending_ids.append(f["id"])

	if debug:
		print("[Inventario] Cargadas %d facturas del pipeline" % pending_ids.size())

	_cargar_siguiente_factura()

func _sort_facturas_by_fecha(facturas: Array) -> Array:
	var copy = facturas.duplicate()
	copy.sort_custom(func(a, b):
		var fa = str(a.get("fecha", ""))
		var fb = str(b.get("fecha", ""))
		if fa == "" and fb == "":
			return false
		if fa == "":
			return false
		if fb == "":
			return true
		return fa < fb
	)
	return copy

func _cargar_siguiente_factura():
	_deshabilitar_todos_botones()

	if pending_ids.is_empty():
		_mostrar_panel_completado()
		return

	factura_actual_id = pending_ids.pop_front()
	var factura = all_facturas.get(factura_actual_id, {})
	if factura.is_empty():
		_cargar_siguiente_factura()
		return

	_mostrar_factura(factura)

func _mostrar_factura(factura: Dictionary):
	var fid = factura.get("id", "-")
	var subconcepto = factura.get("subconcepto", "")
	if subconcepto == "":
		subconcepto = _inferir_subconcepto(factura)
	var base = factura.get("base_imponible", factura.get("base", 0))
	var prov = factura.get("proveedor_cliente", factura.get("proveedor", "-"))
	var fecha = factura.get("fecha", "-")
	var producto = _get_producto(factura)
	var cantidad = _get_cantidad(factura)

	if lbl_factura_id != null:
		lbl_factura_id.text = "Factura: %s" % fid
	if lbl_factura_concepto != null:
		lbl_factura_concepto.text = "Artículo: %s" % subconcepto
	if lbl_factura_importes != null:
		lbl_factura_importes.text = "Base imponible: %.2f" % float(base)
	if lbl_factura_info != null:
		lbl_factura_info.text = "Proveedor: %s | Fecha: %s" % [prov, fecha]
	if lbl_factura_producto != null:
		lbl_factura_producto.text = "Producto: %s" % producto.capitalize()
	if lbl_factura_cantidad != null:
		lbl_factura_cantidad.text = "Cantidad a +/-: %d" % cantidad

	_actualizar_stock_display()
	_resaltar_producto(producto)
	_habilitar_botones_producto(producto)

	_update_feedback("Factura %s: pulsa + o - segun corresponda." % fid, Color8(180, 180, 180))

func _resaltar_producto(producto: String):
	for i in range(PRODUCTOS.size()):
		var prod = PRODUCTOS[i]
		var w = producto_widgets.get(prod)
		if w == null:
			continue
		if prod == producto:
			var hl = StyleBoxFlat.new()
			hl.bg_color = Color8(60, 70, 40)
			hl.set_corner_radius_all(4)
			hl.set_border_width_all(2)
			hl.border_color = Color8(80, 255, 120)
			w.row_bg.add_theme_stylebox_override("panel", hl)
			if w.name_label != null:
				w.name_label.add_theme_color_override("font_color", Color8(80, 255, 120))
		else:
			var sb = StyleBoxFlat.new()
			sb.bg_color = Color8(40, 40, 55) if i % 2 == 0 else Color8(35, 35, 48)
			sb.set_corner_radius_all(4)
			w.row_bg.add_theme_stylebox_override("panel", sb)
			if w.name_label != null:
				w.name_label.add_theme_color_override("font_color", Color8(200, 200, 200))

func _habilitar_botones_producto(producto: String):
	_deshabilitar_todos_botones()
	var w = producto_widgets.get(producto)
	if w != null:
		w.btn_menos.disabled = false
		w.btn_mas.disabled = false

func _deshabilitar_todos_botones():
	for prod in PRODUCTOS:
		var w = producto_widgets.get(prod)
		if w != null:
			w.btn_menos.disabled = true
			w.btn_mas.disabled = true

func _actualizar_stock_display():
	for prod in PRODUCTOS:
		var stock = 0
		if factura_manager != null and factura_manager.has_method("get_stock"):
			stock = factura_manager.get_stock(prod)
		var w = producto_widgets.get(prod)
		if w != null and w.stock_label != null:
			w.stock_label.text = str(stock)

func _on_btn_menos(producto: String):
	_procesar_factura(producto, "venta")

func _on_btn_mas(producto: String):
	_procesar_factura(producto, "compra")

func _procesar_factura(producto: String, tipo: String):
	if factura_actual_id == "":
		return
	if factura_manager == null:
		_update_feedback("Error: FacturaManager no disponible.", Color8(255, 60, 60))
		return

	var factura = all_facturas.get(factura_actual_id, {})
	if factura.is_empty():
		return

	var cantidad = _get_cantidad(factura)
	var producto_ok = _get_producto(factura)
	var fecha = str(factura.get("fecha", Time.get_date_string_from_system()))

	if producto != producto_ok:
		var msg = "El producto de esta factura es %s, no %s."
		_update_feedback(msg % [producto_ok.capitalize(), producto.capitalize()], Color8(255, 200, 80))
		return

	var resultado
	if tipo == "compra":
		resultado = factura_manager.aplicar_compra(producto, cantidad, fecha, factura_actual_id)
	else:
		var stock_disp = factura_manager.get_stock(producto)
		if cantidad > stock_disp:
			_update_feedback("Stock insuficiente de %s. Disponible: %d, necesitas: %d" % [producto.capitalize(), stock_disp, cantidad], Color8(255, 60, 60))
			return
		resultado = factura_manager.aplicar_venta_fifo(producto, cantidad, fecha, factura_actual_id)

	# Registrar intento — Inventario da recompensa fija de 25€ por factura procesada
	if factura_manager != null and factura_manager.has_method("registrar_intento"):
		var res_intento = factura_manager.registrar_intento(factura_actual_id, "Inventario", resultado != null and resultado.get("ok", false))
		if res_intento.get("recompensa", 0.0) > 0.0 and resultado != null and resultado.get("ok", false):
			# Forzar recompensa fija de 25€ para Inventario (no 100)
			var gs = get_node_or_null("/root/GameState")
			if gs != null and gs.has_method("award_money"):
				gs.award_money(-res_intento.recompensa + 25.0)

	if resultado != null and resultado.get("ok", false):
		var accion = "anadido" if tipo == "compra" else "retirado"
		_update_feedback("%s %d %s (%s)" % [accion.capitalize(), cantidad, producto.capitalize(), factura_actual_id], Color8(80, 255, 120))
		factura["fifo_aplicado"] = true
		factura["stock_ajustado"] = factura_manager.get_stock(producto)
		factura["valor_inventario"] = 0.0
		processed_ids.append(factura_actual_id)
		_actualizar_stock_display()
		await get_tree().create_timer(0.3).timeout
		_cargar_siguiente_factura()
	else:
		var err_msg = resultado.get("error", "desconocido") if resultado != null else "resultado nulo"
		_update_feedback("Error: %s" % err_msg, Color8(255, 60, 60))

func _is_minigame_completed() -> bool:
	return pending_ids.is_empty() and processed_ids.size() > 0

func _mostrar_panel_completado():
	_update_feedback("INVENTARIO COMPLETADO — %d facturas procesadas." % processed_ids.size(), Color8(80, 255, 120))
	_deshabilitar_todos_botones()
	if lbl_factura_producto != null:
		lbl_factura_producto.text = "Producto: COMPLETADO"
	if lbl_factura_cantidad != null:
		lbl_factura_cantidad.text = ""

func _on_boton_validar_pressed():
	if _is_minigame_completed():
		_update_feedback("Todas las facturas procesadas correctamente.", Color8(80, 255, 120))
	else:
		_update_feedback("Faltan %d facturas por procesar." % pending_ids.size(), Color8(255, 200, 80))

func _on_boton_siguiente_pressed():
	# Registrar skip para facturas no procesadas
	if factura_manager != null and factura_manager.has_method("registrar_skip"):
		for fid in pending_ids:
			factura_manager.registrar_skip(fid, "Inventario")

	var historial = []
	if factura_manager != null and factura_manager.has_method("get_historial_fifo"):
		historial = factura_manager.get_historial_fifo()
	var out_payload: Dictionary = {
		"success": _is_minigame_completed(),
		"processed_facturas": _facturas_as_array(all_facturas),
		"inventario_result": {
			"historial_fifo": historial,
			"total_lotes": historial.size()
		}
	}
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_minigame_result"):
		gs.set_minigame_result(out_payload.duplicate(true))
	emit_signal("minijuego_completado", out_payload)
	if debug:
		print("[Inventario] Minijuego completado: %d facturas procesadas" % out_payload["processed_facturas"].size())

