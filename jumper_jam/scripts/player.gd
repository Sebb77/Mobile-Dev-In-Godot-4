extends CharacterBody2D
class_name Player

signal died

@export var speed = 300.0
@export var gravity = 15.0
@export var jump_velocity = -800

@onready var animator = $AnimationPlayer
@onready var collShape = $CollisionShape2D
@onready var sprite = $Sprite2D

var viewport_size
var max_fall_velocity = 1000.0

var use_accelerometer = false
var accelerometer_speed = 130

var dead = false

var skin_jump = "jump"
var skin_fall = "fall"

func _ready():
	viewport_size = get_viewport_rect().size

	var os_name = OS.get_name()
	if os_name == 'Android' || os_name == 'iOS':
		use_accelerometer = true;
	
func _process(_delta):
	if velocity.y > 0:
		if animator.current_animation != skin_fall:
			animator.play(skin_fall)
	elif velocity.y < 0:
		if animator.current_animation != skin_jump:
			animator.play(skin_jump)

func _physics_process(_delta):
	velocity.y += gravity
	if velocity.y >= max_fall_velocity:
		velocity.y = max_fall_velocity

	if !dead:
		if use_accelerometer:
			var mobileInput = Input.get_accelerometer()
			velocity.x = mobileInput.x * accelerometer_speed
		else:
			var direction = Input.get_axis("move_left", "move_right")
			if direction:
				velocity.x = direction * speed
			else:
				velocity.x = move_toward(velocity.x, 0, speed) # we ccan do speed / a number so to make the player slide, e.g. sppeed / 100
	
	move_and_slide()

	# make the player teleport to the other side if he reaches the edge of the screen
	var margin = 20
	if global_position.x > viewport_size.x + margin:
		global_position.x = -margin
	elif global_position.x < -margin:
		global_position.x = viewport_size.x + margin

func jump():
	velocity.y = jump_velocity
	SoundFX.play("Jump")

func _on_visible_on_screen_notifier_2d_screen_exited():
	die()

func die():
	if !dead:
		collShape.set_deferred("disabled", true)
		dead = true
		died.emit()
		SoundFX.play("Fall")

func use_new_skin():
	skin_jump = "jump_red"
	skin_fall = "fall_red"
	
	if sprite:
		sprite.texture = preload("res://assets/textures/character/Skin2Idle.png")
