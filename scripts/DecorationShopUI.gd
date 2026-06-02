extends Control

const COLS: int = 4
const ROWS: int = 1
const ITEMS_PER_PAGE: int = 4
const GRID_SPACING: int = 4
const MIN_CARD_W: int = 36
const MIN_CARD_H: int = 36
const NON_GRID_H: int = 150
const MAX_CARD_W: int = 90
const MAX_CARD_H: int = 85

static var _saved_state: Dictionary = {}

var dm: Node = null
var gs: Node = null
var _deco_inst: Node = null
var _closing: bool = false

var current_pack_index: int = 0
var current_page: int = 0
var items_per_page: int = ITEMS_PER_PAGE
var _card_size: Vector2 = Vector2(120, 140)
var _shop_flat_list: Array = []

var panel: Panel
var header_hbox: HBoxContainer
var title_label: Label
var money_label: Label
var close_btn: Button
var tab_container: HBoxContainer
var page_label: Label
var item_grid: GridContainer
var page_hbox: HBoxContainer
var prev_btn: Button
var next_btn: Button
var exit_btn: Button
var locked_label: Label

func _ready() -> void:
	dm = get_node_or_null("/root/DecorationManager")
	gs = get_node_or_null("/root/GameState")
	if dm == null or gs == null:
		push_error("[DecorationShopUI] DecorationManager o GameState no encontrado")
		return
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gs.player_locked = true
	if gs.has_signal("money_changed"):
		gs.money_changed.connect(_on_money_changed)
	_build_ui()
	if not get_viewport().is_connected("size_changed", Callable(self, "_on_viewport_resized")):
		get_viewport().connect("size_changed", Callable(self, "_on_viewport_resized"))
	call_deferred("_apply_layout_from_viewport")
	_update_shop()
	_restore_ui_state()

func _find_player() -> Node:
	var group = get_tree().get_nodes_in_group("Player")
	if group.size() > 0:
		return group[0]
	var sm = get_node_or_null("/root/SceneManager")
	if sm and sm.get("player") and is_instance_valid(sm.player):
		return sm.player
	var root = get_tree().current_scene
	if root:
		return root.find_child("CharacterBody2D", true, false)
	return null

func _build_ui() -> void:
	panel = get_node_or_null("Panel") as Panel
	if panel == null:
		return
	var panel_vbox = panel.get_node_or_null("VBox") as VBoxContainer
	header_hbox = panel_vbox.get_node_or_null("Header") as HBoxContainer
	title_label = header_hbox.get_node_or_null("TitleLabel") as Label
	money_label = header_hbox.get_node_or_null("MoneyLabel") as Label
	close_btn = header_hbox.get_node_or_null("CloseBtn") as Button
	if close_btn and not close_btn.is_connected("pressed", Callable(self, "_on_close")):
		close_btn.pressed.connect(_on_close)
	tab_container = panel_vbox.get_node_or_null("TabContainer") as HBoxContainer
	var pagi = panel_vbox.get_node_or_null("PagiHBox") as HBoxContainer
	prev_btn = pagi.get_node_or_null("PrevBtn") as Button
	if prev_btn and not prev_btn.is_connected("pressed", Callable(self, "_on_prev_page")):
		prev_btn.pressed.connect(_on_prev_page)
	page_label = pagi.get_node_or_null("PageLabel") as Label
	next_btn = pagi.get_node_or_null("NextBtn") as Button
	if next_btn and not next_btn.is_connected("pressed", Callable(self, "_on_next_page")):
		next_btn.pressed.connect(_on_next_page)
	item_grid = panel_vbox.get_node_or_null("ItemGrid") as GridContainer
	locked_label = panel_vbox.get_node_or_null("LockedLabel") as Label


