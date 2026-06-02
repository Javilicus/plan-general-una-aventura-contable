extends Control

@onready var grid_container: GridContainer = $Panel/VBoxContainer/SolarGrid
@onready var money_label: Label = $Panel/VBoxContainer/MoneyLabel
@onready var exit_btn: Button = $Panel/VBoxContainer/BottomHBox/ExitButton

var buttons: Array = []

func _ready() -> void:
	if exit_btn:
		exit_btn.connect("pressed", Callable(self, "_on_exit_pressed"))
	# Listen to money changes
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_signal("money_changed"):
		gs.money_changed.connect(Callable(self, "_update_money"))
	_create_grid_buttons()
	_update_money()

func _create_grid_buttons() -> void:
	buttons.clear()
	# If static buttons exist in the scene, reuse them; otherwise create 9 new buttons
	if grid_container.get_child_count() > 0:
		for i in range(grid_container.get_child_count()):
			var child = grid_container.get_child(i)
			if child is Button:
				child.name = "SolarBtn_%d" % i
				# connect pressed handler (assume not connected previously in a fresh load)
				child.connect("pressed", Callable(self, "_on_button_pressed").bindv([i]))
				buttons.append(child)
	else:
		for i in range(9):
			var btn = Button.new()
			btn.custom_minimum_size = Vector2(240, 140)
			btn.name = "SolarBtn_%d" % i
			grid_container.add_child(btn)
			btn.connect("pressed", Callable(self, "_on_button_pressed").bindv([i]))
			buttons.append(btn)
	_populate_buttons()

func _populate_buttons() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs == null:
		push_error("[SolarShopUI] GameState not found")
		return
	var slots = []
	slots.append({"npc_id":"don_emilio", "name":"Don Emilio", "assigned":true})
	for i in range(1,9):
		slots.append({"npc_id":"", "name":"Sin asignar", "assigned":false})
	for i in range(buttons.size()):
		var btn = buttons[i]
		var slot = slots[i]
		if slot.assigned:
			var npc_id = slot.get("npc_id", "")
			var unlocked = gs.is_npc_unlocked(npc_id)
			var count = gs.get_plot_count(npc_id)
			var price = int(5000 * pow(2, count))
			btn.text = "%s\n€%d\n%s" % [slot.name, price, ("Disponible" if unlocked else "Bloqueado")]
			btn.disabled = not unlocked or gs.money < price
			btn.set_meta("npc_id", npc_id)
		else:
			btn.text = "%s\n---" % slot.name
			btn.disabled = true
			btn.set_meta("npc_id", "")

func _on_button_pressed(idx: int) -> void:
	var btn = buttons[idx]
	var npc_id = btn.get_meta("npc_id")
	if npc_id == "":
		return
	var gs = get_node_or_null("/root/GameState")
	if gs == null:
		return
	var count = gs.get_plot_count(npc_id)
	var price = int(5000 * pow(2, count))
	if not gs.is_npc_unlocked(npc_id):
		print("[SolarShopUI] NPC no desbloqueado:", npc_id)
		return
	if not gs.spend_money(price):
		print("[SolarShopUI] Fondos insuficientes para:", price)
		return
	# Register purchase
	gs.add_plot_purchase(npc_id)
	# Optional: notify NPCManager to install plot
	var nm = get_node_or_null("/root/NPCManager")
	if nm != null and nm.has_method("_install_npc_for_solar"):
		nm._install_npc_for_solar({"id":"manual-%s-%d" % [npc_id, Time.get_unix_time_from_system()], "name":"%s Parcela" % npc_id, "price":price, "owned":true, "npc_installed":null})
	_populate_buttons()
	_update_money()
	print("[SolarShopUI] Parcela comprada para:", npc_id, "precio:", price)

func _on_exit_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _update_money() -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs != null:
		money_label.text = "Dinero: €%d" % gs.money
	_populate_buttons()
