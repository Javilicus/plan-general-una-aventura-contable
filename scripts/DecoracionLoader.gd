extends Node2D

func _ready() -> void:
	var dm = get_node_or_null("/root/DecorationManager")
	if dm == null or not dm.has_method("instantiate_placed"):
		return
	var parent = get_parent()
	if parent == null:
		return
	var interior_id = parent.name.to_lower()
	dm.instantiate_placed(interior_id, self)
