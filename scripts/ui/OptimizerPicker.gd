extends CanvasLayer

@onready var panel: Panel = $Panel
@onready var list_container: VBoxContainer = $Panel/Margin/VBox/OptimizerList

var current_skill: String = ""
var player: Node = null

func _ready() -> void:
	player = get_tree().current_scene.get_node_or_null("World/Player")
	panel.visible = false

func open_for_skill(skill_id: String) -> void:
	current_skill = skill_id
	panel.visible = true
	_build_list()

func _build_list() -> void:
	for child in list_container.get_children():
		child.queue_free()
	if player == null:
		return
	var skill_def := DataRegistry.get_skill(current_skill)
	var skills_component := player.get_node("Components/SkillsComponent")
	var state := skills_component.skill_states.get(current_skill, {})
	var chosen := state.get("chosen", {})
	for opt in skill_def.get("optimizers", []):
		var row := HBoxContainer.new()
		var label := Label.new()
		var opt_id := opt.get("id", "")
		var rank := int(chosen.get(opt_id, 0))
		label.text = "%s (Rank %d)" % [opt.get("name", opt_id), rank]
		row.add_child(label)
		var button := Button.new()
		button.text = "Spend Point"
		button.pressed.connect(_on_spend_pressed.bind(opt_id))
		row.add_child(button)
		list_container.add_child(row)

func _on_spend_pressed(opt_id: String) -> void:
	if player == null:
		return
	var skills_component := player.get_node("Components/SkillsComponent")
	var success := skills_component.spend_optimizer_point(current_skill, opt_id)
	if success:
		_build_list()
