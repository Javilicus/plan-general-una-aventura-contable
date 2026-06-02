extends Node2D

@export var shape_size: Vector2 = Vector2(128, 128)
var area = null
var coll_shape = null
var interact_label = null

func _find_child_by_type_recursive(node: Node, type_name: String) -> Node:
	for c in node.get_children():
		if c == null:
			continue
		if c.get_class() == type_name:
			return c
		if c is Node:
			var r = _find_child_by_type_recursive(c, type_name)
			if r != null:
				return r
	return null

func _find_child_label(node: Node) -> Label:
	for c in node.get_children():
		if c == null:
			continue
		if c is Label:
			if c.name == "InteractLabel":
				return c
			# fallback first Label
			return c
		if c is Node:
			var r = _find_child_label(c)
			if r != null:
				return r
	return null

func _ready() -> void:
	# Locate Area2D: handle case where this script is attached to an Area2D node
	if self.get_class() == "Area2D":
		area = self
	else:
		var possible_area = get_node_or_null("Area2D")
		if possible_area != null:
			area = possible_area
		else:
			area = _find_child_by_type_recursive(self, "Area2D")

	# Locate CollisionShape2D under found area or under this node
	if area != null:
		coll_shape = area.get_node_or_null("CollisionShape2D")
		if coll_shape == null:
			coll_shape = _find_child_by_type_recursive(area, "CollisionShape2D")
	else:
		# Try to find a CollisionShape2D anywhere under this node
		coll_shape = _find_child_by_type_recursive(self, "CollisionShape2D")

	# Locate an interact label (named InteractLabel or first Label)
	interact_label = get_node_or_null("InteractLabel")
	if interact_label == null:
		interact_label = _find_child_label(self)

	if area == null:
		push_error("[AreaShopCollision] Area2D node missing")
		return

	area.monitoring = true
	if not area.is_connected("body_entered", Callable(self, "_on_body_entered")):
		area.connect("body_entered", Callable(self, "_on_body_entered"))
	if not area.is_connected("body_exited", Callable(self, "_on_body_exited")):
		area.connect("body_exited", Callable(self, "_on_body_exited"))

	# Configure collision shape size if RectangleShape2D
	if coll_shape != null and coll_shape.shape is RectangleShape2D:
		coll_shape.shape.size = shape_size
	else:
		# warn but continue
		print("[AreaShopCollision] Warning: CollisionShape2D not found or not RectangleShape2D")

	# Hide label initially
	if interact_label:
		interact_label.visible = false
	print("[AreaShopCollision] listo; area:", area.get_path(), "shape:", coll_shape)

func _on_body_entered(body: Node) -> void:
	if not _is_body_player(body):
		return
	if interact_label:
		interact_label.visible = true
	# Register as current interactable
	var im = get_node_or_null("/root/InteractionManager")
	if im == null:
		im = _find_node_in_tree_by_name("InteractionManager")
	if im != null:
		im.set_current(self)

func _on_body_exited(body: Node) -> void:
	if not _is_body_player(body):
		return
	if interact_label:
		interact_label.visible = false
	var im = get_node_or_null("/root/InteractionManager")
	if im == null:
		im = _find_node_in_tree_by_name("InteractionManager")
	if im != null:
		im.clear_current(self)

func _find_shop_canvas() -> Node:
	return get_tree().root.find_child("ShopCanvasLayer", true, false)

func interact() -> void:
	if _find_shop_canvas() != null:
		return
	print("[AreaShopCollision] interact -> opening DecorationShopUI")
	var shop = load("res://scenes/DecorationShopUI.tscn")
	if shop:
		var shop_inst = shop.instantiate()
		var cl = CanvasLayer.new()
		cl.layer = 129
		cl.name = "ShopCanvasLayer"
		cl.scale = Vector2(1, 1)
		var scene_root = get_tree().current_scene
		if scene_root:
			scene_root.add_child(cl)
			cl.add_child(shop_inst)

func _is_body_player(body: Node) -> bool:
	if body == null:
		return false
	if body.has_method("is_in_group") and body.is_in_group("Player"):
		return true
	if str(body.name).find("CharacterBody2D") != -1 or body.get_class() == "CharacterBody2D":
		return true
	return false

func _find_node_in_tree_by_name(name: String) -> Node:
	var root = get_tree().get_root()
	var stack: Array = [root]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n.name == name:
			return n
		for child in n.get_children():
			if child is Node:
				stack.append(child)
	return null
