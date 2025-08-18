extends Node2D

signal player_died(score, highscore)
signal game_paused

@onready var level_generator = $LevelGenerator
@onready var ground_sprite = $GroundSprite
@onready var parallax1 = $ParallaxBackground/ParallaxLayer
@onready var parallax2 = $ParallaxBackground/ParallaxLayer2
@onready var parallax3 = $ParallaxBackground/ParallaxLayer3
@onready var hud = $UILayer/HUD

var player_scene = preload("res://scenes/player.tscn")
var camera_scene = preload("res://scenes/game_camera.tscn")

var player: Player = null
var player_spawn_pos: Vector2
var camera = null
var viewport_size: Vector2

var score: int = 0
var highscore: int = 0
var save_file_path = "user://highscore.save"

var new_skin_unlocked = false

func _ready():
	viewport_size = get_viewport_rect().size

	player_spawn_pos.x = viewport_size.x / 2.0
	player_spawn_pos.y = viewport_size.y - 130

	ground_sprite.global_position.x = viewport_size.x / 2.0
	ground_sprite.global_position.y = viewport_size.y
	
	setup_parallax_layer(parallax1)
	setup_parallax_layer(parallax2)
	setup_parallax_layer(parallax3)
	
	load_score()
	hud.set_score(0)
	hud.visible = false
	
	hud.game_paused.connect(_on_game_paused)
	
	
func _process(_delta):
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	elif Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()

	if player :
		var new_score = int(viewport_size.y - player.global_position.y)
		if new_score > score:
			score = new_score
			hud.set_score(score)
	
func get_parallax_sprite_scele(parallax_sprite: Sprite2D):
	var parallax_texture = parallax_sprite.get_texture()
	var parallax_texture_width = parallax_texture.get_width()
	var viewp_scale = viewport_size.x / parallax_texture_width
	
	var result = Vector2(viewp_scale, viewp_scale)
	return result 
	
func setup_parallax_layer(parallax_layer: ParallaxLayer):
	var parallax_sprite = parallax_layer.find_child("Sprite2D")
	if parallax_sprite:
		parallax_sprite.scale = get_parallax_sprite_scele(parallax_sprite)
		var motion_mirr_y = parallax_sprite.scale.y * parallax_sprite.get_texture().get_height()
		parallax_layer.motion_mirroring.y = motion_mirr_y
		
func new_game():
	reset_game()
	score = 0
	
	player = player_scene.instantiate()
	player.global_position = player_spawn_pos
	player.died.connect(_on_player_died)
	add_child(player)
	
	if new_skin_unlocked:
		player.use_new_skin()
		
	camera = camera_scene.instantiate()
	camera.setup_camera(player)
	add_child(camera)

	if player:
		level_generator.setup(player)
		level_generator.start_generation()
	
	hud.visible = true

func _on_player_died():
	if score > highscore:
		highscore = score
		save_score()
	
	hud.visible = false
	player_died.emit(score, highscore)

func reset_game():
	hud.set_score(0)
	level_generator.reset_level()
	hud.visible = false
	
	if player:
		player.queue_free()
		player = null
		level_generator.player = null

	if camera:
		camera.queue_free()
		camera = null
		

func save_score():
	var file = FileAccess.open(save_file_path, FileAccess.WRITE)
	file.store_var(highscore)
	file.close()
	
func load_score():
	if FileAccess.file_exists(save_file_path):
		var file = FileAccess.open(save_file_path, FileAccess.READ)
		highscore = file.get_var()
		file.close()
	else:
		highscore = 0

func _on_game_paused():
	game_paused.emit()
