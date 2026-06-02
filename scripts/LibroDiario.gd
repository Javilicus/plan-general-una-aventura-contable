extends Node

const LIBRO_DIARIO = preload("res://scenes/UI/LibroDiario.tscn")
const CARD_LIBRO = preload("res://scenes/UI/CardLibroDiario.tscn")

static func show() -> void:
	var root = Engine.get_main_loop().get_root()
	if root.get_node_or_null("LibroDiarioLayer") != null:
		return

	var fm = root.get_node_or_null("/root/FacturaManager")
	if fm == null:
		return

	var all_f: Array = fm.get_all_facturas_as_array()
	var h_mj: Dictionary = fm.get_all_historial_mj()

	var layer = LIBRO_DIARIO.instantiate()
	layer.name = "LibroDiarioLayer"

	var bg = layer.get_node("Bg") as ColorRect
	bg.gui_input.connect(_close_layer.bind(layer))

	var panel = layer.get_node("Panel") as Panel
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(30, 30, 45, 240)
	sb.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", sb)

	var total_label = layer.get_node("Panel/TotalLabel") as Label
	total_label.text = "Total facturas: %d  |  Pipeline: %d en tránsito" % [all_f.size(), fm.get_pipeline_total()]

	var vbox = layer.get_node("Panel/Scroll/VBox") as VBoxContainer

	all_f.sort_custom(func(a, b): return str(a.get("fecha", "")) < str(b.get("fecha", "")))

	for f in all_f:
		var fid = str(f.get("id", "—"))
		var concepto = str(f.get("concepto", "—"))
		var proveedor = str(f.get("proveedor", "—"))
		var fecha = str(f.get("fecha", "—"))
		var base = f.get("base", 0.0)
		var tipo = str(f.get("tipo", "—"))
		var nc = str(f.get("naturaleza_contable", "—"))
		var cuenta = f.get("cuenta_pgc", "—")
		var iva = str(f.get("tipo_operacion", "—")) + " / " + str(f.get("tratamiento_iva", "—"))
		var conciliado = f.get("conciliado", false)
		var fifo = f.get("fifo_aplicado", false)

		var card = CARD_LIBRO.instantiate()
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color8(50, 50, 70, 180)
		csb.set_corner_radius_all(4)
		card.add_theme_stylebox_override("panel", csb)

		var id_label = card.get_node("Row/Left/IdLabel") as Label
		id_label.text = "[b]%s[/b] — %s" % [fid, concepto]

		var info = card.get_node("Row/Left/InfoLabel") as Label
		info.text = "%s  |  %s  |  Base: €%.2f  |  Tipo: %s  |  NC: %s" % [fecha, proveedor, base, tipo, nc]
		info.modulate = Color8(180, 180, 200)

		var cta_label = card.get_node("Row/Left/CtaLabel") as Label
		if cuenta != "—":
			cta_label.text = "Cuenta PGC: %s  |  IVA: %s  |  Conciliado: %s  |  FIFO: %s" % [cuenta, iva, "✓" if conciliado else "✗", "✓" if fifo else "✗"]
			cta_label.modulate = Color8(160, 160, 180)
		else:
			cta_label.visible = false

		var mj_label = card.get_node("Row/Left/MjLine") as Label
		var h: Dictionary = h_mj.get(fid, {})
		if h.size() > 0:
			var mjs: Dictionary = h.get("minijuegos", {})
			var parts: Array = []
			for mj_name in mjs:
				var m: Dictionary = mjs[mj_name]
				var s: String = "✓" if m.get("estado", "") == "completado" else "✗"
				parts.append("%s:%s(I:%d)" % [mj_name, s, m.get("intentos", 0)])
			var recomp: float = h.get("recompensa_total", 0.0)
			var errors: int = h.get("errores_totales", 0)
			mj_label.text = "Historial: " + " | ".join(parts) + "  |  Recompensa: €%.2f  |  Errores: %d" % [recomp, errors]
			mj_label.modulate = Color8(200, 230, 150)
		else:
			mj_label.visible = false

		var nom_label = card.get_node("Row/Left/NomLabel") as Label
		if f.get("_nomina", false):
			nom_label.text = "NÓMINA: Salario: €%.2f  |  Cotiz: €%.2f  |  IRPF: €%.2f  |  Líquido: €%.2f" % [
				f.get("salario_base", 0), f.get("cotizaciones", 0), f.get("irpf", 0), f.get("liquido_empleado", 0)
			]
			nom_label.modulate = Color8(180, 200, 255)
		else:
			nom_label.visible = false

		var pip_label = card.get_node("Row/Left/PipLabel") as Label
		var pipeline_pos := ""
		var stage_names := ["por_validar", "validados", "clasificados", "con_cuentas", "con_iva",
						   "conciliados", "inventariados", "con_impuestos", "con_nominas", "para_cierre", "auditados"]
		var stage_labels := ["MJ1:Recepcion", "MJ2:Balance", "MJ3:CuentasCont", "MJ4:ClasifIVA",
						   "MJ5:ConcBanc", "MJ6:Inventario", "MJ7:Impuestos", "MJ8: Nominas",
						   "MJ9:CierreCont", "MJ10:Auditoria", "Completado"]
		for si in range(stage_names.size()):
			var stage_arr = fm.get_stage(stage_names[si])
			for sf in stage_arr:
				if (typeof(sf) == TYPE_DICTIONARY and str(sf.get("id", "")) == fid) or \
				   (typeof(sf) == TYPE_STRING and sf == fid):
					pipeline_pos = stage_labels[si]
					break
			if pipeline_pos != "":
				break
		if pipeline_pos == "":
			if cuenta != "—" or conciliado or fifo:
				pipeline_pos = "Completado (archivado)"
			else:
				pipeline_pos = "Sin asignar"
		pip_label.text = "Pipeline: %s" % pipeline_pos
		pip_label.modulate = Color8(255, 200, 100)

		vbox.add_child(card)

	var close_btn = layer.get_node("Panel/CloseBtn") as Button
	close_btn.pressed.connect(layer.queue_free)

	var catcher = layer.get_node("InputCatcher") as Node
	var input_catcher = _InputCatcher.new()
	input_catcher.name = "InputCatcher"
	layer.add_child(input_catcher)
	input_catcher.connect_to_close(layer)
	catcher.queue_free()

	root.add_child(layer)

static func _close_layer(ev: InputEvent, layer: Node) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		layer.queue_free()

class _InputCatcher extends Node:
	var _close_target: Node = null
	func connect_to_close(target: Node) -> void:
		_close_target = target
		set_process_input(true)
	func _input(event: InputEvent) -> void:
		if event is InputEventKey and event.pressed:
			if event.keycode == KEY_ESCAPE:
				_close_target.queue_free()
				get_viewport().set_input_as_handled()