func _apply_layout_from_viewport() -> void:
	var vp = get_viewport().get_visible_rect().size
	if vp.x <= 0 or vp.y <= 0:
		var vw = int(ProjectSettings.get_setting("display/window/size/viewport_width", 640))
		var vh = int(ProjectSettings.get_setting("display/window/size/viewport_height", 360))
		vp = Vector2(vw, vh)
	item_grid.columns = COLS
	items_per_page = ITEMS_PER_PAGE
	var avail_w = max(280.0, vp.x - 40.0)
	var avail_h = max(200.0, vp.y - float(NON_GRID_H))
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
	_update_page()

func _update_shop() -> void:
	if gs != null:
		money_label.text = "€ " + str(gs.money)
	_update_tabs()
	_update_page()

func _update_tabs() -> void:
	for child in tab_container.get_children():
		child.queue_free()
	var flat_list: Array = []
	var groups = dm.get_packs_grouped_by_category()
	var layout_vbox = VBoxContainer.new()
	for cat_group in groups:
		var row_hbox = HBoxContainer.new()
		row_hbox.add_theme_constant_override("separation", 2)
		var sep = Label.new()
		sep.text = " ─ " + cat_group.category.to_upper() + " ─ "
		sep.add_theme_font_size_override("font_size", 8)
		sep.modulate = Color(0.6, 0.6, 0.6)
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_hbox.add_child(sep)
		for pack_name in cat_group.packs:
			flat_list.append(pack_name)
			var tab = Button.new()
			tab.text = pack_name
			tab.custom_minimum_size = Vector2(60, 20)
			tab.add_theme_font_size_override("font_size", 9)
			tab.toggle_mode = true
			var idx = flat_list.size() - 1
			tab.button_pressed = (idx == current_pack_index)
			if tab.button_pressed:
				tab.disabled = true
			tab.pressed.connect(func():
				current_pack_index = idx
				current_page = 0
				_update_shop()
			)
			row_hbox.add_child(tab)
		layout_vbox.add_child(row_hbox)
	tab_container.add_child(layout_vbox)
	_shop_flat_list = flat_list
	if current_pack_index >= flat_list.size():
		current_pack_index = max(0, flat_list.size() - 1)
	_update_page()

func _update_page() -> void:
	_apply_layout_from_viewport()
	for child in item_grid.get_children():
		child.queue_free()
	var unlocked = _shop_flat_list
	if unlocked.size() == 0:
		locked_label.text = "No hay packs disponibles"
		page_label.text = "0 / 0"
		return
	if current_pack_index >= unlocked.size():
		current_pack_index = 0
	var pack_name = unlocked[current_pack_index]
	var items = dm.get_available_items(pack_name)
	if items.size() == 0:
		locked_label.text = "Pack vacio"
		page_label.text = "0 / 0"
		return
	var tier = dm.get_tier_unlocked(pack_name)
	var tier_name = ""
	match tier:
		0: tier_name = "Bronce"
		1: tier_name = "Bronce + Plata"
		2: tier_name = "Bronce + Plata + Oro"
	locked_label.text = "Tier: " + tier_name
	var per = max(1, items_per_page)
	var total_pages = int(ceil(float(items.size()) / float(per)))
	if total_pages <= 0:
		total_pages = 1
	if current_page >= total_pages:
		current_page = total_pages - 1
	page_label.text = str(current_page + 1) + " / " + str(total_pages)
	var start_idx = current_page * per
	var end_idx = min(start_idx + per, items.size())
	for i in range(start_idx, end_idx):
		var item = items[i]
		_add_item_card(item)
	# fill remaining slots with spacers to keep grid aligned
	if end_idx - start_idx < per:
		for i in range(per - (end_idx - start_idx)):
			var spacer = Control.new()
			spacer.custom_minimum_size = _card_size
			item_grid.add_child(spacer)
	locked_label.text = ""

