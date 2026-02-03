class_name Targeting

static func pick_nearest(origin: Vector2, enemies: Array) -> Node:
	var best: Node = null
	var best_dist := INF
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var dist := origin.distance_squared_to(enemy.global_position)
		if dist < best_dist:
			best_dist = dist
			best = enemy
	return best
