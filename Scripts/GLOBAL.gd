extends Node

var jumps = 10
var coins = 0
var jump_power = 10

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("buy"):
		print(coins)
		if coins > 10 or coins == 10:
			coins -= 10
			jump_power += 1
		else:
			print("oops.. sorry cannot buy")
