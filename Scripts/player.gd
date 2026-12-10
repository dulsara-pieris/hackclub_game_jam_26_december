extends CharacterBody2D

@onready var buy: AudioStreamPlayer = $buy

const SPEED = 100
const JUMP_VELOCITY = -200.0
const COYOTE_TIME = 0.12
const JUMP_BUFFER_TIME = 0.12

@onready var skin: AnimatedSprite2D = $skin
@onready var cloth: AnimatedSprite2D = $cloth
@onready var hair: AnimatedSprite2D = $hair

@onready var messeges: Label = $"../UI/messeges"

var coyote_timer: float = 0
var jump_buffer_timer: float = 0.0
var was_on_floor: bool = false

func _ready() -> void:
	messeges.visible = false

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("left", "right")

	# Update coyote time when walking off a ledge
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	elif was_on_floor and velocity.y >= 0.0:
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer = max(coyote_timer - delta, 0.0)

	# Update jump buffer when "up" is pressed
	if Input.is_action_just_pressed("up"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer = max(jump_buffer_timer - delta, 0.0)

	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta * Global.has_gravity

	# Jump (uses jump buffer + coyote time)
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		# Global.jumps -= 1
		# velocity.y = JUMP_VELOCITY * max(Global.jumps / 10.0, 0.5)
		velocity.y = JUMP_VELOCITY + (Global.jump_power * -25)
		print(velocity.y)
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		_play_anim("jump")

	if velocity.y > 0 and not is_on_floor():
		if skin.animation != "fall":
			_play_anim("fall")

	if direction > 0:
		_set_flip(true)
	elif direction < 0:
		_set_flip(false)

	# Move
	if direction:
		velocity.x = direction * SPEED + (Global.coins * 10 * direction)
		if is_on_floor():
			_play_anim("run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if velocity.x == 0 and velocity.y == 0 and is_on_floor():
		_play_anim("idle")

	was_on_floor = is_on_floor()
	if Input.is_action_just_pressed("buy"):
		if Global.coins > 10 or Global.coins == 10:
			Global.coins -= 10
			Global.jump_power += 1
			buy.play()
		else:
			messeges.visible = true
			messeges.text = "CANNOT BUY JUMP POWER"
			await get_tree().create_timer(3.0).timeout
			messeges.visible = false

	move_and_slide()

func _play_anim(anim_name: String) -> void:
	skin.play(anim_name)
	cloth.play(anim_name)
	hair.play(anim_name)

func _set_flip(flipped: bool) -> void:
	skin.flip_h = flipped
	cloth.flip_h = flipped
	hair.flip_h = flipped


func _on_gravity_subs_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and Global.has_gravity != 0:
		messeges.visible = true
		messeges.text = "WARNING: GRAVITY SUBSCRIPTION EXPIRED"
		await get_tree().create_timer(5.0).timeout
		messeges.visible = false
		Global.has_gravity = 0
