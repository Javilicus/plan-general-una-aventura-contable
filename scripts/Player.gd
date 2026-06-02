extends CharacterBody2D

@export var speed := 200.0
@export var game_state_path := NodePath("/root/Main/GameState") # ajusta si tu GameState está en otra ruta

@export var money: float = 0.0
const SAVE_PATH: String = "user://player.json"

var _velocity := Vector2.ZERO
var _gs: Node = null

func _ready() -> void:
    # intentar cachear GameState (no obligatorio que sea autoload)
    _gs = get_node_or_null(game_state_path)
    if _gs == null:
        # buscar por nombre en el árbol
        _gs = _find_node_in_tree_by_name("GameState")
    if _gs != null:
        print("[Player] GameState encontrado en:", _gs.get_path())
    else:
        print("[Player] GameState no encontrado; se usará movimiento sin bloqueo")

    _load_player()

func _physics_process(delta: float) -> void:
    # Si GameState indica que está procesando y quieres bloquear movimiento, comprueba aquí.
    var block_movement := false
    if _gs != null and is_instance_valid(_gs):
        # Si GameState tiene _processing interno, puedes exponer un método is_processing()
        if _gs.has_method("queue_size"):
            # ejemplo: no bloqueamos por cola; si quieres bloquear, añade método is_processing en GameState
            pass

    # Leer input
    var input_vec := Vector2.ZERO
    if Input.is_action_pressed("ui_right"):
        input_vec.x += 1
    if Input.is_action_pressed("ui_left"):
        input_vec.x -= 1
    if Input.is_action_pressed("ui_down"):
        input_vec.y += 1
    if Input.is_action_pressed("ui_up"):
        input_vec.y -= 1
    input_vec = input_vec.normalized()

    if block_movement:
        _velocity = Vector2.ZERO
    else:
        _velocity = input_vec * speed

    # Mover usando CharacterBody2D
    velocity = _velocity
    move_and_slide()

func add_money(amount: float) -> void:
    money = _format_money(float(money) + float(amount))
    print("[Player] Dinero añadido:", amount, "-> total:", money)
    save_player()

func spend_money(amount: float) -> bool:
    if float(money) >= float(amount):
        money = _format_money(float(money) - float(amount))
        save_player()
        return true
    return false

func save_player() -> void:
    var data: Dictionary = {"money": money}
    var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(data))
        f.close()
        print("[Player] Guardado en:", SAVE_PATH)

func _load_player() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
    if not f:
        return
    var text: String = f.get_as_text()
    f.close()
    if text.strip_edges() == "":
        return
    var parsed = JSON.parse_string(text)
    if typeof(parsed) == TYPE_OBJECT and parsed.error == OK:
        var d = parsed.result
        if d.has("money"):
            money = float(d["money"])
            print("[Player] Dinero cargado:", money)

func _format_money(value: float) -> float:
    return float(int(value * 100.0 + 0.5)) / 100.0

func _find_node_in_tree_by_name(name: String) -> Node:
    var root := get_tree().get_root()
    var stack := [root]
    while stack.size() > 0:
        var n: Node = stack.pop_back()
        if n.name == name:
            return n
        for child in n.get_children():
            if child is Node:
                stack.append(child)
    return null
