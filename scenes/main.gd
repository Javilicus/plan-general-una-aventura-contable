# res://scenes/main.gd
extends Node

var _noextra_indicator: CanvasLayer = null

func _ready() -> void:
	print("[Main] _ready ejecutado; no iniciando minijuegos automáticamente")
	var gs: Node = get_node_or_null("/root/GameState")
	if gs and gs.has_method("start_factura"):
		gs.set("debug", true)

	_ensure_minigames_container()
	_create_noextra_indicator()

	var factura_obj = _create_factura()
	if gs and gs.has_method("start_factura"):
		# Solo se encola la factura; no iniciar minijuegos automáticamente.
		gs.start_factura(factura_obj)

func _create_factura() -> Variant:
	var factura_script_path := "res://scripts/Factura.gd"
	if ResourceLoader.exists(factura_script_path):
		var f_res := ResourceLoader.load(factura_script_path)
		if f_res is Script:
			var factura_instance: Object = f_res.new()
			if "id" in factura_instance:
				factura_instance.id = 1
			return factura_instance

	var fallback := {}
	fallback.id = 1
	fallback.fecha = "2025-11-24"
	fallback.importe = 100.0
	return fallback

func _create_noextra_indicator() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs == null:
		return

	var layer := CanvasLayer.new()
	layer.name = "NoExtraIndicatorLayer"
	layer.layer = 99998

	var label := Label.new()
	label.name = "NoExtraLabel"
	label.text = "NO EXTRA"
	label.modulate = Color(1.0, 0.6, 0.0)
	label.anchor_left = 0.5
	label.anchor_top = 0.0
	label.offset_top = 6
	label.offset_left = -48
	label.custom_minimum_size = Vector2(96, 24)
	label.horizontal_alignment = 1
	label.vertical_alignment = 1
	label.add_theme_color_override("font_color", Color(1.0, 0.6, 0.0))
	label.add_theme_constant_override("outline_size", 1)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.visible = gs.noextra_active

	layer.add_child(label)
	add_child(layer)
	_noextra_indicator = layer

	if gs.has_signal("noextra_changed"):
		gs.connect("noextra_changed", Callable(self, "_on_noextra_changed"))

func _on_noextra_changed(active: bool) -> void:
	if _noextra_indicator != null and is_instance_valid(_noextra_indicator):
		var label = _noextra_indicator.get_node_or_null("NoExtraLabel")
		if label:
			label.visible = active

func _ensure_minigames_container() -> void:
	if not has_node("MinigamesContainer"):
		var container := Node.new()
		container.name = "MinigamesContainer"
		add_child(container)
