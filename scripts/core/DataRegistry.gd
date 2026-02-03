extends Node

var base_stats: Dictionary = {}
var skills: Dictionary = {}
var total_optimizers: Array = []

func _ready() -> void:
	load_data()

func load_data() -> void:
	var path := "res://data/db/game_data.json"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Failed to load data: %s" % path)
		return
	var content := file.get_as_text()
	var data := JSON.parse_string(content)
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Invalid JSON data")
		return
	base_stats = data.get("stats", {})
	skills.clear()
	for skill in data.get("skills", []):
		skills[skill.get("id", "")] = skill
	total_optimizers = data.get("total_optimizers", [])

func get_skill(skill_id: String) -> Dictionary:
	return skills.get(skill_id, {})

func get_all_skills() -> Array:
	return skills.values()
