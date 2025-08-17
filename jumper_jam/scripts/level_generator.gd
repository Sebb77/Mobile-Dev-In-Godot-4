extends Node2D

var platform_scene = preload("res://scenes/platform.tscn")

@export var y_distance_bet_platforms = 100
@export var level_size = 50

@onready var platform_parent = $PlatformParent

var player
var viewport_size
var start_platform_y
var threshold_platforms = 6

var generated_platform_count = 0

func setup(_player: Player):
	if _player:
		player = _player
	
func _ready():
	viewport_size = get_viewport_rect().size
	start_platform_y = viewport_size.y - (y_distance_bet_platforms * 2)
	generated_platform_count = 0

func _process(_delta):
	if player:
		var py = player.global_position.y
		var end_of_level_pos = start_platform_y - (generated_platform_count * y_distance_bet_platforms)
		var threshold = end_of_level_pos + (y_distance_bet_platforms * threshold_platforms)
		if py <= threshold:
			generate_level(end_of_level_pos, false)	

func start_generation():
	generate_level(start_platform_y, true)
	
func generate_level(start_y: float, generate_ground: bool):
	# Generate the ground
	var platform_width = 136
	var ground_y_offset = 62

	if generate_ground:
		var ground_platform_count = (viewport_size.x / platform_width) + 1

		for i in range(ground_platform_count):
			create_patform(Vector2((i * platform_width), viewport_size.y - ground_y_offset))

	# Generate the rest of the level
	var max_x_position = viewport_size.x - platform_width
	for i in range(level_size):
		var rand_x = randf_range(0, max_x_position)
		var location:Vector2 = Vector2.ZERO
		
		location.x = rand_x
		location.y = start_y - (y_distance_bet_platforms * i)
		
		create_patform(location)
		
		generated_platform_count += 1

func create_patform(location: Vector2):
	var platform = platform_scene.instantiate()
	platform.global_position = location
	platform_parent.add_child(platform)
	return platform

func reset_level():
	generated_platform_count = 0
	for platform in platform_parent.get_children():
		if platform is Platform:
			platform.queue_free()
