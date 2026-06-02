extends TextureButton

signal classified(factura_id, column_name, button_ref)

@export var factura_id: String = ""
@export var importe: float = 0.0
@export var base: float = 0.0
@export var iva: float = 21.0
@export var tipo: String = ""
@export var concepto: String = ""
@export var naturaleza: String = "deudor"
@export var naturaleza_contable: String = "ACTIVO"
@export var is_adjustment: bool = false
@export var debug: bool = true

var dragging := false
var drag_offset := Vector2.ZERO
var drag_size := Vector2.ZERO
var ghost: Control = null
var pre_drag_modulate: Color = Color.WHITE
var _label_text: String = ""

func set_label_text(t: String):
	_label_text = t
	var lbl = get_node_or_null("Lbl_Valor")
	if lbl:
		lbl.text = t

func _exit_tree() -> void:
	_cleanup_ghost()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_start_drag(event)
		elif event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and dragging:
			_end_drag()
	elif event is InputEventMouseMotion and dragging:
		_update_drag()

func _start_drag(event: InputEvent) -> void:
	dragging = true
	pre_drag_modulate = modulate
	drag_offset = global_position - get_global_mouse_position()
	drag_size = size
	accept_event()
	modulate = Color(1, 1, 1, 0.3)
	_create_ghost()
	if debug:
		print("[ClasificacionBotones] drag start id=%s pos=%s" % [factura_id, global_position])

func _create_ghost() -> void:
	ghost = Panel.new()
	ghost.name = "_drag_ghost"
	ghost.scale = Vector2(1.0, 1.0)
	ghost.z_index = 100
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.3, 0.5, 0.9, 0.6)
	sb.border_color = Color(1, 1, 1, 0.5)
	sb.border_width_left = 1
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(4)
	ghost.add_theme_stylebox_override("panel", sb)

	var lbl = Label.new()
	lbl.text = _label_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	lbl.add_theme_font_size_override("font_size", 9)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.add_child(lbl)

	var root = get_tree().get_root()
	root.add_child(ghost)
	ghost.global_position = global_position
	ghost.set_size(drag_size)
	lbl.set_size(drag_size)

func _update_drag() -> void:
	if ghost and is_instance_valid(ghost):
		ghost.global_position = get_global_mouse_position() + drag_offset

func _end_drag() -> void:
	dragging = false
	_cleanup_ghost()

	if debug:
		print("[ClasificacionBotones] drag end id=%s pos=%s" % [factura_id, get_global_mouse_position()])

	var slot_node = _find_slot_at(get_global_mouse_position())

	if slot_node and is_instance_valid(slot_node):
		var cur_parent = get_parent()
		if cur_parent and cur_parent != slot_node and is_instance_valid(cur_parent):
			cur_parent.remove_child(self)
		if get_parent() != slot_node:
			slot_node.add_child(self)
		position = Vector2.ZERO
		set_z_index(0)
		var column_name = ""
		if slot_node.get_parent():
			column_name = str(slot_node.get_parent().name).replace("Col_", "")
		else:
			column_name = "Unknown"
		if debug:
			print("[ClasificacionBotones] placed in slot column=%s id=%s" % [column_name, factura_id])
		emit_signal("classified", factura_id, column_name, self)
	else:
		modulate = pre_drag_modulate
		if debug:
			print("[ClasificacionBotones] no slot, restored pre_drag_modulate id=%s" % factura_id)
		if debug:
			print("[ClasificacionBotones] no slot found, restored id=%s" % factura_id)

func _cleanup_ghost() -> void:
	if ghost and is_instance_valid(ghost):
		if ghost.get_parent():
			ghost.get_parent().remove_child(ghost)
		ghost.queue_free()
	ghost = null

func _find_slot_at(pos_global: Vector2) -> Node:
	var bn = _find_balance_node()
	if bn:
		var col_names = ["Col_Activo","Col_Pasivo","Col_Patrimonio","Col_Ingresos","Col_Gastos"]
		for col_name in col_names:
			var slot = bn.get_node_or_null("ContenedorUi/%s/Slot" % col_name)
			if slot and slot is Control and slot.get_global_rect().has_point(pos_global):
				if debug:
					print("[ClasificacionBotones] slot found via direct rect check: %s" % col_name)
				return slot
	var root = get_tree().get_root()
	for child in root.get_children():
		var res = _find_slot_under_point(child, pos_global)
		if res:
			if debug:
				print("[ClasificacionBotones] slot found via recursive search: %s" % res.get_parent().name)
			return res
	return null

func _find_balance_node() -> Node:
	var root = get_tree().get_root()
	var ml = root.get_node_or_null("MinigameLayer")
	var search_roots = []
	if ml:
		search_roots.append(ml)
	search_roots.append(root)
	for sr in search_roots:
		for c in sr.get_children():
			if c != null and c.name == "Balance":
				return c
	return null

func _find_slot_under_point(node: Node, point: Vector2) -> Node:
	if node is Control:
		var ctrl = node as Control
		if ctrl.visible and ctrl.get_global_rect().has_point(point):
			if ctrl.name == "Slot" and ctrl.get_parent() and ctrl.get_parent().name.begins_with("Col_"):
				return ctrl
			for child in ctrl.get_children():
				var result = _find_slot_under_point(child, point)
				if result:
					return result
	else:
		for child in node.get_children():
			var result = _find_slot_under_point(child, point)
			if result:
				return result
	return null

func _get_importe() -> float:
	return float(importe)
