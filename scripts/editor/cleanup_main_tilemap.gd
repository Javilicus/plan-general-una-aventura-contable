@tool
extends Node

func _ready():
	if not Engine.is_editor_hint():
		return
	var root = get_tree().edited_scene_root
	if not root or root.name != "Main":
		printerr("Ejecutar en Main.tscn")
		return
	for child in root.get_children():
		if child is TileMapLayer:
			child.clear()
			print("[cleanup] ", child.name, " limpiado")
	var packed = PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, root.scene_file_path)
	print("[cleanup] Main.tscn guardada sin teselas")
	queue_free()
