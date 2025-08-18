extends CanvasLayer

signal start_game
signal delete_level
signal new_skin_purchased

@onready var console = $Debug/ConsoleLog
@onready var title_screen = $TitleScreen
@onready var pause_screen = $PauseScreen
@onready var game_over_screen = $GameOverScreen
@onready var shop_screen = $ShopScreen
@onready var go_score_label = $GameOverScreen/BlackBG/Box/ScoreLabel
@onready var go_highscore_label = $GameOverScreen/BlackBG/Box/BestLabel

var current_screen = null

func _ready():
	console.visible = false 

	register_buttons()
	change_screen(title_screen)
	
func _process(_delta):
	pass

func _on_toggle_console_pressed():
	console.visible = !console.visible

func register_buttons():
	var buttons = get_tree().get_nodes_in_group("buttons")
	
	if buttons.size() > 0:
		for button in buttons:
			if button is ScreenButton:
				button.clicked.connect(_on_button_pressed)
		

func _on_button_pressed(button):
	SoundFX.play("Click")
	match button.name:
		"TitlePlay":
			await change_screen(null)
			start_game.emit()
			
		"PauseRestart", "GameOverRestart":
			await change_screen(null)
			start_game.emit()
			if get_tree().paused:
				get_tree().paused = false

		"PauseMenu", "GameOverMenu":
			change_screen(title_screen)
			delete_level.emit()
			if get_tree().paused:
				get_tree().paused = false
				
		"PauseClose":
			await change_screen(null)
			get_tree().paused = false
			
		"ShopClose":
			await change_screen(title_screen)
			
		"TitleShop":
			await change_screen(shop_screen)
			
		"ShopNewSkin":
			new_skin_purchased.emit()
			await change_screen(title_screen)
			
func change_screen(new_screen):
	if current_screen:
		var dis_tween = current_screen.disappear()
		await(dis_tween.finished)
		current_screen.visible = false

	current_screen = new_screen
	if current_screen:
		var dis_tween = current_screen.appear()
		await(dis_tween.finished)
		get_tree().call_group("buttons", "set_disabled", false)

func game_over(score, highscore):
	go_score_label.text = "Score: " + str(score)
	go_highscore_label.text = "Best: " + str(highscore)	
	change_screen(game_over_screen)

func pause_game():
	change_screen(pause_screen)
