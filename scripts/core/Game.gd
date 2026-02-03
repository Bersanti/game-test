extends Node

var player: Node = null
var world: Node = null
var hud: Node = null

func start_or_load() -> void:
	world = get_tree().current_scene.get_node_or_null("World")
	hud = get_tree().current_scene.get_node_or_null("HUD")
	if world:
		player = world.get_node_or_null("Player")
	var save_data := SaveManager.load_game()
	if save_data.has("player") and player:
		player.from_save_dict(save_data["player"])

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(Constants.INPUT_SAVE):
		if player:
			SaveManager.save_game(player)
	if event.is_action_pressed(Constants.INPUT_LOAD):
		var save_data := SaveManager.load_game()
		if save_data.has("player") and player:
			player.from_save_dict(save_data["player"])
