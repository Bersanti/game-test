class_name TotalLevel

static func compute(skill_states: Dictionary, skill_defs: Dictionary) -> int:
	var total := 0.0
	var count := 0
	for skill_id in skill_defs.keys():
		var state: Dictionary = skill_states.get(skill_id, {})
		var level := float(state.get("level", 0))
		var spent := float(state.get("spent_points", 0))
		var completion := 0.75 * (level / 60.0) + 0.25 * (spent / 20.0)
		total += completion
		count += 1
	if count == 0:
		return 0
	return int(floor(100.0 * (total / count)))
