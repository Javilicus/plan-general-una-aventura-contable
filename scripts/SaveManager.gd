extends Node

# SaveManager - Singleton que centraliza toda la persistencia del juego
# Cada sistema expone get_save_data() / set_save_data() y SaveManager orquesta

signal save_loaded()
signal game_saved()

const SAVE_PATH: String = "user://savegame.json"
const SAVE_VERSION: int = 1

func save_game() -> void:
	var data: Dictionary = {
		"version": SAVE_VERSION,
		"timestamp": Time.get_unix_time_from_system()
	}

	var tm = get_node_or_null("/root/TimeManager")
	if tm != null and tm.has_method("get_save_data"):
		data["time_manager"] = tm.get_save_data()

	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("get_save_data"):
		data["game_state"] = gs.get_save_data()

	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("get_save_data"):
		data["factura_manager"] = fm.get_save_data()

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()
		emit_signal("game_saved")

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return false
	var text := file.get_as_text()
	file.close()
	if text.strip_edges() == "":
		return false
	var json := JSON.new()
	var err = json.parse(text)
	if err != OK:
		return false
	var data = json.data
	if typeof(data) != TYPE_DICTIONARY:
		return false

	var tm = get_node_or_null("/root/TimeManager")
	if tm != null and tm.has_method("set_save_data") and data.has("time_manager"):
		tm.set_save_data(data["time_manager"])

	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_save_data") and data.has("game_state"):
		gs.set_save_data(data["game_state"])

	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("set_save_data") and data.has("factura_manager"):
		fm.set_save_data(data["factura_manager"])

	emit_signal("save_loaded")
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
