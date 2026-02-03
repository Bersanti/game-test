extends Node

const SAVE_PATH := "user://savegame.json"
const SAVE_VERSION := 1

func save_game(player: Node) -> void:
	if player == null:
		return
	var save_dict := {
		"version": SAVE_VERSION,
		"player": player.to_save_dict()
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Failed to open save file")
		return
	file.store_string(JSON.stringify(save_dict, "  "))

func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Failed to read save file")
		return {}
	var data := JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Save file invalid")
		return {}
	return data
