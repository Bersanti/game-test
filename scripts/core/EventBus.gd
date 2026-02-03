extends Node

signal skill_leveled(skill_id: String, new_level: int)
signal skill_xp_changed(skill_id: String, new_xp: int)
signal optimizer_points_changed(skill_id: String, points_available: int)
signal total_level_changed(old_value: int, new_value: int)
signal total_optimizer_unlocked(tier_id: String)
