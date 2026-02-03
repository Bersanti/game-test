extends Area2D

@export var damage: int = 5
@export var active_time: float = 0.12

var owner_path: NodePath
var hit_targets: Dictionary = {}

func _ready() -> void:
	await get_tree().create_timer(active_time).timeout
	queue_free()

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("enemies"):
		return
	if hit_targets.has(body):
		return
	hit_targets[body] = true
	var health := body.get_node_or_null("Components/HealthComponent")
	if health:
		health.apply_damage(damage)
	_award_xp(body)

func _award_xp(target: Node) -> void:
	var owner := get_node_or_null(owner_path)
	if owner == null:
		return
	var skills := owner.get_node_or_null("Components/SkillsComponent")
	if skills == null:
		return
	skills.add_xp(Constants.SKILL_ATTACK_SPEED, 5)
	var health := target.get_node_or_null("Components/HealthComponent")
	if health and not health.is_alive():
		skills.add_xp(Constants.SKILL_ATTACK_SPEED, 20)
