extends CharacterBody2D

class_name Player

signal died

@onready var animator = $AnimationPlayer
@onready var cshape = $CollisionShape2D
@onready var sprite = $Sprite2D

var speed = 300.0

var accelerometer_speed = 130.0

var gravity = 15.0

var max_fall_velocity = 1000.0

var jump_velocity = -800.0

var viewport_size 

var use_accelerometer = false

var accelerometer_deadzone = 0.5

var accelerometer_smoothing = 8.0

var dead = false

var fall_anim_name = "fall"

var jump_anim_name = "jump"

# Called when the node enters the scene tree for the first time.
func _ready():
	viewport_size = get_viewport_rect().size
	
	var os_name = OS.get_name()
	
	if os_name == "Android" || os_name == "iOS":
		use_accelerometer = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if velocity.y > 0:
		if animator.current_animation != fall_anim_name:
			animator.play(fall_anim_name)
	elif velocity.y < 0:
		if animator.current_animation != jump_anim_name:
			animator.play(jump_anim_name)

func _physics_process(delta):

	velocity.y += gravity

	if velocity.y > max_fall_velocity:
		velocity.y = max_fall_velocity

	if !dead:
		if use_accelerometer:
			var tilt = Input.get_accelerometer().x
			if abs(tilt) < accelerometer_deadzone:
				tilt = 0.0
			var target_velocity_x = tilt * accelerometer_speed
			velocity.x = lerp(velocity.x, target_velocity_x, clampf(accelerometer_smoothing * delta, 0.0, 1.0))
		else:
			var direction = Input.get_axis("move_left", "move_right")
			if direction:
				velocity.x = direction * speed
			else:
				velocity.x = move_toward(velocity.x, 0, speed)
		
	move_and_slide()
	
	var margin = 20
	
	if global_position.x > viewport_size.x + margin:
		global_position.x = -margin
		
	if global_position.x < -margin:
		global_position.x = viewport_size.x + margin
		
func jump():
	velocity.y = jump_velocity
	SoundFx.play("Jump")
	MyUtility.addLogMessage("Player jumped!")


func _on_visible_on_screen_notifier_2d_screen_exited():
	die()

func die():
	if !dead:
		dead = true
		cshape.set_deferred("disabled", true)
		died.emit()
		SoundFx.play("Fall")

const SKIN_ANIM_NAMES = {
	1: {"fall": "fall", "jump": "jump"},
	2: {"fall": "fall_red", "jump": "jump_red"},
	3: {"fall": "fall_skin3", "jump": "jump_skin3"},
	4: {"fall": "fall_skin4", "jump": "jump_skin4"},
	5: {"fall": "fall_skin5", "jump": "jump_skin5"},
}

const SKIN_IDLE_TEXTURES = {
	1: preload("res://assets/textures/character/Skin1Idle.png"),
	2: preload("res://assets/textures/character/Skin2Idle.png"),
	3: preload("res://assets/textures/character/Skin3Idle.png"),
	4: preload("res://assets/textures/character/Skin4Idle.png"),
	5: preload("res://assets/textures/character/Skin5Idle.png"),
}

func use_skin(skin_id: int):
	if !SKIN_ANIM_NAMES.has(skin_id):
		return
	fall_anim_name = SKIN_ANIM_NAMES[skin_id].fall
	jump_anim_name = SKIN_ANIM_NAMES[skin_id].jump
	if sprite:
		sprite.texture = SKIN_IDLE_TEXTURES[skin_id]
