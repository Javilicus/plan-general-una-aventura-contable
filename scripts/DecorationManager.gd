extends Node

signal pack_unlocked(pack_name: String)
signal item_purchased(item_id: String)
signal decorations_changed()

const DECO_DIR: String = "res://Resources/Decoracion/"
const SAVE_PATH: String = "user://decorations.json"
const ITEM_PRICE: int = 50
const TILE_SIZE: int = 48
const TIER_BRONZE: int = 0
const TIER_SILVER: int = 1
const TIER_GOLD: int = 2
const TIER_NAMES: Array = ["bronze", "silver", "gold"]
const TIER_FOLDERS: Array = ["Bronze", "Silver", "Gold"]

const BASE_PACK: String = "Sala de Estar"

const ACTIVE_PACKS: Array = [
	"Sala de Estar",
	"Panaderia", "Cafeteria", "Pasteleria",
	"Ferreteria", "Gimnasio", "Granja",
	"TiendaMusica", "Bazar", "Huerta",
	"Museo", "RestauranteJapones",
	"Jardin", "Plaza", "Calle",
	"Mercadillo", "Fiesta", "Rincon"
]

const PACK_CATEGORY: Dictionary = {
	"interior": [
		"Sala de Estar", "Panaderia", "Cafeteria", "Pasteleria",
		"Ferreteria", "Gimnasio", "Granja", "TiendaMusica",
		"Bazar", "Huerta", "Museo", "RestauranteJapones"
	],
	"exterior": [
		"Jardin", "Plaza", "Calle", "Mercadillo", "Fiesta", "Rincon"
	]
}

const CAPA_FOLDERS: Dictionary = {
	"Suelo": "suelo",
	"Muebles": "mobiliario",
	"Objetos": "objeto",
	"Pared": "pared"
}

const DECO_ITEM_SCENE = preload("res://scenes/DecoItem.tscn")

var pack_catalog: Dictionary = {}
var pack_order: Array = []

var unlocked_packs: Dictionary = {}
var purchased_items: Dictionary = {}
var placed_items: Dictionary = {}
var tiers_unlocked: Dictionary = {}

var _catalog_ready: bool = false

func _ready() -> void:
	_scan_packs()
	_load()
	if not unlocked_packs.has(BASE_PACK):
		unlocked_packs[BASE_PACK] = true
		_save()
	for p in ["Jardin", "Plaza", "Calle", "Mercadillo", "Fiesta", "Rincon"]:
		if not unlocked_packs.has(p):
			unlocked_packs[p] = true
			_save()

func reset_to_defaults() -> void:
	unlocked_packs = {BASE_PACK: true}
	purchased_items = {}
	placed_items = {}
	_save()

func _scan_packs() -> void:
	pack_catalog.clear()
	pack_order.clear()
	var dir = DirAccess.open(DECO_DIR)
	if dir == null:
		push_error("[DecorationManager] No se pudo abrir: " + DECO_DIR)
		return
	dir.list_dir_begin()
	var entry = dir.get_next()
	while entry != "":
		if entry == "." or entry == "":
			entry = dir.get_next()
			continue
		if ACTIVE_PACKS.find(entry) == -1:
			entry = dir.get_next()
			continue
		var full_path = DECO_DIR + entry
		if dir.current_is_dir():
			_scan_pack(entry, full_path)
		entry = dir.get_next()
	dir.list_dir_end()
	pack_order.sort()
	_catalog_ready = true

func _scan_pack(pack_name: String, pack_path: String) -> void:
	var items: Array = []
	var has_tiers: bool = false
	for tf in TIER_FOLDERS:
		var tier_path = pack_path + "/" + tf
		if DirAccess.dir_exists_absolute(tier_path):
			has_tiers = true
			var tier_name = TIER_NAMES[TIER_FOLDERS.find(tf)]
			_scan_pack_recursive(pack_name, tier_path, items, tier_name)
	if has_tiers:
		if items.size() > 0:
			pack_catalog[pack_name] = items
			pack_order.append(pack_name)
		return
	_scan_pack_recursive(pack_name, pack_path, items, "bronze")
	if items.size() > 0:
		pack_catalog[pack_name] = items
		pack_order.append(pack_name)

func _scan_pack_recursive(pack_name: String, dir_path: String, items: Array, tier: String = "bronze") -> void:
	var dir = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry = dir.get_next()
	while entry != "":
		if entry == "." or entry == "":
			entry = dir.get_next()
			continue
		var full_path = dir_path + "/" + entry
		if dir.current_is_dir():
			_scan_pack_recursive(pack_name, full_path, items, tier)
		elif entry.to_lower().ends_with(".png"):
			var capa = _infer_capa_from_path(full_path)
			var bloquea = _infer_bloquea_from_path(full_path, capa)
			items.append(_make_item(pack_name, full_path, capa, bloquea, tier))
		entry = dir.get_next()
	dir.list_dir_end()

