extends StaticBody2D

const TILE_SIZE: float = 48.0

func _ready() -> void:
	var bloquea = get_meta("bloquea", true)
	var col = $CollisionShape2D
	if col and not bloquea:
		col.disabled = true
	var sprite = $Sprite2D
	if sprite and sprite.texture:
		var tex_size = sprite.texture.get_size()
		var max_dim = max(tex_size.x, tex_size.y)
		var scale_factor = 1.0
		if max_dim > TILE_SIZE:
			scale_factor = TILE_SIZE / max_dim
			sprite.scale = Vector2.ONE * scale_factor
		if col and col.shape is RectangleShape2D:
			col.shape.size = tex_size * scale_factor * 0.9
