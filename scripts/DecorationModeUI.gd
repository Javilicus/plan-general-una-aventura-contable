extends Control

signal mode_closed()

const CAPA_LIST: Array = ["suelo", "pared", "mobiliario", "objeto"]
const CAPA_LABELS: Dictionary = {
	"suelo": "Suelo",
	"pared": "Pared",
	"mobiliario": "Muebles",
	"objeto": "Objetos"
}
const CAPA_Z: Dictionary = {
	"suelo": 1,
	"pared": 5,
	"mobiliario": 9,
	"objeto": 10
}
const DECO_ITEM_SCENE = preload("res://scenes/DecoItem.tscn")
const COLS: int = 4
const ROWS: int = 1
const ITEMS_PER_PAGE: int = 4
const GRID_SPACING: int = 3
const NON_GRID_H: int = 84
const MIN_CARD_W: int = 36
const MIN_CARD_H: int = 36
const MAX_CARD_W: int = 90
const MAX_CARD_H: int = 85

var dm: Node = null
var gs: Node = null

static var _saved_state: Dictionary = {}

var active: bool = false
var selected_item: Dictionary = {}
var ghost_sprite: Sprite2D = null
var decoracion_container: Node = null
var mobiliario_container: Node = null
var objetos_container: Node = null
var suelo_container: Node = null
var pared_container: Node = null
var selected_capa: String = "mobiliario"

var _mouse_tracker: Node2D = null
var INTERIOR_ID: String = "oficina"

var panel: Panel
var title_hbox: HBoxContainer
var title_label: Label
var close_btn: Button
var capa_tabs: HBoxContainer
var pack_tabs: HBoxContainer
var item_grid: GridContainer
var prev_btn: Button
var next_btn: Button
var page_label: Label

var current_page: int = 0
var _current_pack_items: Array = []
var _current_pack_idx: int = 0
var _card_size: Vector2 = Vector2(50, 52)
var _pack_buttons: Array = []

func _ready() -> void:
	scale = Vector2(1, 1)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	dm = get_node_or_null("/root/DecorationManager")
	gs = get_node_or_null("/root/GameState")
	if dm == null:
		push_error("[DecorationModeUI] DecorationManager no encontrado")
		return
	mouse_filter = Control.MOUSE_FILTER_PASS
	if decoracion_container == null:
		decoracion_container = _find_decoracion_container()
	_refresh_containers()
	if not _mouse_tracker:
		_mouse_tracker = Node2D.new()
		_mouse_tracker.name = "_deco_mouse_tracker"
		var scene_root = get_tree().current_scene
		if scene_root:
			scene_root.add_child(_mouse_tracker)
	_build_ui()
	_populate_items()
	_restore_ui_state()
	get_tree().root.size_changed.connect(_recalc_grid_layout)



func _apply_layout_from_viewport() -> void:
	var vp = get_viewport().get_visible_rect().size
	if vp.x <= 0 or vp.y <= 0:
		var vw = int(ProjectSettings.get_setting("display/window/size/viewport_width", 640))
		var vh = int(ProjectSettings.get_setting("display/window/size/viewport_height", 360))
		vp = Vector2(vw, vh)
	item_grid.columns = COLS
	var avail_w = max(200.0, vp.x - 12.0)
	var avail_h = max(120.0, vp.y - float(NON_GRID_H))
	var card_w = floor((avail_w - float((COLS - 1) * GRID_SPACING)) / float(COLS))
	var card_h = floor((avail_h - float((ROWS - 1) * GRID_SPACING)) / float(ROWS))
	var w = int(clamp(card_w, MIN_CARD_W, MAX_CARD_W))
	var h = int(clamp(card_h, MIN_CARD_H, MAX_CARD_H))
	_card_size = Vector2(w, h)
	item_grid.custom_minimum_size = Vector2(
		(w * COLS) + (GRID_SPACING * (COLS - 1)),
		(h * ROWS) + (GRID_SPACING * (ROWS - 1))
	)

func _on_viewport_resized() -> void:
	_apply_layout_from_viewport()
	_render_current_page()

func _recalc_grid_layout() -> void:
	# Debounced callback for root size changes: re-render current page
	_render_current_page()

