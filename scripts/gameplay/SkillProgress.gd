class_name SkillProgress

var level: int = 0
var xp: int = 0
var spent_points: int = 0
var chosen: Dictionary = {}

func xp_to_next(cur_level: int, curve: Dictionary) -> int:
	var b := float(curve.get("B", 20))
	var a := float(curve.get("A", 8))
	var q := float(curve.get("Q", 2))
	return int(ceil(b + a * cur_level + q * cur_level * cur_level))

func add_xp(amount: int, curve: Dictionary, max_level: int) -> void:
	if level >= max_level:
		return
	xp += amount
	while level < max_level:
		var needed := xp_to_next(level, curve)
		if xp < needed:
			break
		xp -= needed
		level += 1
