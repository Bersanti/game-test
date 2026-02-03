extends Area2D

signal enemy_entered(enemy: Node)
signal enemy_exited(enemy: Node)

var enemies: Array = []

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("enemies"):
		enemies.append(body)
		emit_signal("enemy_entered", body)

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("enemies"):
		enemies.erase(body)
		emit_signal("enemy_exited", body)