func _refresh_containers() -> void:
	if decoracion_container:
		suelo_container = decoracion_container.get_node_or_null("Suelo")
		mobiliario_container = decoracion_container.get_node_or_null("Mobiliario")
		objetos_container = decoracion_container.get_node_or_null("Objetos")
		pared_container = decoracion_container.get_node_or_null("Pared")

func _find_player() -> Node:
	var group = get_tree().get_nodes_in_group("Player")
	if group.size() > 0:
		return group[0]
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.get("player") and is_instance_valid(sm.player):
		return sm.player
	var root_scene = get_tree().current_scene
	if root_scene:
		var found = root_scene.find_child("CharacterBody2D", true, false)
		if found:
			return found
	var r = get_tree().root
	var stack = [r]
	while stack.size() > 0:
		var n = stack.pop_back()
		if n is CharacterBody2D and n.has_method("is_in_group"):
			return n
		for child in n.get_children():
			stack.append(child)
	return null

func _build_ui() -> void:
	panel = get_node_or_null("Panel") as Panel
	if panel == null:
		return
	var empty_style = StyleBoxEmpty.new()
	panel.add_theme_stylebox_override("panel", empty_style)
	var vbox = panel.get_node_or_null("VBox") as VBoxContainer
	title_hbox = vbox.get_node_or_null("TitleHBox") as HBoxContainer
	title_label = title_hbox.get_node_or_null("TitleLabel") as Label
	close_btn = title_hbox.get_node_or_null("CloseBtn") as Button
	if close_btn and not close_btn.is_connected("pressed", Callable(self, "_on_exit")):
		close_btn.pressed.connect(_on_exit)
	capa_tabs = vbox.get_node_or_null("CapaTabs") as HBoxContainer
	_add_capa_tabs()
	pack_tabs = vbox.get_node_or_null("PackTabs") as HBoxContainer
	var pagi = vbox.get_node_or_null("Pagi") as HBoxContainer
	prev_btn = pagi.get_node_or_null("PrevBtn") as Button
	if prev_btn and not prev_btn.is_connected("pressed", Callable(self, "_on_prev_page")):
		prev_btn.pressed.connect(_on_prev_page)
	page_label = pagi.get_node_or_null("PageLabel") as Label
	next_btn = pagi.get_node_or_null("NextBtn") as Button
	if next_btn and not next_btn.is_connected("pressed", Callable(self, "_on_next_page")):
		next_btn.pressed.connect(_on_next_page)
	item_grid = vbox.get_node_or_null("ItemGrid") as GridContainer
	active = true
	set_process_input(true)

func start(container: Node, interior_id: String = "oficina") -> void:
	decoracion_container = container
	INTERIOR_ID = interior_id
	_refresh_containers()
	set_process_input(true)

func stop() -> void:
	active = false
	if ghost_sprite and is_instance_valid(ghost_sprite):
		ghost_sprite.queue_free()
		ghost_sprite = null
	if _mouse_tracker and is_instance_valid(_mouse_tracker):
		_mouse_tracker.queue_free()
		_mouse_tracker = null
	selected_item = {}
	set_process_input(false)

func _add_capa_tabs() -> void:
	for capa in CAPA_LIST:
		var tab = Button.new()
		tab.text = CAPA_LABELS[capa]
		tab.toggle_mode = true
		tab.custom_minimum_size = Vector2(48, 18)
		tab.add_theme_font_size_override("font_size", 9)
		if capa == selected_capa:
			tab.button_pressed = true
			tab.disabled = true
		tab.pressed.connect(func():
			_select_capa(capa)
		)
		capa_tabs.add_child(tab)
	_set_capa_tab("mobiliario")

func _set_capa_tab(capa: String) -> void:
	for i in range(len(CAPA_LIST)):
		var tab = capa_tabs.get_child(i) as Button
		if tab:
			var pressed = (CAPA_LIST[i] == capa)
			tab.button_pressed = pressed
			tab.disabled = pressed

func _select_capa(capa: String) -> void:
	selected_capa = capa
	_set_capa_tab(capa)

var _pack_tab_index: int = 0
var _pack_tab_list: Array = []

