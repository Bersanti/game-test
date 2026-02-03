extends Node

var stat_block: StatBlock

func _ready() -> void:
	stat_block = StatBlock.new(DataRegistry.base_stats)

func add_modifier(mod: Modifier) -> void:
	stat_block.add_modifier(mod)

func clear_modifiers_from_source(prefix: String) -> void:
	stat_block.clear_modifiers_from_source(prefix)

func get_stat(stat_id: String) -> float:
	return stat_block.get_stat(stat_id)
