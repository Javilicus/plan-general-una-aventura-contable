extends Area2D
# res://scripts/AreaTrigger.gd

signal player_entered(payload: Dictionary)

@export var player_group := "player"
@export var one_shot := true
@export_range(0.0, 10.0, 0.1) var cooldown_seconds := 0.5
# Optional: escena a abrir cuando el jugador entre (primer minijuego)
@export var minijuego_scene: String = "res://scenes/Minijuegos/RecepcionFactura.tscn"

var _enabled := true
var _ignore_initial_overlaps := true


func _clear_initial_overlaps() -> void:
	await get_tree().process_frame
	_ignore_initial_overlaps = false
	# Revisar cuerpos ya solapados que se perdieron por el ignore inicial
	var overlapping := get_overlapping_bodies()
	for body in overlapping:
		if body != null and body.has_method("is_in_group") and body.is_in_group(player_group):
			player_in_area = true
			player_node = body
			print("[AreaTrigger] Jugador ya estaba en el area — detectado post-ignore")
			break

# Player presence tracking for manual activation
var player_in_area: bool = false
var player_node: Node = null
var pending_payload: Dictionary = {}

func _ready() -> void:
	# Conectar la señal body_entered de forma explícita y segura
	connect("body_entered", Callable(self, "_on_body_entered"))
	connect("body_exited", Callable(self, "_on_body_exited"))
	# Evitar reacciones a cuerpos que ya estaban dentro al montar la escena
	call_deferred("_clear_initial_overlaps")
	print("[AreaTrigger] listo en:", get_path())
	# Asegurar que _process se ejecute para detectar pulsaciones de tecla de activación
	set_process(true)

func _on_body_entered(body: Node) -> void:
	# Ignorar overlaps iniciales detectados al montar la escena
	if _ignore_initial_overlaps:
		print("[AreaTrigger] entrada ignorada por overlap inicial:", body)
		return

	# Comprobar si es el jugador (ajusta según tu proyecto)
	var is_player := false
	if body != null:
		# Preferir is_in_group si existe
		if body.has_method("is_in_group"):
			is_player = body.is_in_group(player_group)
		# Fallbacks por clase
		if not is_player:
			is_player = body is CharacterBody2D
		if not is_player:
			var cls := ""
			if body.has_method("get_class"):
				cls = str(body.get_class())
			elif body.get_script() != null:
				cls = str(body.get_script().get_class())
			if cls != "":
				is_player = cls.begins_with("Character")

	if not is_player:
		return

	print("[AreaTrigger] jugador en área detectado:", body, "path:", body.get_path())
	player_in_area = true
	player_node = body

	# Ignorar si el trigger está deshabilitado por cooldown/one_shot (después de trackear al jugador)
	if not _enabled:
		print("[AreaTrigger] trigger ignorado (disabled) — jugador trackeado para reactivación")
		return

	# Informar al jugador. NO pedir factura todavía — esperaremos a que pulse Space
	print("[AreaTriggerRecepcionFactura] Pulsa ESPACIO para iniciar Recepcion de facturas")

func _on_body_exited(body: Node) -> void:
	if player_node == body:
		print("[AreaTrigger] jugador salió del área")
		player_in_area = false
		player_node = null
		pending_payload.clear()

