extends CanvasLayer

@onready var money_label: Label = $MoneyLabel

func _ready() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs == null:
		push_error("[MoneyHUD] GameState not found")
		return

	if gs.has_signal("money_changed"):
		gs.money_changed.connect(_on_money_changed)
	else:
		push_error("[MoneyHUD] GameState.money_changed signal not found")

	if gs.has_signal("minigame_active_changed"):
		gs.minigame_active_changed.connect(_on_minigame_active_changed)
	else:
		push_error("[MoneyHUD] GameState.minigame_active_changed signal not found")

	_on_money_changed(gs.money)
	_on_minigame_active_changed(gs.minigame_active)

	print("[MoneyHUD] listo en:", get_path())

func open_shop(shop_inst: Node) -> void:
	if get_tree().root.find_child("ShopCanvasLayer", true, false):
		return
	var cl = CanvasLayer.new()
	cl.layer = 129
	cl.name = "ShopCanvasLayer"
	var scene_root = get_tree().current_scene
	if scene_root:
		scene_root.add_child(cl)
		cl.add_child(shop_inst)

func _on_money_changed(new_amount: int) -> void:
	money_label.text = "€ %d" % new_amount
	print("[MoneyHUD] Dinero actualizado:", new_amount)

func _on_minigame_active_changed(is_active: bool) -> void:
	visible = not is_active
	print("[MoneyHUD] Minijuego activo:", is_active, "-> visible:", visible)
