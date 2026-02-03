extends CanvasLayer

@onready var panel: Panel = $Panel
@onready var list_container: VBoxContainer = $Panel/Margin/VBox/SkillList

var player: Node = null

func _ready() -> void:
	player = get_tree().current_scene.get_node_or_null("World/Player")
	panel.visible = false
	_build_list()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(Constants.INPUT_OPEN_SKILLS):
		panel.visible = not panel.visible

func _build_list() -> void:
	for child in list_container.get_children():
		child.queue_free()
	if player == null:
		return
	var skills_component := player.get_node("Components/SkillsComponent")
	for skill_def in DataRegistry.get_all_skills():
		var row := HBoxContainer.new()
		var label := Label.new()
		var id := skill_def.get("id", "")
		var state := skills_component.skill_states.get(id, {})
		label.text = "%s Lv %d (XP %d)" % [skill_def.get("name", id), state.get("level", 0), state.get("xp", 0)]
		row.add_child(label)
		var button := Button.new()
		button.text = "Optimizers"
		button.pressed.connect(_on_optimizer_pressed.bind(id))
		row.add_child(button)
		list_container.add_child(row)

func _on_optimizer_pressed(skill_id: String) -> void:
	var picker := get_tree().current_scene.get_node_or_null("OptimizerPicker")
	if picker:
		picker.open_for_skill(skill_id)
