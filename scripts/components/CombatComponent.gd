extends Node

@export var cooldown_seconds: float = 0.6
@export var hitbox_scene: PackedScene

var cooldown: float = 0.0
var owner_body: Node2D

func _ready() -> void:
	owner_body = get_parent().get_parent() as Node2D
	if hitbox_scene == null:
		hitbox_scene = load("res://scenes/entities/hitboxes/MeleeHitbox.tscn")

func _process(delta: float) -> void:
	cooldown = max(0.0, cooldown - delta)
	if Input.is_action_just_pressed(Constants.INPUT_ATTACK):
		try_attack()

func try_attack() -> void:
	if cooldown > 0.0:
		return
	var spawn := owner_body.get_node_or_null("HitboxSpawn") as Node2D
	if spawn == null:
		return
	var hitbox := hitbox_scene.instantiate()
	hitbox.global_position = spawn.global_position
	hitbox.rotation = owner_body.get_node("Components/AimComponent").get_aim_angle()
	hitbox.owner_path = owner_body.get_path()
	owner_body.get_tree().current_scene.add_child(hitbox)
	cooldown = cooldown_seconds
