extends CharacterBody2D
class_name Player

@export var speed = 300.0
@export var gravity = 15.0
@export var jump_velocity = -800

@onready var animator = $AnimationPlayer

var viewport_size
var max_fall_velocity = 1000.0

func _ready():
	viewport_size = get_viewport_rect().size

func _process(_delta):
	if velocity.y > 0:
		if animator.current_animation != "fall":
			animator.play("fall")
	elif velocity.y < 0:
		if animator.current_animation != "jump":
			animator.play("jump")

func _physics_process(_delta):
	velocity.y += gravity
	if velocity.y >= max_fall_velocity:
		velocity.y = max_fall_velocity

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
