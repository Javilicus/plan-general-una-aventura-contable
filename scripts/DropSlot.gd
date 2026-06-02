extends Panel

signal ficha_colocada(slot_index: int, correcta: bool, data: Dictionary)

@export var texto_esperado: String = ""
@export var slot_index: int = 0
@export var multiple: bool = false

var slot_ocupado: bool = false
var _hover_accepted: bool = false

func _can_drop_data(at_position, data) -> bool:
	if not multiple and slot_ocupado:
		return false
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var tipo = data.get("type", "")
	if tipo not in ["cierre_cuenta", "cierre_ficha"]:
		return false
	_hover_accepted = true
	add_theme_stylebox_override("panel", _create_hover_highlight())
	return true

func _drop_data(at_position, data):
	_hover_accepted = false
	remove_theme_stylebox_override("panel")
	var label = str(data.get("label", ""))
	var correcta = true
	if texto_esperado != "" and label != texto_esperado:
		correcta = false
	if correcta:
		if not multiple:
			slot_ocupado = true
			add_theme_stylebox_override("panel", _create_correct_style())
		else:
			add_theme_stylebox_override("panel", _create_correct_style())
			await get_tree().create_timer(0.3).timeout
			remove_theme_stylebox_override("panel")
	else:
		add_theme_stylebox_override("panel", _create_error_style())
		await get_tree().create_timer(0.4).timeout
		remove_theme_stylebox_override("panel")
	ficha_colocada.emit(slot_index, correcta, data)

func _notification(what):
	if what == NOTIFICATION_DRAG_END:
		if _hover_accepted:
			remove_theme_stylebox_override("panel")
			_hover_accepted = false
	elif what == NOTIFICATION_MOUSE_EXIT:
		if _hover_accepted:
			remove_theme_stylebox_override("panel")
			_hover_accepted = false

func reset_slot():
	slot_ocupado = false
	remove_theme_stylebox_override("panel")

func _create_hover_highlight() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(33, 150, 243, 80)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = Color8(33, 150, 243)
	sb.set_corner_radius_all(4)
	return sb

func _create_correct_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(76, 175, 80)
	sb.set_corner_radius_all(4)
	return sb

func _create_error_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(229, 57, 53)
	sb.set_corner_radius_all(4)
	return sb
