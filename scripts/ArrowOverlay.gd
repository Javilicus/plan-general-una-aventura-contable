extends Control

var from_pos: Vector2 = Vector2.ZERO
var to_pos: Vector2 = Vector2.ZERO
var arrow_color: Color = Color8(33, 150, 243)

func set_arrow(from: Vector2, to: Vector2, color: Color = Color8(33, 150, 243)):
	arrow_color = color
	from_pos = Vector2(roundi(from.x), roundi(from.y))
	to_pos = Vector2(roundi(to.x), roundi(to.y))
	queue_redraw()

func hide_arrow():
	from_pos = Vector2.ZERO
	to_pos = Vector2.ZERO
	queue_redraw()

func _draw():
	if from_pos == Vector2.ZERO or to_pos == Vector2.ZERO:
		return
	if from_pos.distance_to(to_pos) < 2.0:
		return
	var dir = (to_pos - from_pos).normalized()
	var perp = Vector2(-dir.y, dir.x)
	var tip = to_pos
	var shaft_len = 10.0
	var barb_len = 6.0
	var barb_width = 3.0
	var p1 = tip - dir * shaft_len + perp * barb_width
	var p2 = tip - dir * shaft_len - perp * barb_width
	var notch = tip - dir * (shaft_len - barb_len)
	var p3 = notch + perp * (barb_width + 3.0)
	var p4 = notch - perp * (barb_width + 3.0)
	var shadow_offset = Vector2(1, 1)
	draw_line(from_pos + shadow_offset, to_pos + shadow_offset, Color(0, 0, 0, 0.3), 3.0, false)
	draw_colored_polygon(PackedVector2Array([tip + shadow_offset, p3 + shadow_offset, p4 + shadow_offset]), Color(0, 0, 0, 0.3))
	draw_line(from_pos, to_pos, arrow_color, 3.0, false)
	draw_colored_polygon(PackedVector2Array([tip, p1, p2]), arrow_color)
	draw_line(tip - dir * 2.0, tip, arrow_color, 2.0, false)
