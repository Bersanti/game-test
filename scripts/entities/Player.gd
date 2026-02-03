extends CharacterBody2D

func _ready() -> void:
	$Components/MovementComponent.moved.connect(_on_moved)

func _on_moved(distance_pixels: float) -> void:
	var skills := $Components/SkillsComponent
	var xp := int(floor(distance_pixels / 64.0))
	if xp > 0:
		skills.add_xp(Constants.SKILL_MOVEMENT_SPEED, xp)

func to_save_dict() -> Dictionary:
	var skills := $Components/SkillsComponent.to_save_dict()
	var health := $Components/HealthComponent
	return {
		"pos": [global_position.x, global_position.y],
		"health": { "hp": health.hp },
		"skills": skills["skills"],
		"total_level": skills["total_level"]
	}

func from_save_dict(data: Dictionary) -> void:
	if data.has("pos"):
		var pos := data["pos"]
		global_position = Vector2(pos[0], pos[1])
	if data.has("health"):
		$Components/HealthComponent.hp = int(data["health"].get("hp", $Components/HealthComponent.max_hp))
	$Components/SkillsComponent.from_save_dict(data)