func _populate_items() -> void:
	for child in pack_tabs.get_children():
		child.queue_free()
	for child in item_grid.get_children():
		child.queue_free()
	_pack_buttons.clear()
	_pack_tab_list = dm.get_packs_for_scene(INTERIOR_ID)
	if _pack_tab_list.size() == 0:
		push_warning("[Deco] No hay packs desbloqueados para esta escena")
		return
	_pack_tab_index = 0
	var layout_vbox = VBoxContainer.new()
	var first = true
	for cat_group in dm.get_packs_grouped_by_category():
		var show_group = false
		for p in cat_group.packs:
			if _pack_tab_list.has(p):
				show_group = true
				break
		if not show_group:
			continue
		var row_hbox = HBoxContainer.new()
		row_hbox.add_theme_constant_override("separation", 2)
		var sep = Label.new()
		sep.text = " ─ " + cat_group.category.to_upper() + " ─ "
		sep.add_theme_font_size_override("font_size", 8)
		sep.modulate = Color(0.6, 0.6, 0.6)
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_hbox.add_child(sep)
		for pack_name in cat_group.packs:
			if not _pack_tab_list.has(pack_name):
				continue
			var tab = Button.new()
			tab.text = pack_name
			tab.toggle_mode = true
			tab.custom_minimum_size = Vector2(60, 18)
			tab.add_theme_font_size_override("font_size", 9)
			_pack_buttons.append(tab)
			if first:
				tab.button_pressed = true
				tab.disabled = true
				first = false
			var idx = _pack_tab_list.find(pack_name)
			tab.pressed.connect(func():
				_pack_tab_index = idx
				_show_pack_items(idx)
			)
			row_hbox.add_child(tab)
		layout_vbox.add_child(row_hbox)
	pack_tabs.add_child(layout_vbox)
	_show_pack_items(_pack_tab_index)

func _show_pack_items(pack_idx: int) -> void:
	var target_pack = _pack_tab_list[pack_idx] if pack_idx < _pack_tab_list.size() else ""
	var btn_idx = 0
	for btn in _pack_buttons:
		var is_selected = _pack_tab_list[btn_idx] == target_pack if btn_idx < _pack_tab_list.size() else false
		btn.button_pressed = is_selected
		btn.disabled = is_selected
		btn_idx += 1
	var pack_name = _pack_tab_list[pack_idx] if pack_idx < _pack_tab_list.size() else ""
	if pack_name.is_empty():
		return
	_current_pack_items = dm.get_purchased_items_by_pack(pack_name)
	_current_pack_idx = pack_idx
	current_page = 0
	_render_current_page()

func _render_current_page() -> void:
	_apply_layout_from_viewport()
	for child in item_grid.get_children():
		child.queue_free()
	if _current_pack_items.size() == 0:
		_update_pagination()
		return
	var page_start = current_page * ITEMS_PER_PAGE
	var end = min(page_start + ITEMS_PER_PAGE, _current_pack_items.size())
	for i in range(page_start, end):
		var item = _current_pack_items[i]
		var card = VBoxContainer.new()
		card.size_flags_horizontal = 3
		card.custom_minimum_size = _card_size
		card.add_theme_constant_override("separation", 1)
		card.add_theme_constant_override("margin_left", 1)
		card.add_theme_constant_override("margin_right", 1)

		var preview = TextureRect.new()
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var tex = load(item.path)
		if tex:
			preview.texture = tex
			var preview_w = max(12.0, _card_size.x - 8.0)
			var preview_h = max(12.0, _card_size.y - 24.0)
			preview.custom_minimum_size = Vector2(preview_w, preview_h)
		else:
			preview.custom_minimum_size = Vector2(12, 12)
		card.add_child(preview)

		var name_label = Label.new()
		name_label.text = item.name
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.max_lines_visible = 1
		name_label.add_theme_font_size_override("font_size", 8)
		name_label.size_flags_horizontal = 3
		card.add_child(name_label)

		var place_btn = Button.new()
		place_btn.text = "OK"
		place_btn.size_flags_horizontal = 3
		place_btn.size_flags_vertical = 3
		place_btn.custom_minimum_size = Vector2(0, 16)
		place_btn.add_theme_font_size_override("font_size", 9)
		var item_id = item.id
		place_btn.pressed.connect(func():
			_select_item_for_placement(item_id)
		)
		card.add_child(place_btn)

		item_grid.add_child(card)
	_update_pagination()

