class_name StatBlock

var base_stats: Dictionary = {}
var modifiers: Array[Modifier] = []

func _init(base: Dictionary = {}) -> void:
	base_stats = base.duplicate()

func add_modifier(mod: Modifier) -> void:
	modifiers.append(mod)

func clear_modifiers_from_source(source_prefix: String) -> void:
	modifiers = modifiers.filter(func(m: Modifier) -> bool:
		return not m.source_id.begins_with(source_prefix)
	)

func get_stat(stat_id: String) -> float:
	var base := float(base_stats.get(stat_id, 0))
	var flat_add := 0.0
	var add_pct := 0.0
	var mul_pct := 1.0
	for mod in modifiers:
		if mod.stat_id != stat_id:
			continue
		match mod.op:
			"flat":
				flat_add += mod.value
			"add_pct":
				add_pct += mod.value
			"mul_pct":
				mul_pct *= 1.0 + mod.value
	return (base + flat_add) * (1.0 + add_pct) * mul_pct
