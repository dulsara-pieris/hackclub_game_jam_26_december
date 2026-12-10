extends Area2D

@onready var coin_get: AudioStreamPlayer = $"../../coin_get"

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Global.coins += 5
		coin_get.play()
		queue_free()