func _infer_capa_from_path(full_path: String) -> String:
	var p = full_path.to_lower()
	if p.find("/suelo/") != -1:
		return "suelo"
	if p.find("/pared/") != -1:
		return "pared"
	if p.find("/objeto/") != -1 or p.find("/objetos/") != -1:
		return "objeto"
	if p.find("/muebles/") != -1 or p.find("/mobiliario/") != -1:
		return "mobiliario"
	return "mobiliario"

func _infer_bloquea_from_path(full_path: String, capa: String) -> bool:
	var p = full_path.to_lower()
	if p.find("/nocolisionables/") != -1 or p.find("/no_colisionables/") != -1:
		return false
	if p.find("/colisionables/") != -1:
		return true
	return capa == "mobiliario"

func _make_item(pack_name: String, full_path: String, capa: String, bloquea: bool, tier: String = "bronze") -> Dictionary:
	var filename = full_path.get_file()
	var item_id = pack_name + "/" + filename
	var display_name = filename.get_basename().replace("_", " ").replace("-", " ")
	return {
		"id": item_id,
		"name": display_name,
		"path": full_path,
		"price": ITEM_PRICE,
		"capa": capa,
		"bloquea": bloquea,
		"tier": tier
	}

func get_pack_items(pack_name: String) -> Array:
	return pack_catalog.get(pack_name, []).duplicate(true)

func get_unlocked_packs() -> Array:
	var result: Array = []
	for p in pack_order:
		if unlocked_packs.get(p, false):
			result.append(p)
	return result

func is_pack_unlocked(pack_name: String) -> bool:
	return unlocked_packs.get(pack_name, false)

func unlock_pack(pack_name: String) -> void:
	var in_catalog = pack_catalog.has(pack_name)
	var in_active = ACTIVE_PACKS.has(pack_name)
	if not in_catalog and not in_active:
		push_warning("[DecorationManager] Pack no encontrado: " + pack_name)
		return
	if unlocked_packs.get(pack_name, false):
		return
	unlocked_packs[pack_name] = true
	_save()
	emit_signal("pack_unlocked", pack_name)

func get_tier_unlocked(pack_name: String) -> int:
	return tiers_unlocked.get(pack_name, TIER_BRONZE)

func unlock_tier(pack_name: String) -> void:
	if not pack_catalog.has(pack_name):
		return
	var current = tiers_unlocked.get(pack_name, TIER_BRONZE)
	var next = current + 1
	if next > TIER_GOLD:
		return
	tiers_unlocked[pack_name] = next
	_save()
	print("[DecorationManager] Tier subido para", pack_name, ": ", TIER_NAMES[next])

func get_packs_for_scene(interior_id: String) -> Array:
	var category = "exterior" if interior_id == "main" else "interior"
	var result: Array = []
	var category_packs = PACK_CATEGORY.get(category, [])
	for p in pack_order:
		if not category_packs.has(p):
			continue
		if unlocked_packs.get(p, false):
			result.append(p)
		elif category == "exterior" and pack_catalog.has(p):
			unlocked_packs[p] = true
			_save()
			result.append(p)
	return result

func get_packs_grouped_by_category() -> Array:
	var result: Array = []
	for cat_name in ["interior", "exterior"]:
		var packs = PACK_CATEGORY.get(cat_name, [])
		var unlocked: Array = []
		for p in packs:
			if unlocked_packs.get(p, false):
				unlocked.append(p)
			elif cat_name == "exterior" and pack_catalog.has(p):
				unlocked_packs[p] = true
				_save()
				unlocked.append(p)
		if unlocked.size() > 0:
			result.append({"category": cat_name, "packs": unlocked})
	return result

func get_pack_category(pack_name: String) -> String:
	for cat in ["interior", "exterior"]:
		if PACK_CATEGORY.get(cat, []).has(pack_name):
			return cat
	return "interior"

func get_available_items(pack_name: String) -> Array:
	var all_items = pack_catalog.get(pack_name, [])
	var tier = tiers_unlocked.get(pack_name, TIER_BRONZE)
	var result: Array = []
	for item in all_items:
		var item_tier_name = item.get("tier", "bronze")
		var item_tier = max(0, TIER_NAMES.find(item_tier_name))
		if item_tier <= tier:
			result.append(item)
	return result

func is_item_purchased(item_id: String) -> bool:
	return purchased_items.get(item_id, false)

func purchase_item(item_id: String) -> bool:
	if purchased_items.get(item_id, false):
		return true
	var item = _find_item(item_id)
	if item.is_empty():
		return false
	var gs = get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method("spend_money"):
		return false
	if not gs.spend_money(item.price):
		return false
	purchased_items[item_id] = true
	_save()
	emit_signal("item_purchased", item_id)
	return true

func get_purchased_items() -> Array:
	var result: Array = []
	for item_id in purchased_items:
		if purchased_items[item_id]:
			var item = _find_item(item_id)
			if not item.is_empty():
				result.append(item)
	return result

