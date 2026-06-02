extends TextureButton

var drop_idx: int = -1
var drop_type: String = "movimiento"
var _hover_accepted: bool = false

signal dropped_on_me(idx: int, data: Dictionary)

func set_drop_index(idx: int):
	drop_idx = idx

func _can_drop_data(at_position, data) -> bool:
	if typeof(data) == TYPE_DICTIONARY and data.get("type") == "factura":
		_hover_accepted = true
		add_theme_stylebox_override("normal", _create_drop_highlight())
		return true
	_hover_accepted = false
	return false

func _drop_data(at_position, data):
	_hover_accepted = false
	_clear_drop_highlight()
	dropped_on_me.emit(drop_idx, data)

func _notification(what):
	if what == NOTIFICATION_DRAG_END:
		if not _hover_accepted:
			_clear_drop_highlight()

func _clear_drop_highlight():
	remove_theme_stylebox_override("normal")

func _create_drop_highlight() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(76, 175, 80, 180)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = Color8(76, 175, 80)
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 4
	sb.corner_radius_bottom_right = 4
	return sb
