extends Node

var player = null
var _transitioning: bool = false
var _pending_spawn_point: String = ""

const MENU_SCENE_PATH: String = "res://scenes/Menu/MainMenu.tscn"

func _ready():
	call_deferred("_init_player")

func _is_menu_scene(scene: Node) -> bool:
	if scene == null:
		return false
	var path = scene.scene_file_path
	return path.find("Menu/") != -1 or path.find("menu/") != -1

func _init_player():
	var scene = get_tree().current_scene
	if scene == null:
		return
	if _is_menu_scene(scene):
		return
	_create_player_at(scene)

func _create_player_at(scene: Node) -> void:
	var packed = load("res://characterbody2D.tscn")
	if packed == null:
		push_error("[SceneManager] No se pudo cargar characterbody2D.tscn")
		return
	player = packed.instantiate()
	player.name = "CharacterBody2D"
	var cam = player.find_child("Camera2D", true, false)
	if cam == null:
		cam = Camera2D.new()
		cam.name = "Camera2D"
		cam.zoom = Vector2(1.0, 1.0)
		cam.set("enabled", true)
		player.add_child(cam)
	scene.add_child(player)
	var spawn = scene.find_child("PlayerSpawn", true, false)
	if spawn:
		player.position = spawn.position
	print("[SceneManager] Player creado en:", scene.name, " pos:", player.position)

func _await_scene_ready(spawn_point: String = "", create_if_missing: bool = false) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var scene = get_tree().current_scene
	if scene == null:
		_transitioning = false
		return
	if player and is_instance_valid(player):
		if player.get_parent() == self:
			remove_child(player)
		scene.add_child(player)
		if spawn_point:
			var spawn = scene.find_child(spawn_point, true, false)
			if spawn:
				player.position = spawn.position
	elif create_if_missing:
		_create_player_at(scene)
	_transitioning = false

func start_game() -> void:
	if _transitioning:
		return
	_transitioning = true
	if player and is_instance_valid(player):
		var parent = player.get_parent()
		if parent and parent != self:
			parent.remove_child(player)
		if player.get_parent() != self:
			add_child(player)
	get_tree().change_scene_to_file("res://scenes/Main.tscn")
	await _await_scene_ready("", true)

func return_to_menu() -> void:
	if _transitioning:
		return
	_transitioning = true
	if player and is_instance_valid(player):
		var parent = player.get_parent()
		if parent and parent != self:
			parent.remove_child(player)
		if player.get_parent() != self:
			add_child(player)
	get_tree().change_scene_to_file(MENU_SCENE_PATH)
	await _await_scene_ready()
	print("[SceneManager] Vuelta al menu")

func transition_to(scene_path: String, spawn_point: String = "PlayerSpawn") -> void:
	if _transitioning:
		return
	if player == null or not is_instance_valid(player):
		push_error("[SceneManager] Player no disponible")
		return
	_transitioning = true
	_pending_spawn_point = spawn_point
	var current_parent = player.get_parent()
	if current_parent and current_parent != self:
		current_parent.remove_child(player)
	if player.get_parent() != self:
		add_child(player)
	get_tree().change_scene_to_file(scene_path)
	await _await_scene_ready(_pending_spawn_point)
	print("[SceneManager] Transicion completada a:", get_tree().current_scene.name if get_tree().current_scene else "?", " spawn:", _pending_spawn_point)
