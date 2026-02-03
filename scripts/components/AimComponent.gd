extends Node

var aim_direction: Vector2 = Vector2.RIGHT

func _process(delta: float) -> void:
	var owner_body := get_parent().get_parent() as Node2D
	var mouse_pos := owner_body.get_global_mouse_position()
	aim_direction = (mouse_pos - owner_body.global_position).normalized()
	if aim_direction.x != 0:
		var sprite := owner_body.get_node_or_null("Sprite2D")
		if sprite:
			sprite.flip_h = aim_direction.x < 0

func get_aim_direction() -> Vector2:
	return aim_direction

func get_aim_angle() -> float:
	return aim_direction.angle()
