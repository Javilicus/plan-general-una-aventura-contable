extends Control

signal minijuego_completado(payload: Dictionary)

var feedback_label: Label = null

@export var label_bg_texture: Texture2D = null  # fallback si no se usan los 3 tiles
@export var label_bg_left: Texture2D = null
@export var label_bg_center: Texture2D = null
@export var label_bg_right: Texture2D = null

var _combined_strip: Texture2D = null

# ─── TextureButton backgrounds ───────────────────────────────
@export var tex_btn_bg_normal: Texture2D = null
@export var tex_btn_bg_normal_left: Texture2D = null
@export var tex_btn_bg_normal_center: Texture2D = null
@export var tex_btn_bg_normal_right: Texture2D = null

@export var tex_btn_bg_hover: Texture2D = null
@export var tex_btn_bg_hover_left: Texture2D = null
@export var tex_btn_bg_hover_center: Texture2D = null
@export var tex_btn_bg_hover_right: Texture2D = null

@export var tex_btn_bg_pressed: Texture2D = null
@export var tex_btn_bg_pressed_left: Texture2D = null
@export var tex_btn_bg_pressed_center: Texture2D = null
@export var tex_btn_bg_pressed_right: Texture2D = null

var _tex_btn_strip_cache: Dictionary = {}

var _tex_btn_npr_signal_connected: Dictionary = {}

# ─── Button backgrounds (regular Button) ─────────────────────
@export var btn_bg_normal: Texture2D = null
@export var btn_bg_normal_left: Texture2D = null
@export var btn_bg_normal_center: Texture2D = null
@export var btn_bg_normal_right: Texture2D = null

@export var btn_bg_hover: Texture2D = null
@export var btn_bg_hover_left: Texture2D = null
@export var btn_bg_hover_center: Texture2D = null
@export var btn_bg_hover_right: Texture2D = null

@export var btn_bg_pressed: Texture2D = null
@export var btn_bg_pressed_left: Texture2D = null
@export var btn_bg_pressed_center: Texture2D = null
@export var btn_bg_pressed_right: Texture2D = null

var _btn_std_strip_cache: Dictionary = {}

# ─── Panel backgrounds ────────────────────────────────────────
@export var panel_bg_texture: Texture2D = null  # fallback tile único
@export var panel_bg_left: Texture2D = null
@export var panel_bg_center: Texture2D = null
@export var panel_bg_right: Texture2D = null

var _panel_combined_strip: Texture2D = null

const AGENTS_PALETTE = {
	"correcto": Color8(76,175,80),
	"error": Color8(229,57,53),
	"azul": Color8(33,150,243),
	"neutro": Color8(189,189,189),
	"naranja": Color8(251,140,0),
	"verde_claro": Color8(139,195,74)
}

# ─── Fuentes pixel ──────────────────────────────────────────
const FONT_MONOGRAM_PATH := "res://Resources/Fonts/monogram-extended-italic.ttf"
const FONT_PRESS_START_PATH := "res://Resources/Fonts/PressStart2P.ttf"

var _font_monogram: Font = null
var _font_press_start: Font = null

func _get_font(which: String) -> Font:
	if which == "monogram":
		if _font_monogram == null and ResourceLoader.exists(FONT_MONOGRAM_PATH):
			_font_monogram = load(FONT_MONOGRAM_PATH)
		return _font_monogram
	elif which == "press_start":
		if _font_press_start == null and ResourceLoader.exists(FONT_PRESS_START_PATH):
			_font_press_start = load(FONT_PRESS_START_PATH)
		return _font_press_start
	return null

func _apply_pixel_font(target: Control, which: String = "monogram", size: int = 14) -> void:
	var f := _get_font(which)
	if f:
		target.add_theme_font_override("font", f)
		target.add_theme_font_size_override("font_size", size)

func _apply_title_font(target: Control, size: int = 12) -> void:
	_apply_pixel_font(target, "press_start", size)

