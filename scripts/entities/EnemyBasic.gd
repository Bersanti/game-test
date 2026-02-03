extends CharacterBody2D

@export var move_speed: float = 60.0
@export var chase_range: float = 200.0

var player: Node2D = null

func _ready() -> void:
	add_to_group("enemies")
	player = get_tree().current_scene.get_node_or_null("World/Player")
	var health := $Components/HealthComponent
	health.died.connect(_on_died)

func _physics_process(delta: float) -> void:
	if player == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var dist := global_position.distance_to(player.global_position)
	if dist <= chase_range:
		velocity = (player.global_position - global_position).normalized() * move_speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()

func _on_died() -> void:
	queue_free()
