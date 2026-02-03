extends CanvasLayer

@onready var hp_label: Label = $Panel/Margin/VBox/HpLabel
@onready var total_label: Label = $Panel/Margin/VBox/TotalLabel
@onready var atk_label: Label = $Panel/Margin/VBox/AtkSpeedLabel

var player: Node = null

func _ready() -> void:
	player = get_tree().current_scene.get_node_or_null("World/Player")
	EventBus.total_level_changed.connect(_on_total_level_changed)
	_update()

func _process(delta: float) -> void:
	_update()

func _update() -> void:
	if player == null:
		return
	var health := player.get_node_or_null("Components/HealthComponent")
	if health:
		hp_label.text = "HP: %d/%d" % [health.hp, health.max_hp]
	var skills := player.get_node_or_null("Components/SkillsComponent")
	if skills:
		var state := skills.skill_states.get(Constants.SKILL_ATTACK_SPEED, {})
		atk_label.text = "Attack Speed Lv %d (XP %d)" % [state.get("level", 0), state.get("xp", 0)]
		total_label.text = "Total Level: %d" % [skills.total_level]

func _on_total_level_changed(old_value: int, new_value: int) -> void:
	_update()
