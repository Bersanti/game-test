extends Node

signal moved(distance_pixels: float)

@export var move_enabled: bool = true

var owner_body: CharacterBody2D
var last_pos: Vector2

func _ready() -> void:
	owner_body = get_parent().get_parent() as CharacterBody2D
	last_pos = owner_body.global_position

func _physics_process(delta: float) -> void:
	if not move_enabled:
		owner_body.velocity = Vector2.ZERO
		owner_body.move_and_slide()
		return
	var input_vec := Vector2(
		Input.get_action_strength(Constants.INPUT_MOVE_RIGHT) - Input.get_action_strength(Constants.INPUT_MOVE_LEFT),
		Input.get_action_strength(Constants.INPUT_MOVE_DOWN) - Input.get_action_strength(Constants.INPUT_MOVE_UP)
	)
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()
	var stats := owner_body.get_node_or_null("Components/StatsComponent")
	var speed := 140.0
	if stats:
		speed = stats.get_stat(Constants.STAT_MOVE_SPEED)
	owner_body.velocity = input_vec * speed
	owner_body.move_and_slide()
	var moved_dist := owner_body.global_position.distance_to(last_pos)
	if moved_dist > 0.0:
		emit_signal("moved", moved_dist)
	last_pos = owner_body.global_position
