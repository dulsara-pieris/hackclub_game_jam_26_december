extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Global.jumps = 10
		Global.coins = 0
		Global.jump_power = 10
		get_tree().reload_current_scene()
