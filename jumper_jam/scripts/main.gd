extends Node

signal game_paused

@onready var game = $Game
@onready var screens = $Screens
@onready var iap_manager = $IAPManager

var game_in_progress = false

func _ready():
	screens.start_game.connect(_on_screens_start_game)
	screens.delete_level.connect(_on_screens_delete_level)
	screens.new_skin_purchased.connect(_on_new_skin_purchased)
	game.player_died.connect(_on_game_player_died)
	game.game_paused.connect(_on_game_paused)
	iap_manager.new_skin_unlocked.connect(_iap_skin_unlocked)
	
	DisplayServer.window_set_window_event_callback(_on_windows_event)
	
func _on_screens_start_game():
	game_in_progress = true
	game.new_game()

func _on_game_player_died(score, highscore):
	game_in_progress = false
	await get_tree().create_timer(0.75).timeout
	screens.game_over(score, highscore)

func _on_screens_delete_level():
	game_in_progress = false
	game.reset_game()

func _on_game_paused():
	get_tree().paused = true
	screens.pause_game()

func _on_windows_event(event):
	match event:
		DisplayServer.WINDOW_EVENT_FOCUS_IN:
			print("in")
		DisplayServer.WINDOW_EVENT_FOCUS_OUT:
			if game_in_progress && !get_tree().paused:
				_on_game_paused()
		DisplayServer.WINDOW_EVENT_CLOSE_REQUEST:
			get_tree().quit()
	
func _on_new_skin_purchased():
	iap_manager.purchase_skin()
	
func _iap_skin_unlocked():
	if !game.new_skin_unlocked:
		game.new_skin_unlocked = true
	