func _add_item_card(item: Dictionary) -> void:
	var card = VBoxContainer.new()
	card.custom_minimum_size = _card_size
	card.size_flags_horizontal = 3
	card.add_theme_constant_override("separation", 1)

	var preview = TextureRect.new()
	var preview_w = max(24.0, _card_size.x - 8.0)
	var preview_h = max(24.0, _card_size.y - 40.0)
	preview.custom_minimum_size = Vector2(preview_w, preview_h)
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex = load(item.path)
	if tex:
		preview.texture = tex
	card.add_child(preview)

	var name_label = Label.new()
	name_label.text = item.name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.max_lines_visible = 1
	name_label.add_theme_font_size_override("font_size", 8)
	card.add_child(name_label)

	var price_label = Label.new()
	price_label.text = str(item.price) + " €"
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price_label.add_theme_font_size_override("font_size", 8)
	card.add_child(price_label)

	var action_btn = Button.new()
	action_btn.add_theme_font_size_override("font_size", 8)
	var is_purchased = dm.is_item_purchased(item.id)
	if is_purchased:
		action_btn.text = "✓"
		action_btn.disabled = true
	else:
		action_btn.text = "COMPRAR"
		action_btn.disabled = (gs.money < item.price)
		var item_id = item.id
		action_btn.pressed.connect(func():
			_on_buy_item(item_id)
		)
	action_btn.custom_minimum_size = Vector2(0, 16)
	card.add_child(action_btn)

	item_grid.add_child(card)

func _on_money_changed(amount: int) -> void:
	money_label.text = "€ " + str(amount)
	_update_page()

func _on_buy_item(item_id: String) -> void:
	if dm.purchase_item(item_id):
		_update_page()

func _on_prev_page() -> void:
	if current_page > 0:
		current_page -= 1
		_update_page()

func _on_next_page() -> void:
	var unlocked = _shop_flat_list
	if unlocked.size() == 0:
		return
	var pack_name = unlocked[current_pack_index]
	var items = dm.get_available_items(pack_name)
	var per = max(1, items_per_page)
	var total_pages = int(ceil(float(items.size()) / float(per)))
	if current_page < total_pages - 1:
		current_page += 1
		_update_page()

func _on_open_decoration_mode() -> void:
	var deco_mode = load("res://scenes/DecorationModeUI.tscn")
	if deco_mode == null:
		push_error("[DecorationShopUI] No se pudo cargar DecorationModeUI.tscn")
		return
	_deco_inst = deco_mode.instantiate()
	_deco_inst.decoracion_container = _find_decoracion_container()
	var container_id = "main"
	if _deco_inst.decoracion_container and _deco_inst.decoracion_container.get_parent():
		container_id = _deco_inst.decoracion_container.get_parent().name
	_deco_inst.INTERIOR_ID = container_id.to_lower()
	if not _deco_inst.is_connected("mode_closed", Callable(self, "_on_decoration_closed")):
		_deco_inst.connect("mode_closed", Callable(self, "_on_decoration_closed"))
	get_tree().root.add_child(_deco_inst)
	self.visible = false

func _on_decoration_closed() -> void:
	if _deco_inst and is_instance_valid(_deco_inst):
		_deco_inst.queue_free()
		_deco_inst = null
	self.visible = true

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
	var key = scene_root.scene_file_path
	if key.is_empty():
		return
	_saved_state[key] = {
		"pack_index": current_pack_index,
		"page": current_page,
		"scene_id": scene_root.get_instance_id()
	}

func _restore_ui_state() -> void:
	var scene_root = get_tree().current_scene
	if not scene_root:
		return
	var key = scene_root.scene_file_path
	if key.is_empty() or not _saved_state.has(key):
		return
	var s = _saved_state[key]
	if s.get("scene_id") != scene_root.get_instance_id():
		_saved_state.erase(key)
		return
	current_pack_index = s.get("pack_index", 0)
	current_page = s.get("page", 0)
	_update_shop()

func _on_close() -> void:
	if _closing:
		return
	_closing = true
	_save_state()
	if gs:
		gs.player_locked = false
	var parent = get_parent()
	queue_free()
	if parent and parent.name == "ShopCanvasLayer":
		parent.queue_free()
