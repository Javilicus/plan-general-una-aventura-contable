extends TextureButton

signal dropped_on_me(source_label: String)

var drag_payload: Dictionary = {}
var _label_text: String = ""

func get_label_text() -> String:
	return _label_text

func set_label_text(t: String):
	_label_text = t
	var lbl = get_node_or_null("Lbl_Valor")
	if lbl:
		lbl.text = t

func set_drag_payload(payload: Dictionary):
	drag_payload = payload

func _get_drag_data(at_position):
	if drag_payload.is_empty():
		return null
	var preview = Label.new()
	preview.text = _label_text
	preview.add_theme_color_override("font_color", Color(1, 1, 1))
	preview.add_theme_stylebox_override("normal", _create_preview_style())
	preview.custom_minimum_size = Vector2(160, 28)
	set_drag_preview(preview)
	return drag_payload.duplicate(true)

func _can_drop_data(at_position, data) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	if data.get("type") != "nomina_bloque":
		return false
	if data.get("label") == _label_text:
		return false
	return true

func _drop_data(at_position, data):
	dropped_on_me.emit(data.get("label", ""))

func _create_preview_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(33, 150, 243, 200)
	sb.border_width_left = 1
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = Color8(25, 118, 210)
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 4
	sb.corner_radius_bottom_right = 4
	return sb
