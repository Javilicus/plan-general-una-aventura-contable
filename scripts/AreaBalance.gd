extends Area2D

signal player_entered(payload: Dictionary)

@export var minigame_scene_path: String = "res://scenes/Minijuegos/Balance.tscn"
var player_in_area: bool = false
var player_node: Node = null
var pending_payload: Dictionary = {}

func _ready() -> void:
	# Conectar señales básicas
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))
	# Evitar colisiones iniciales que ya estuvieran presentes
	call_deferred("_clear_initial_overlaps")
	# Procesar para detectar input cuando el jugador esté dentro
	set_process(true)

func _clear_initial_overlaps() -> void:
	await get_tree().process_frame

func _on_body_entered(body: Node) -> void:
	if not _is_player(body):
		return
	player_in_area = true
	player_node = body
	# Preparar payload sencillo con la escena a abrir
	pending_payload = {"scene": minigame_scene_path}
	# Mostrar hint si existe
	if has_node("HintLabel"):
		$HintLabel.visible = true
	print("[AreaBalance] Jugador en área. Pulsa ESPACIO (ui_accept) para abrir Balance")

func _on_body_exited(body: Node) -> void:
	if player_node == body:
		player_in_area = false
		player_node = null
		pending_payload.clear()
		if has_node("HintLabel"):
			$HintLabel.visible = false

func _process(delta: float) -> void:
	# Activar con acción configurable (ui_accept) para compatibilidad
	if player_in_area:
		if Input.is_action_just_pressed("ui_accept"):
			# Emitir señal que GameState debe manejar
			emit_signal("player_entered", pending_payload)

func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		# Intentar conectar automáticamente con GameState como AreaTrigger hace
		_connect_area_signal_to_game_state()

func _connect_area_signal_to_game_state() -> void:
	# Buscar GameState (autoload o en Main)
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		game_state = get_node_or_null("/root/Main/GameState")
	if game_state == null:
		# Buscar recursivamente en el árbol
		var tree := get_tree()
		if tree == null:
			push_warning("[AreaBalance] SceneTree no disponible para conectar")
			return
		var root := tree.get_root()
		if root is Node:
			var main_node := (root as Node).get_node_or_null("Main")
			if main_node != null:
				game_state = _find_node_recursive(main_node, "GameState")
			else:
				game_state = _find_node_recursive(root as Node, "GameState")
	if game_state == null:
		push_warning("[AreaBalance] GameState no encontrado; player_entered sin conectar")
		return
	if not game_state.has_method("start_minigame_from_payload"):
		push_warning("[AreaBalance] GameState no implementa start_minigame_from_payload(payload)")
		return
	# Conectar la señal player_entered al método start_minigame_from_payload del GameState
	var c := Callable(game_state, "start_minigame_from_payload")
	if player_entered.is_connected(c):
		return
	player_entered.connect(c)
	print("[AreaBalance] player_entered -> GameState.start_minigame_from_payload")

func _find_node_recursive(root: Node, target_name: String) -> Node:
	if root == null or not is_instance_valid(root):
		return null
	if root.name == target_name:
		return root
	for child in root.get_children():
		if child == null or not is_instance_valid(child):
			continue
		if child.name == target_name:
			return child
		var res := _find_node_recursive(child, target_name)
		if res != null:
			return res
	return null

func _is_player(body: Node) -> bool:
	if not body:
		return false
	if body.has_method("is_in_group") and body.is_in_group("player"):
		return true
	if "name" in body and str(body.name).to_lower().find("player") != -1:
		return true
	if body.has_method("is_player"):
		return bool(body.is_player())
	return false