func _total_pages() -> int:
	if _current_pack_items.size() == 0:
		return 1
	var per = max(1, ITEMS_PER_PAGE)
	return int(ceil(float(_current_pack_items.size()) / float(per)))

func _update_pagination() -> void:
	var total = _total_pages()
	if total == 0:
		page_label.text = "0/0"
		prev_btn.disabled = true
		next_btn.disabled = true
	else:
		page_label.text = str(current_page + 1) + "/" + str(total)
		prev_btn.disabled = (current_page <= 0)
		next_btn.disabled = (current_page >= total - 1)

func _on_prev_page() -> void:
	if current_page > 0:
		current_page -= 1
		_render_current_page()

func _on_next_page() -> void:
	var total = _total_pages()
	if current_page < total - 1:
		current_page += 1
		_render_current_page()

func _get_world_mouse() -> Vector2:
	var vp = get_viewport()
	if not vp:
		return Vector2.ZERO
	var cam = vp.get_camera_2d()
	if cam:
		return cam.get_global_mouse_position()
	return Vector2.ZERO

func _select_item_for_placement(item_id: String) -> void:
	if not dm.is_item_purchased(item_id):
		return
	var item = dm.get_item_data(item_id)
	if item.is_empty():
		return
	if item.path.is_empty():
		return
	selected_item = item
	if ghost_sprite and is_instance_valid(ghost_sprite):
		ghost_sprite.queue_free()
	ghost_sprite = Sprite2D.new()
	var tex = load(item.path)
	if tex:
		ghost_sprite.texture = tex
		var s = tex.get_size()
		var m = max(s.x, s.y)
		if m > 48:
			ghost_sprite.scale = Vector2.ONE * (48.0 / m)
	ghost_sprite.modulate = Color(1, 1, 1, 0.5)
	ghost_sprite.z_index = 100
	var c = _get_container_for_capa(selected_capa)
	if c and is_instance_valid(c):
		c.add_child(ghost_sprite)
	call_deferred("_set_ui_visible", false)

func _set_ui_visible(v: bool) -> void:
	if v:
		panel.modulate = Color(1, 1, 1, 1)
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		panel.modulate = Color(1, 1, 1, 0)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _get_container_for_capa(capa: String) -> Node:
	var containers = {
		"suelo": suelo_container,
		"pared": pared_container,
		"mobiliario": mobiliario_container,
		"objeto": objetos_container
	}
	var c = containers.get(capa)
	if c and is_instance_valid(c):
		return c
	if decoracion_container and is_instance_valid(decoracion_container):
		return decoracion_container
	return null

func _get_place_container() -> Node:
	return _get_container_for_capa(selected_capa)

func _to_local_in_container(pos: Vector2, container: Node) -> Vector2:
	if container and is_instance_valid(container) and container.has_method("to_local"):
		return container.to_local(pos)
	return pos

func _input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseMotion:
		if ghost_sprite and is_instance_valid(ghost_sprite):
			var world_pos = _get_world_mouse()
			var snapped_pos = _snap_to_grid(world_pos)
			var c = _get_place_container()
			ghost_sprite.position = _to_local_in_container(snapped_pos, c)

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if ghost_sprite and is_instance_valid(ghost_sprite) and not selected_item.is_empty():
				var world_pos = _get_world_mouse()
				var snapped_pos = _snap_to_grid(world_pos)
				var c = _get_place_container()
				var snapped_pos_local = _to_local_in_container(snapped_pos, c)
				if _is_position_blocked(snapped_pos, selected_capa):
					return
				dm.place_item(selected_item.id, snapped_pos_local, INTERIOR_ID, selected_capa)
				_instantiate_deco_item(selected_item.id, snapped_pos, selected_capa)
				if ghost_sprite and is_instance_valid(ghost_sprite):
					ghost_sprite.queue_free()
					ghost_sprite = null
				selected_item = {}
				_set_ui_visible(true)

		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if ghost_sprite and is_instance_valid(ghost_sprite):
				ghost_sprite.queue_free()
				ghost_sprite = null
				selected_item = {}
				_set_ui_visible(true)
			else:
				var world_pos = _get_world_mouse()
				_try_remove_item(world_pos)

	if event is InputEventKey:
		if event.keycode == KEY_ESCAPE and event.pressed:
			if ghost_sprite and is_instance_valid(ghost_sprite):
				ghost_sprite.queue_free()
				ghost_sprite = null
				selected_item = {}
				_set_ui_visible(true)
			else:
				_close()

