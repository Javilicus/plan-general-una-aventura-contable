extends CharacterBody2D

@export var speed := 200.0
@export var jump_force := 400.0
var last_direction := "down"
var last_pressed := ""
var is_attacking := false
var current_attack_animation := ""
# Track currently pressed keys (fallback when InputMap isn't configured)
var keys_down: Array = []
# Throttling para logs repetidos
var last_action_log: float = 0.0
var action_log_interval: float = 2.0  # segundos entre logs de acciones repetidas

func _ready() -> void:
	add_to_group("Player")
	$AnimatedSprite2D.frame_changed.connect(_on_frame_changed)

func _physics_process(delta: float) -> void:
	var gs = get_node_or_null("/root/GameState")
	if gs and gs.player_locked:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if not is_attacking and Input.is_action_just_pressed("ui_select"):
		do_action()

	var direction := Vector2.ZERO

	# Fallback to raw key tracking (WASD / Arrow keys) if InputMap actions aren't present
	var right_pressed := Input.is_action_pressed("ui_right") or ("D" in keys_down) or ("Right" in keys_down)
	var left_pressed := Input.is_action_pressed("ui_left") or ("A" in keys_down) or ("Left" in keys_down)
	var up_pressed := Input.is_action_pressed("ui_up") or ("W" in keys_down) or ("Up" in keys_down)
	var down_pressed := Input.is_action_pressed("ui_down") or ("S" in keys_down) or ("Down" in keys_down)

	if not is_attacking:
		if right_pressed:
			direction.x += 1
			last_direction = "right"
			$AnimatedSprite2D.flip_h = false
			$AnimatedSprite2D.play("Walking_Right")
		elif left_pressed:
			direction.x -= 1
			last_direction = "left"
			$AnimatedSprite2D.flip_h = true
			$AnimatedSprite2D.play("Walking_Right")
		elif up_pressed:
			direction.y -= 1
			last_direction = "up"
			$AnimatedSprite2D.play("Walking_Up")
		elif down_pressed:
			direction.y += 1
			last_direction = "down"
			$AnimatedSprite2D.play("Walking_Down")
		else:
			_play_idle_by_last_dir()
	else:
		if $AnimatedSprite2D.animation != current_attack_animation and current_attack_animation != "":
			$AnimatedSprite2D.play(current_attack_animation)

	velocity = direction * speed
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_name := OS.get_keycode_string(event.keycode)
		if event.pressed:
			if key_name != last_pressed:
				print("Tecla pulsada: %s" % key_name)
				last_pressed = key_name
			# track key down for fallback movement
			if key_name not in keys_down:
				keys_down.append(key_name)
		else:
			# key released -> remove from set
			if key_name in keys_down:
				keys_down.erase(key_name)

func jump() -> void:
	velocity.y = -jump_force

func do_action() -> void:
	if is_attacking:
		return

	var dir := last_direction
	if Input.is_action_pressed("ui_right"):
		dir = "right"
	elif Input.is_action_pressed("ui_left"):
		dir = "left"
	elif Input.is_action_pressed("ui_up"):
		dir = "up"
	elif Input.is_action_pressed("ui_down"):
		dir = "down"

	match dir:
		"right":
			$AnimatedSprite2D.flip_h = false
			current_attack_animation = "Crush_Right"
		"left":
			$AnimatedSprite2D.flip_h = true
			current_attack_animation = "Crush_Right"
		"up":
			current_attack_animation = "Crush_Up"
		"down":
			current_attack_animation = "Crush_Down"

	is_attacking = true
	$AnimatedSprite2D.play(current_attack_animation)
	print("Ataque en dirección: %s" % dir)

func _on_frame_changed() -> void:
	if is_attacking and $AnimatedSprite2D.animation == current_attack_animation:
		var total: int = int($AnimatedSprite2D.sprite_frames.get_frame_count(current_attack_animation))
		if $AnimatedSprite2D.frame == total - 1:
			is_attacking = false
			current_attack_animation = ""
			_play_idle_by_last_dir()
			print("Ataque terminado → Idle_%s" % last_direction.capitalize())

func _play_idle_by_last_dir() -> void:
	match last_direction:
		"right":
			$AnimatedSprite2D.flip_h = false
			$AnimatedSprite2D.play("Idle_Right")
		"left":
			$AnimatedSprite2D.flip_h = true
			$AnimatedSprite2D.play("Idle_Right")
		"up":
			$AnimatedSprite2D.play("Idle_Up")
		"down":
			$AnimatedSprite2D.play("Idle_Down")
