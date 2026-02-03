extends Node

signal damaged(amount: int)
signal healed(amount: int)
signal died

@export var max_hp: int = 100
var hp: int = 100

func _ready() -> void:
	hp = max_hp

func apply_damage(amount: int) -> void:
	hp = max(hp - amount, 0)
	emit_signal("damaged", amount)
	if hp <= 0:
		emit_signal("died")

func apply_heal(amount: int) -> void:
	hp = min(hp + amount, max_hp)
	emit_signal("healed", amount)

func is_alive() -> bool:
	return hp > 0
