extends Control

signal game_paused

@onready var top_bar_bg = $TopBarBG
@onready var top_bar = $TopBar
@onready var score_label = $TopBar/Score

func _ready():
	var os_name = OS.get_name()
	if os_name == "Android" || os_name == "iOS":
		var safe_area = DisplayServer.get_display_safe_area()
		var safe_area_top = safe_area.position.y
		
		if os_name == "iOS":
			var screen_scale = DisplayServer.screen_get_scale()
			safe_area_top /= screen_scale
			MyUtility.add_log_msg("Screen scale: " + str(screen_scale))
			
		top_bar.position.y = safe_area_top
		var margin = 10
		top_bar_bg.size.y += safe_area_top + margin

		MyUtility.add_log_msg("Safe area: " + str(safe_area))
		MyUtility.add_log_msg("Window Size: " + str(DisplayServer.window_get_size()))
		MyUtility.add_log_msg("Safe area top: " + str(safe_area_top))
			
func _on_pause_button_pressed():
	SoundFX.play("Click")
	game_paused.emit()
	
func set_score(score_value):
	score_label.text = str(score_value)
