extends Node

signal settings_changed

const SETTINGS_PATH := "user://settings.json"

var master_volume: float = 1.0
var music_volume: float = 1.0
var sfx_volume: float = 1.0
var fullscreen: bool = false
var resolution_width: int = 1280
var resolution_height: int = 720
var language: String = "es"

func _ready():
	_ensure_audio_buses()
	_load()
	_apply_all()

func _ensure_audio_buses():
	if AudioServer.get_bus_index("Music") < 0:
		var idx = AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, "Music")
		AudioServer.set_bus_send(idx, "Master")
	if AudioServer.get_bus_index("SFX") < 0:
		var idx = AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, "SFX")
		AudioServer.set_bus_send(idx, "Master")

func set_master_volume(val: float) -> void:
	master_volume = clampf(val, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(master_volume))
	_save()

func set_music_volume(val: float) -> void:
	music_volume = clampf(val, 0.0, 1.0)
	var idx = AudioServer.get_bus_index("Music")
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(music_volume))
	_save()

func set_sfx_volume(val: float) -> void:
	sfx_volume = clampf(val, 0.0, 1.0)
	var idx = AudioServer.get_bus_index("SFX")
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(sfx_volume))
	_save()

func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(resolution_width, resolution_height))
	_center_window()
	_save()

func set_resolution(w: int, h: int) -> void:
	resolution_width = w
	resolution_height = h
	if not fullscreen:
		DisplayServer.window_set_size(Vector2i(w, h))
	_center_window()
	_save()

func set_language(lang: String) -> void:
	language = lang
	_save()

func get_master_volume() -> float:
	return master_volume

func get_music_volume() -> float:
	return music_volume

func get_sfx_volume() -> float:
	return sfx_volume

func is_fullscreen() -> bool:
	return fullscreen

func get_resolution_width() -> int:
	return resolution_width

func get_resolution_height() -> int:
	return resolution_height

func get_language() -> String:
	return language

func _center_window() -> void:
	if fullscreen:
		return
	var screen = DisplayServer.window_get_current_screen()
	var screen_rect = DisplayServer.screen_get_usable_rect(screen)
	var win_size = DisplayServer.window_get_size()
	var pos_x = screen_rect.position.x + (screen_rect.size.x - win_size.x) / 2
	var pos_y = screen_rect.position.y + (screen_rect.size.y - win_size.y) / 2
	DisplayServer.window_set_position(Vector2i(int(pos_x), int(pos_y)))

func _apply_all() -> void:
	set_master_volume(master_volume)
	set_music_volume(music_volume)
	set_sfx_volume(sfx_volume)
	set_fullscreen(fullscreen)
	set_resolution(resolution_width, resolution_height)

func _save() -> void:
	var file = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({
			"master_volume": master_volume,
			"music_volume": music_volume,
			"sfx_volume": sfx_volume,
			"fullscreen": fullscreen,
			"resolution_width": resolution_width,
			"resolution_height": resolution_height,
			"language": language
		}))
		file.close()
	emit_signal("settings_changed")

func _load() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var file = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if not file:
		return
	var text = file.get_as_text()
	file.close()
	var json = JSON.new()
	if json.parse(text) != OK:
		return
	var data = json.data
	if typeof(data) != TYPE_DICTIONARY:
		return
	if data.has("master_volume"): master_volume = float(data["master_volume"])
	if data.has("music_volume"): music_volume = float(data["music_volume"])
	if data.has("sfx_volume"): sfx_volume = float(data["sfx_volume"])
	if data.has("fullscreen"): fullscreen = bool(data["fullscreen"])
	if data.has("resolution_width"): resolution_width = int(data["resolution_width"])
	if data.has("resolution_height"): resolution_height = int(data["resolution_height"])
	if data.has("language"): language = str(data["language"])
