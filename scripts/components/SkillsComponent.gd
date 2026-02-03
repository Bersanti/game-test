extends Node

var skill_states: Dictionary = {}
var total_level: int = 0

func _ready() -> void:
	for skill in DataRegistry.get_all_skills():
		var id := skill.get("id", "")
		skill_states[id] = {
			"level": 0,
			"xp": 0,
			"spent_points": 0,
			"chosen": {}
		}
	_update_total_level()

func add_xp(skill_id: String, amount: int) -> void:
	var skill_def := DataRegistry.get_skill(skill_id)
	if skill_def.is_empty():
		return
	var state: Dictionary = skill_states.get(skill_id, {})
	var progress := SkillProgress.new()
	progress.level = state.get("level", 0)
	progress.xp = state.get("xp", 0)
	progress.spent_points = state.get("spent_points", 0)
	progress.chosen = state.get("chosen", {}).duplicate()
	progress.add_xp(amount, skill_def.get("xp_curve", {}), skill_def.get("max_level", 60))
	var leveled := progress.level != state.get("level", 0)
	state["level"] = progress.level
	state["xp"] = progress.xp
	if leveled:
		EventBus.emit_signal("skill_leveled", skill_id, progress.level)
	EventBus.emit_signal("skill_xp_changed", skill_id, progress.xp)
	skill_states[skill_id] = state
	_update_total_level()

func spend_optimizer_point(skill_id: String, optimizer_id: String) -> bool:
	var skill_def := DataRegistry.get_skill(skill_id)
	if skill_def.is_empty():
		return false
	var state: Dictionary = skill_states.get(skill_id, {})
	var level := int(state.get("level", 0))
	var earned := int(floor(level / 3.0))
	var spent := int(state.get("spent_points", 0))
	if spent >= earned:
		return false
	var chosen: Dictionary = state.get("chosen", {}).duplicate()
	if chosen.size() >= 10 and not chosen.has(optimizer_id):
		return false
	var opt_def := _find_optimizer(skill_def, optimizer_id)
	if opt_def.is_empty():
		return false
	var max_rank := int(opt_def.get("max_rank", 2))
	var current_rank := int(chosen.get(optimizer_id, 0))
	if current_rank >= max_rank:
		return false
	chosen[optimizer_id] = current_rank + 1
	state["chosen"] = chosen
	state["spent_points"] = spent + 1
	skill_states[skill_id] = state
	_apply_optimizer_effects(skill_id)
	_update_total_level()
	EventBus.emit_signal("optimizer_points_changed", skill_id, earned - (spent + 1))
	return true

func _apply_optimizer_effects(skill_id: String) -> void:
	var stats := get_parent().get_node_or_null("StatsComponent")
	if stats == null:
		return
	var source_prefix := "opt_%s" % skill_id
	stats.clear_modifiers_from_source(source_prefix)
	var skill_def := DataRegistry.get_skill(skill_id)
	var state: Dictionary = skill_states.get(skill_id, {})
	var chosen: Dictionary = state.get("chosen", {})
	for opt in skill_def.get("optimizers", []):
		var opt_id := opt.get("id", "")
		if not chosen.has(opt_id):
			continue
		var rank := int(chosen[opt_id])
		for effect in opt.get("effects", []):
			if effect.get("type", "") != "STAT_MOD":
				continue
			var stat_id := effect.get("stat_id", "")
			var op := effect.get("op", "add_pct")
			var values := effect.get("rank_values", [])
			if rank - 1 < values.size():
				var value := float(values[rank - 1])
				var mod := Modifier.new(stat_id, op, value, "%s_%s" % [source_prefix, opt_id])
				stats.add_modifier(mod)

func _find_optimizer(skill_def: Dictionary, optimizer_id: String) -> Dictionary:
	for opt in skill_def.get("optimizers", []):
		if opt.get("id", "") == optimizer_id:
			return opt
	return {}

func _update_total_level() -> void:
	var old := total_level
	total_level = TotalLevel.compute(skill_states, DataRegistry.skills)
	if total_level != old:
		EventBus.emit_signal("total_level_changed", old, total_level)

func to_save_dict() -> Dictionary:
	return {
		"skills": skill_states,
		"total_level": {
			"value": total_level,
			"chosen_total_opts": []
		}
	}

func from_save_dict(data: Dictionary) -> void:
	var loaded_skills := data.get("skills", {})
	for skill_id in loaded_skills.keys():
		skill_states[skill_id] = loaded_skills[skill_id]
	for skill_id in skill_states.keys():
		_apply_optimizer_effects(skill_id)
	_update_total_level()