func _create_blue_stylebox(darken: float = 0.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	var base_color := Color8(33, 150, 243)
	sb.bg_color = Color(base_color.r - darken, base_color.g - darken, base_color.b - darken)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = Color8(25, 118, 210)
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 4
	sb.corner_radius_bottom_right = 4
	return sb

func _setup_next_button(btn) -> void:
	if btn == null:
		return
	btn.visible = true
	btn.disabled = false
	btn.custom_minimum_size = Vector2(140, 45)
	if btn is TextureButton:
		var label = btn.get_node_or_null("Lbl_SiguienteTexto")
		if not label:
			label = Label.new()
			label.name = "Lbl_SiguienteTexto"
			label.anchor_left = 0.0
			label.anchor_top = 0.0
			label.anchor_right = 1.0
			label.anchor_bottom = 1.0
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			btn.add_child(label)
		label.text = "Siguiente →"
		_apply_pixel_font(label, "monogram", 20)
	else:
		btn.text = "Siguiente →"
		btn.add_theme_color_override("font_color", Color(1, 1, 1))
		btn.add_theme_stylebox_override("normal", _create_blue_stylebox())
		btn.add_theme_stylebox_override("hover", _create_blue_stylebox(0.1))
		btn.add_theme_stylebox_override("pressed", _create_blue_stylebox(0.2))

func _make_tb_label(tb: TextureButton, name: String = "Lbl_Valor") -> Label:
	var lbl = tb.get_node_or_null(name) as Label
	if not lbl:
		lbl = Label.new()
		lbl.name = name
		lbl.anchor_left = 0.0
		lbl.anchor_top = 0.0
		lbl.anchor_right = 1.0
		lbl.anchor_bottom = 1.0
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tb.add_child(lbl)
	_apply_pixel_font(lbl, "monogram", 10)
	return lbl

func _apply_monogram_to_labels(parent: Node, size: int = 10) -> void:
	var f := _get_font("monogram")
	if not f:
		return
	for child in parent.get_children():
		if child is Label and child.name not in ["Lbl_Valor", "Lbl_SiguienteTexto"]:
			child.add_theme_font_override("font", f)
			child.add_theme_font_size_override("font_size", size)
			_add_label_bg(child)
		elif child is RichTextLabel:
			child.add_theme_font_override("normal_font", f)
			child.add_theme_font_size_override("normal_font_size", size)
		_apply_monogram_to_labels(child, size)

func _add_label_bg(label: Label) -> void:
	var sb := StyleBoxTexture.new()

	var strip := _get_combined_strip()
	if strip != null:
		sb.texture = strip
		sb.texture_margin_left = maxi(label_bg_left.get_width() / 3, 1)
		sb.texture_margin_right = maxi(label_bg_right.get_width() / 3, 1)
	elif label_bg_texture != null:
		sb.texture = label_bg_texture
		sb.texture_margin_left = 4
		sb.texture_margin_top = 4
		sb.texture_margin_right = 4
		sb.texture_margin_bottom = 4
	else:
		return

	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.set_content_margin(SIDE_LEFT, 4)
	sb.set_content_margin(SIDE_TOP, 4)
	sb.set_content_margin(SIDE_RIGHT, 4)
	sb.set_content_margin(SIDE_BOTTOM, 4)
	label.add_theme_stylebox_override("normal", sb)

func _get_combined_strip() -> Texture2D:
	if _combined_strip != null:
		return _combined_strip
	if not label_bg_left or not label_bg_center or not label_bg_right:
		return null

	var lw := maxi(label_bg_left.get_width(), 1)
	var cw := maxi(label_bg_center.get_width(), 1)
	var rw := maxi(label_bg_right.get_width(), 1)
	var h := maxi(maxi(label_bg_left.get_height(), label_bg_center.get_height()), label_bg_right.get_height())

	var img := Image.create(lw + cw + rw, h, false, Image.FORMAT_RGBA8)

	var left_img := label_bg_left.get_image()
	var center_img := label_bg_center.get_image()
	var right_img := label_bg_right.get_image()
	left_img.convert(Image.FORMAT_RGBA8)
	center_img.convert(Image.FORMAT_RGBA8)
	right_img.convert(Image.FORMAT_RGBA8)

	img.blit_rect(left_img, Rect2i(0, 0, lw, label_bg_left.get_height()), Vector2i(0, 0))
	img.blit_rect(center_img, Rect2i(0, 0, cw, label_bg_center.get_height()), Vector2i(lw, 0))
	img.blit_rect(right_img, Rect2i(0, 0, rw, label_bg_right.get_height()), Vector2i(lw + cw, 0))

	# Scale down by 3x (nearest-neighbor) so the tile size matches the ÷3 label sizes at 1.0 scale
	var sw := maxi(lw + cw + rw, 3)
	var sh := maxi(h, 3)
	img.resize(sw / 3, sh / 3, Image.INTERPOLATE_NEAREST)

	_combined_strip = ImageTexture.create_from_image(img)
	return _combined_strip

func _get_tex_btn_strip(state: String) -> Texture2D:
	if _tex_btn_strip_cache.has(state):
		return _tex_btn_strip_cache[state]

	var left: Texture2D
	var center: Texture2D
	var right: Texture2D
	match state:
		"normal":
			left = tex_btn_bg_normal_left
			center = tex_btn_bg_normal_center
			right = tex_btn_bg_normal_right
		"hover":
			left = tex_btn_bg_hover_left
			center = tex_btn_bg_hover_center
			right = tex_btn_bg_hover_right
		"pressed":
			left = tex_btn_bg_pressed_left
			center = tex_btn_bg_pressed_center
			right = tex_btn_bg_pressed_right
		_:
			return null

	if not left or not center or not right:
		return null

	var lw := maxi(left.get_width(), 1)
	var cw := maxi(center.get_width(), 1)
	var rw := maxi(right.get_width(), 1)
	var h := maxi(maxi(left.get_height(), center.get_height()), right.get_height())

	var img := Image.create(lw + cw + rw, h, false, Image.FORMAT_RGBA8)

	var left_img := left.get_image()
	var center_img := center.get_image()
	var right_img := right.get_image()
	left_img.convert(Image.FORMAT_RGBA8)
	center_img.convert(Image.FORMAT_RGBA8)
	right_img.convert(Image.FORMAT_RGBA8)

	img.blit_rect(left_img, Rect2i(0, 0, lw, left.get_height()), Vector2i(0, 0))
	img.blit_rect(center_img, Rect2i(0, 0, cw, center.get_height()), Vector2i(lw, 0))
	img.blit_rect(right_img, Rect2i(0, 0, rw, right.get_height()), Vector2i(lw + cw, 0))

	var sw := maxi(lw + cw + rw, 3)
	var sh := maxi(h, 3)
	img.resize(sw / 3, sh / 3, Image.INTERPOLATE_NEAREST)

	var tex := ImageTexture.create_from_image(img)
	_tex_btn_strip_cache[state] = tex
	return tex

func _get_btn_std_strip(state: String) -> Texture2D:
	if _btn_std_strip_cache.has(state):
		return _btn_std_strip_cache[state]

	var left: Texture2D
	var center: Texture2D
	var right: Texture2D
	match state:
		"normal":
			left = btn_bg_normal_left
			center = btn_bg_normal_center
			right = btn_bg_normal_right
		"hover":
			left = btn_bg_hover_left
			center = btn_bg_hover_center
			right = btn_bg_hover_right
		"pressed":
			left = btn_bg_pressed_left
			center = btn_bg_pressed_center
			right = btn_bg_pressed_right
		_:
			return null

	if not left or not center or not right:
		return null

	var lw := maxi(left.get_width(), 1)
	var cw := maxi(center.get_width(), 1)
	var rw := maxi(right.get_width(), 1)
	var h := maxi(maxi(left.get_height(), center.get_height()), right.get_height())

	var img := Image.create(lw + cw + rw, h, false, Image.FORMAT_RGBA8)

	var left_img := left.get_image()
	var center_img := center.get_image()
	var right_img := right.get_image()
	left_img.convert(Image.FORMAT_RGBA8)
	center_img.convert(Image.FORMAT_RGBA8)
	right_img.convert(Image.FORMAT_RGBA8)

	img.blit_rect(left_img, Rect2i(0, 0, lw, left.get_height()), Vector2i(0, 0))
	img.blit_rect(center_img, Rect2i(0, 0, cw, center.get_height()), Vector2i(lw, 0))
	img.blit_rect(right_img, Rect2i(0, 0, rw, right.get_height()), Vector2i(lw + cw, 0))

	var sw := maxi(lw + cw + rw, 3)
	var sh := maxi(h, 3)
	img.resize(sw / 3, sh / 3, Image.INTERPOLATE_NEAREST)

	var tex := ImageTexture.create_from_image(img)
	_btn_std_strip_cache[state] = tex
	return tex

func _add_tex_btn_sb(btn: TextureButton, state: String, single: Texture2D, left: Texture2D, right: Texture2D) -> void:
	var strip := _get_tex_btn_strip(state)
	if strip != null:
		_add_npr_to_tex_btn(btn, state, strip, left, right)
	elif single != null:
		btn.set("texture_" + state, single)


func _add_npr_to_tex_btn(btn: TextureButton, state: String, strip: Texture2D, left: Texture2D, right: Texture2D) -> void:
	var npr_name := "_NPR_" + state
	if btn.get_node_or_null(npr_name) != null:
		return

	var npr := NinePatchRect.new()
	npr.name = npr_name
	npr.texture = strip
	npr.patch_margin_left = maxi(left.get_width() / 3, 1)
	npr.patch_margin_right = maxi(right.get_width() / 3, 1)
	npr.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	npr.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_STRETCH
	npr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	npr.anchor_left = 0.0
	npr.anchor_top = 0.0
	npr.anchor_right = 1.0
	npr.anchor_bottom = 1.0
	npr.visible = (state == "normal")

	btn.add_child(npr)
	btn.move_child(npr, 0)
	_ensure_npr_signals(btn)


func _ensure_npr_signals(btn: TextureButton) -> void:
	var id := btn.get_instance_id()
	if _tex_btn_npr_signal_connected.has(id):
		return
	_tex_btn_npr_signal_connected[id] = true

	btn.connect("mouse_entered", Callable(self, "_on_tex_btn_mouse_entered").bind(btn))
	btn.connect("mouse_exited", Callable(self, "_on_tex_btn_mouse_exited").bind(btn))
	btn.connect("button_down", Callable(self, "_on_tex_btn_button_down").bind(btn))
	btn.connect("button_up", Callable(self, "_on_tex_btn_button_up").bind(btn))


func _set_npr_visible(btn: TextureButton, state: String, visible: bool) -> void:
	var npr := btn.get_node_or_null("_NPR_" + state) as NinePatchRect
	if npr:
		npr.visible = visible


func _on_tex_btn_mouse_entered(btn: TextureButton) -> void:
	var has_hover := btn.get_node_or_null("_NPR_hover") != null
	_set_npr_visible(btn, "normal", not has_hover)
	_set_npr_visible(btn, "hover", has_hover)
	_set_npr_visible(btn, "pressed", false)


func _on_tex_btn_mouse_exited(btn: TextureButton) -> void:
	_set_npr_visible(btn, "normal", true)
	_set_npr_visible(btn, "hover", false)
	_set_npr_visible(btn, "pressed", false)


func _on_tex_btn_button_down(btn: TextureButton) -> void:
	var has_pressed := btn.get_node_or_null("_NPR_pressed") != null
	_set_npr_visible(btn, "normal", not has_pressed)
	_set_npr_visible(btn, "hover", false)
	_set_npr_visible(btn, "pressed", has_pressed)


func _on_tex_btn_button_up(btn: TextureButton) -> void:
	_set_npr_visible(btn, "pressed", false)
	var has_hover := btn.get_node_or_null("_NPR_hover") != null
	if has_hover:
		var mouse_pos := btn.get_global_mouse_position()
		var btn_rect := Rect2(btn.global_position, btn.size)
		var is_over := btn_rect.has_point(mouse_pos)
		_set_npr_visible(btn, "hover", is_over)
		_set_npr_visible(btn, "normal", not is_over)
	else:
		_set_npr_visible(btn, "normal", true)


func _add_txr_btn_bg(btn: TextureButton) -> void:
	if btn.texture_normal != null:
		return
	var parent := btn.get_parent()
	if parent is Container:
		if not (btn.size_flags_vertical & Control.SIZE_FILL):
			btn.size_flags_vertical |= Control.SIZE_FILL
		if parent.size.y > 0 and btn.custom_minimum_size.y < parent.size.y:
			btn.custom_minimum_size.y = parent.size.y
		parent.queue_sort()
	_add_tex_btn_sb(btn, "normal", tex_btn_bg_normal, tex_btn_bg_normal_left, tex_btn_bg_normal_right)
	_add_tex_btn_sb(btn, "hover", tex_btn_bg_hover, tex_btn_bg_hover_left, tex_btn_bg_hover_right)
	_add_tex_btn_sb(btn, "pressed", tex_btn_bg_pressed, tex_btn_bg_pressed_left, tex_btn_bg_pressed_right)

func _add_btn_std_sb(btn: Button, state: String, single: Texture2D, left: Texture2D, right: Texture2D) -> void:
	var strip := _get_btn_std_strip(state)
	if strip != null:
		var sb := StyleBoxTexture.new()
		sb.texture = strip
		sb.texture_margin_left = maxi(left.get_width() / 3, 1)
		sb.texture_margin_right = maxi(right.get_width() / 3, 1)
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		sb.set_content_margin(SIDE_LEFT, 4)
		sb.set_content_margin(SIDE_TOP, 4)
		sb.set_content_margin(SIDE_RIGHT, 4)
		sb.set_content_margin(SIDE_BOTTOM, 4)
		btn.add_theme_stylebox_override(state, sb)
	elif single != null:
		var sb := StyleBoxTexture.new()
		sb.texture = single
		sb.texture_margin_left = 4
		sb.texture_margin_top = 4
		sb.texture_margin_right = 4
		sb.texture_margin_bottom = 4
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		btn.add_theme_stylebox_override(state, sb)

func _add_btn_std_bg(btn: Button) -> void:
	_add_btn_std_sb(btn, "normal", btn_bg_normal, btn_bg_normal_left, btn_bg_normal_right)
	_add_btn_std_sb(btn, "hover", btn_bg_hover, btn_bg_hover_left, btn_bg_hover_right)
	_add_btn_std_sb(btn, "pressed", btn_bg_pressed, btn_bg_pressed_left, btn_bg_pressed_right)

func _apply_button_bgs(parent: Node) -> void:
	for child in parent.get_children():
		if child is TextureButton:
			_add_txr_btn_bg(child)
		elif child is Button:
			_add_btn_std_bg(child)
		_apply_button_bgs(child)

func _get_panel_combined_strip() -> Texture2D:
	if _panel_combined_strip != null:
		return _panel_combined_strip
	if not panel_bg_left or not panel_bg_center or not panel_bg_right:
		return null

	var lw := maxi(panel_bg_left.get_width(), 1)
	var cw := maxi(panel_bg_center.get_width(), 1)
	var rw := maxi(panel_bg_right.get_width(), 1)
	var h := maxi(maxi(panel_bg_left.get_height(), panel_bg_center.get_height()), panel_bg_right.get_height())

	var img := Image.create(lw + cw + rw, h, false, Image.FORMAT_RGBA8)

	var left_img := panel_bg_left.get_image()
	var center_img := panel_bg_center.get_image()
	var right_img := panel_bg_right.get_image()
	left_img.convert(Image.FORMAT_RGBA8)
	center_img.convert(Image.FORMAT_RGBA8)
	right_img.convert(Image.FORMAT_RGBA8)

	img.blit_rect(left_img, Rect2i(0, 0, lw, panel_bg_left.get_height()), Vector2i(0, 0))
	img.blit_rect(center_img, Rect2i(0, 0, cw, panel_bg_center.get_height()), Vector2i(lw, 0))
	img.blit_rect(right_img, Rect2i(0, 0, rw, panel_bg_right.get_height()), Vector2i(lw + cw, 0))

	var sw := maxi(lw + cw + rw, 3)
	var sh := maxi(h, 3)
	img.resize(sw / 3, sh / 3, Image.INTERPOLATE_NEAREST)

	_panel_combined_strip = ImageTexture.create_from_image(img)
	return _panel_combined_strip

func _add_panel_bg(panel: Panel) -> void:
	var sb := StyleBoxTexture.new()
	var strip := _get_panel_combined_strip()
	if strip != null:
		sb.texture = strip
		sb.texture_margin_left = maxi(panel_bg_left.get_width() / 3, 1)
		sb.texture_margin_right = maxi(panel_bg_right.get_width() / 3, 1)
	elif panel_bg_texture != null:
		sb.texture = panel_bg_texture
		sb.texture_margin_left = 4
		sb.texture_margin_top = 4
		sb.texture_margin_right = 4
		sb.texture_margin_bottom = 4
	else:
		return

	if strip != null:
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	else:
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.set_content_margin(SIDE_LEFT, 4)
	sb.set_content_margin(SIDE_TOP, 4)
	sb.set_content_margin(SIDE_RIGHT, 4)
	sb.set_content_margin(SIDE_BOTTOM, 4)
	panel.add_theme_stylebox_override("panel", sb)

func _apply_panel_bgs(parent: Node) -> void:
	for child in parent.get_children():
		if child is Panel:
			_add_panel_bg(child)
		_apply_panel_bgs(child)

func _update_feedback(msg: String, color: Color) -> void:
	if feedback_label != null:
		feedback_label.text = msg
		feedback_label.modulate = color

func _draw():
	if size.x > 0 and size.y > 0:
		draw_rect(Rect2(Vector2(), size), Color8(30, 30, 40))

func _facturas_as_array(all_facturas: Dictionary) -> Array:
	var arr: Array = []
	for fid in all_facturas.keys():
		var f = all_facturas[fid]
		if typeof(f) == TYPE_DICTIONARY:
			arr.append(f.duplicate(true))
	return arr
