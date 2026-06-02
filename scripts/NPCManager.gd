extends Node

# NPCManager: maneja compra de solares y llegada/registro de NPCs.
# Funciona con Player.add_money()/spend_money y registra NPCs en memoria.

@export var debug: bool = true

var npc_list: Array = [] # lista de NPCs instalados (diccionarios)
var solar_list: Array = [] # solares disponibles o comprados (diccionarios)

func _ready() -> void:
	npc_list = []
	solar_list = []
	# Crear ofertas iniciales sencillas si no hay ninguna
	for i in range(3):
		var price = 500 + i * 500
		var name = "Solar %d" % [i + 1]
		add_solar_offer(create_solar_template(price, name))
	if debug:
		print("[NPCManager] listo — ofertas iniciales añadidas:", solar_list)

func create_solar_template(price: float = 500.0, name: String = "Solar") -> Dictionary:
	var id = "S-%d-%d" % [Time.get_unix_time_from_system(), randi() & 0xFFFF]
	return {"id": id, "name": name, "price": float(price), "owned": false, "npc_installed": null}

func list_available_solares() -> Array:
	# devolver una copia para evitar mutaciones externas
	return solar_list.duplicate(true)

func add_solar_offer(solar_def: Dictionary) -> void:
	if solar_def == null:
		return
	solar_list.append(solar_def.duplicate(true))
	if debug:
		print("[NPCManager] Solar añadido:", solar_def)

func purchase_solar_by_id(solar_id: String) -> bool:
	var p = _find_solar_by_id(solar_id)
	# _find_solar_by_id returns {} when not found to satisfy return type
	if p == null or (typeof(p) == TYPE_DICTIONARY and p.size() == 0):
		if debug:
			print("[NPCManager] Solar no encontrado:", solar_id)
		return false
	if p["owned"] == true:
		if debug:
			print("[NPCManager] Solar ya es propiedad:", solar_id)
		return false
	# Usar Player para gastar dinero si existe
	var player = null
	player = get_node_or_null("/root/Player")
	if player == null:
		player = _find_node_in_tree_by_name("Player")
	if player == null or not player.has_method("spend_money"):
		push_warning("[NPCManager] No se encontró Player o spend_money no disponible")
		return false
	var price = float(p.get("price", 0.0))
	if player.spend_money(price):
		p["owned"] = true
		# Instalar NPC al comprar
		_install_npc_for_solar(p)
		if debug:
			print("[NPCManager] Solar comprado e NPC instalado:", p)
		return true
	else:
		if debug:
			print("[NPCManager] Fondos insuficientes para comprar solar:", price)
		return false

func _install_npc_for_solar(solar: Dictionary) -> void:
	# Crear un NPC simple con profesión aleatoria
	var professions = ["Barbero", "Carpintero", "Electricista", "Tienda", "Restaurante", "Consultor"]
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var prof = professions[rng.randi_range(0, professions.size()-1)]
	var npc = {
		"id": "NPC-%d-%d" % [Time.get_unix_time_from_system(), rng.randi() & 0xFFFF],
		"name": prof + " " + str(rng.randi_range(1,999)),
		"profession": prof,
		"difficulty": rng.randi_range(1,3),
		"solar_id": solar.get("id")
	}
	npc_list.append(npc)
	solar["npc_installed"] = npc
	# Notificar al FacturaManager u otros para generar facturas basadas en el npc
	# (Mantener comportamiento previo: si un NPC se instala automáticamente al comprar un solar,
	#  generar unas pocas facturas inmediatamente para simular llegada al pueblo)
	var fm = get_node_or_null("/root/FacturaManager")
	if fm != null and fm.has_method("add_extra_invoices_to_pipeline"):
		var day := 0
		var tm = get_node_or_null("/root/TimeManager")
		if tm != null:
			day = tm.current_day
		fm.add_extra_invoices_to_pipeline(3 * int(npc["difficulty"]), day)
		if debug:
			print("[NPCManager] Generated initial invoices for installed NPC:", npc["id"])

func _find_solar_by_id(sid: String) -> Dictionary:
	for s in solar_list:
		if str(s.get("id", "")) == str(sid):
			return s
	# Devolver diccionario vacío si no encontrado para respetar el tipo Dictionary
	return {}

func _find_node_in_tree_by_name(name: String) -> Node:
	var root = get_tree().get_root()
	var stack = [root]
	while stack.size() > 0:
		var n = stack.pop_back()
		if n.name == name:
			return n
		for child in n.get_children():
			if child is Node:
				stack.append(child)
	return null

func unlock_npc(npc_id: String, extra: int = 0) -> void:
	# Marcar NPC como desbloqueado en GameState; no generar facturas inmediatamente.
	var gs = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("unlock_npc"):
		gs.unlock_npc(npc_id, extra)
		if debug:
			print("[NPCManager] NPC unlocked:", npc_id, "extra:", extra)
	else:
		push_warning("[NPCManager] GameState missing unlock_npc")

func unlock_invoices(count: int = 3, source_id: String = "") -> void:
	# Mantener compatibilidad: redirigir a unlock_npc como fallback genérico
	unlock_npc(source_id, count)