func _is_position_blocked(pos: Vector2, capa: String) -> bool:
	if capa != "mobiliario":
		return false
	var container = mobiliario_container
	if container == null or not is_instance_valid(container):
		return false
	for child in container.get_children():
		if child is StaticBody2D and child.get_meta("bloquea", false):
			var child_world = container.to_global(child.position)
			var child_snapped_pos = _snap_to_grid(child_world)
			if child_snapped_pos == pos:
				return true
	return false

func _try_remove_item(world_pos: Vector2) -> void:
	var containers = []
	for node in [suelo_container, pared_container, mobiliario_container, objetos_container]:
		if node and is_instance_valid(node):
			containers.append(node)
	if containers.size() == 0:
		if decoracion_container and is_instance_valid(decoracion_container):
			containers.append(decoracion_container)
	var snapped_pos = _snap_to_grid(world_pos)
	for container in containers:
		for child in container.get_children():
			if child is not StaticBody2D:
				continue
			if child == ghost_sprite:
				continue
			var child_world = container.to_global(child.position)
			var child_world_snapped_pos = _snap_to_grid(child_world)
			if child_world_snapped_pos == snapped_pos:
				var item_id = child.get_meta("item_id", "")
				if item_id != "":
					dm.remove_item(item_id, child.position, INTERIOR_ID)
					child.queue_free()
				return

func _instantiate_deco_item(item_id: String, world_pos: Vector2, capa: String = "mobiliario") -> void:
	var container = _get_container_for_capa(capa)
	if container == null or not is_instance_valid(container):
		push_error("[DecorationModeUI] No container for capa: ", capa)
		return
	var item = dm.get_item_data(item_id)
	if item.is_empty():
		return
	var deco = DECO_ITEM_SCENE.instantiate()
	var tex = load(item.path)
	if tex:
		deco.get_node("Sprite2D").texture = tex
	deco.position = _to_local_in_container(world_pos, container)
	deco.set_meta("item_id", item_id)
	deco.set_meta("bloquea", item.get("bloquea", true))
	deco.z_index = CAPA_Z.get(capa, 9)
	container.add_child(deco)

func _snap_to_grid(pos: Vector2) -> Vector2:
	var grid_x = round(pos.x / 48.0) * 48.0
	var grid_y = round(pos.y / 48.0) * 48.0
	return Vector2(grid_x, grid_y)

func _find_decoracion_container() -> Node:
	var root = get_tree().current_scene
	if root == null:
		return null
	var stack: Array = [root]
	while stack.size() > 0:
		var n = stack.pop_back()
		if n.name == "Decoracion":
			return n
		for child in n.get_children():
			stack.append(child)
	return null

func _save_state() -> void:
	var scene_root = get_tree().current_scene
	if not scene_root:
		return
	_saved_state[INTERIOR_ID] = {
		"page": current_page,
		"pack_idx": _current_pack_idx,
		"capa": selected_capa,
		"scene_id": scene_root.get_instance_id()
	}

func _restore_ui_state() -> void:
	if not _saved_state.has(INTERIOR_ID):
		return
	var s = _saved_state[INTERIOR_ID]
	var scene_root = get_tree().current_scene
	if not scene_root or s.get("scene_id") != scene_root.get_instance_id():
		_saved_state.erase(INTERIOR_ID)
		return
	_current_pack_idx = s.get("pack_idx", 0)
	selected_capa = s.get("capa", "mobiliario")
	_show_pack_items(_current_pack_idx)
	current_page = s.get("page", 0)
	_set_capa_tab(selected_capa)
	_render_current_page()

func _close() -> void:
	_save_state()
	stop()
	emit_signal("mode_closed")

func _on_exit() -> void:
	_close()