func get_purchased_items_by_pack(pack_name: String) -> Array:
	var result: Array = []
	for item_id in purchased_items:
		if purchased_items[item_id] and item_id.begins_with(pack_name + "/"):
			var item = _find_item(item_id)
			if not item.is_empty():
				result.append(item)
	return result

func place_item(item_id: String, position: Vector2, interior_id: String = "oficina", capa: String = "mobiliario") -> bool:
	if not purchased_items.get(item_id, false):
		return false
	var item = _find_item(item_id)
	if item.is_empty():
		return false
	if not placed_items.has(interior_id):
		placed_items[interior_id] = []
	var entry = {"id": item_id, "pos": [int(position.x), int(position.y)], "capa": capa}
	placed_items[interior_id].append(entry)
	_save()
	emit_signal("decorations_changed")
	return true

func remove_item(item_id: String, position: Vector2, interior_id: String = "oficina") -> void:
	if not placed_items.has(interior_id):
		return
	var arr = placed_items[interior_id]
	var pos_key = [int(position.x), int(position.y)]
	for i in range(arr.size() - 1, -1, -1):
		if arr[i].id == item_id and arr[i].pos == pos_key:
			arr.remove_at(i)
	_save()
	emit_signal("decorations_changed")

func get_placed_items(interior_id: String = "oficina") -> Array:
	return placed_items.get(interior_id, []).duplicate(true)

func instantiate_placed(interior_id: String, decoracion_node: Node) -> void:
	if not is_instance_valid(decoracion_node):
		return
	var items = get_placed_items(interior_id)
	for entry in items:
		var item = get_item_data(entry.id)
		if item.is_empty():
			continue
		var capa = entry.get("capa", "mobiliario")
		var container = _get_deco_container(decoracion_node, capa)
		if container == null or not is_instance_valid(container):
			continue
		var deco = DECO_ITEM_SCENE.instantiate()
		var tex = load(item.path)
		if tex:
			deco.get_node("Sprite2D").texture = tex
		deco.position = Vector2(entry.pos[0], entry.pos[1])
		deco.set_meta("item_id", entry.id)
		deco.set_meta("bloquea", item.get("bloquea", true))
		deco.z_index = _get_z_for_capa(capa)
		container.add_child(deco)

func _get_deco_container(decoracion_node: Node, capa: String) -> Node:
	var map = {
		"suelo": "Suelo",
		"mobiliario": "Mobiliario",
		"objeto": "Objetos",
		"pared": "Pared"
	}
	var child_name = map.get(capa, "Mobiliario")
	var child = decoracion_node.get_node_or_null(child_name)
	return child if child and is_instance_valid(child) else decoracion_node

func _get_z_for_capa(capa: String) -> int:
	var map = {
		"suelo": 1,
		"pared": 5,
		"mobiliario": 9,
		"objeto": 10
	}
	return map.get(capa, 9)

func get_item_data(item_id: String) -> Dictionary:
	var item = _find_item(item_id)
	if not item.is_empty():
		return item.duplicate(true)
	return {}

func get_pack_name_for_npc(npc_id: String) -> String:
	var map = {
		"don_emilio": "Panaderia",
		"rosa": "Cafeteria",
		"sara": "Pasteleria",
		"carlos": "Ferreteria",
		"sandra": "Gimnasio",
		"roberto": "Granja",
		"julia": "TiendaMusica",
		"sra_chen": "Bazar",
		"hector_laura": "Huerta",
		"antonio": "Museo",
		"laura": "RestauranteJapones"
	}
	return map.get(npc_id, "")

func _find_item(item_id: String) -> Dictionary:
	for pack_name in pack_catalog:
		for item in pack_catalog[pack_name]:
			if item.id == item_id:
				return item
	return {}

func _save() -> void:
	var data = {
		"unlocked_packs": unlocked_packs.duplicate(true),
		"purchased_items": purchased_items.duplicate(true),
		"placed_items": placed_items.duplicate(true),
		"tiers_unlocked": tiers_unlocked.duplicate(true)
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
	else:
		push_error("[DecorationManager] No se pudo guardar: " + SAVE_PATH)

func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text = file.get_as_text()
	if text.is_empty():
		return
	var json = JSON.parse_string(text)
	if json == null or typeof(json) != TYPE_DICTIONARY:
		return
	if json.has("unlocked_packs") and typeof(json.unlocked_packs) == TYPE_DICTIONARY:
		unlocked_packs = json.unlocked_packs.duplicate(true)
	if json.has("purchased_items") and typeof(json.purchased_items) == TYPE_DICTIONARY:
		purchased_items = json.purchased_items.duplicate(true)
	if json.has("placed_items") and typeof(json.placed_items) == TYPE_DICTIONARY:
		placed_items = json.placed_items.duplicate(true)
	if json.has("tiers_unlocked") and typeof(json.tiers_unlocked) == TYPE_DICTIONARY:
		tiers_unlocked = json.tiers_unlocked.duplicate(true)