func _process(delta: float) -> void:
	# Revisar si el jugador está en el área y pulsa la tecla SPACE
	if player_in_area and _enabled:
		# Activación por acción ui_accept (Enter/Space) o tecla específica
		if Input.is_action_just_pressed("ui_accept"):
			# Verificar si hay facturas disponibles (sin consumir del pipeline)
			# RecepcionFactura obtiene las facturas por sí misma via request_next_invoice
			var fm := get_node_or_null("/root/FacturaManager")
			if fm != null and fm.has_method("has_pending_invoices") and not fm.has_pending_invoices():
				var total := -1
				if fm.has_method("get_pipeline_total"):
					total = fm.get_pipeline_total()

				if total == 0:
					var tm := get_node_or_null("/root/TimeManager")
					var dow: int = tm.day_of_week() if tm and tm.has_method("day_of_week") else -1
					var is_weekday: bool = dow >= 0 and dow <= 4
					if is_weekday and fm.has_method("generate_daily_invoices"):
						var gs := get_node_or_null("/root/GameState")
						var day: int = tm.current_day if tm else 1
						var mj: int = gs.get_unlocked_minigame_count() if gs and gs.has_method("get_unlocked_minigame_count") else 1
						var npcs_extra: int = gs.get_total_extra_invoices() if gs and gs.has_method("get_total_extra_invoices") else 0
						fm.generate_daily_invoices(day, mj, npcs_extra)
						print("[AreaTriggerRecepcionFactura] Facturas generadas bajo demanda para día ", day)
					else:
						print("[AreaTriggerRecepcionFactura] No hay facturas. Duerme para generar nuevas.")
						return
				elif total > 0:
					if fm.has_method("get_stage") and fm.get_stage("validados").size() > 0:
						print("[AreaTriggerRecepcionFactura] Facturas en validados — lanzando Balance automáticamente")
						var gs := get_node_or_null("/root/GameState")
						if gs and gs.has_method("start_minigame"):
							gs.start_minigame("res://scenes/Minijuegos/Balance.tscn", {"processed_facturas": fm.get_stage("validados").duplicate(true)})
							_enabled = false
							if one_shot:
								set_deferred("monitoring", false)
							return
					print("[AreaTriggerRecepcionFactura] Ya hay facturas en proceso en el pipeline. Continúa con la cadena contable.")
					return
				else:
					print("[AreaTriggerRecepcionFactura] No hay facturas. Duerme para generar nuevas.")
					return
			
			pending_payload = {
				"scene": minijuego_scene
			}
			
			print("[AreaTrigger] Activación detectada dentro del área — emitiendo player_entered a GameState")
			# Emitir la señal con la payload actual; GameState es responsable de abrir el minijuego
			emit_signal("player_entered", pending_payload)

			# Una vez iniciado, aplicar one_shot/cooldown/disable
			_enabled = false
			if one_shot:
				print("[AreaTrigger] one_shot activado — deshabilitando monitoring")
				set_deferred("monitoring", false)
			else:
				if cooldown_seconds <= 0.0:
					_enabled = true
				else:
					_reactivate_after(cooldown_seconds)

func _reactivate_after(sec: float) -> void:
	var tree := get_tree()
	if tree == null:
		return
	await tree.create_timer(sec).timeout
	_enabled = true
	# Verificar si el jugador ya está dentro del área tras reactivar
	var overlapping := get_overlapping_bodies()
	for body in overlapping:
		if body != null and body.has_method("is_in_group") and body.is_in_group(player_group):
			player_in_area = true
			player_node = body
			print("[AreaTrigger] Jugador ya estaba en área — trackeado tras reactivación")
			break
	print("[AreaTrigger] reactivado tras cooldown:", sec)

func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		_connect_area_signal_to_game_state()

func _connect_area_signal_to_game_state() -> void:
	# Intentar autoload /root/GameState primero
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		# Intentar ruta dentro de Main
		game_state = get_node_or_null("/root/Main/GameState")
	if game_state == null:
		# Fallback: buscar recursivamente en el árbol solo si root es Node
		var tree := get_tree()
		if tree == null:
			push_warning("[AreaTrigger] SceneTree no disponible")
			return
		var root := tree.get_root()
		if root is Node:
			# Preferir buscar dentro de Main si existe
			var main_node := (root as Node).get_node_or_null("Main")
			if main_node != null:
				game_state = _find_node_recursive(main_node, "GameState")
			else:
				game_state = _find_node_recursive(root as Node, "GameState")

	if game_state == null:
		push_warning("[AreaTrigger] GameState no encontrado; player_entered sin conectar")
		return
	
	if not game_state.has_method("start_minigame_from_payload"):
		push_warning("[AreaTrigger] GameState no implementa start_minigame_from_payload(payload)")
		return

	# Conectar la señal player_entered al método start_minigame_from_payload del GameState
	var c := Callable(game_state, "start_minigame_from_payload")
	if player_entered.is_connected(c):
		return
	player_entered.connect(c)
	print("[AreaTriggerRecepcionFactura] player_entered -> GameState.start_minigame_from_payload(payload)")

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
