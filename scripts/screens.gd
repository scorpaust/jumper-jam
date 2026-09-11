extends CanvasLayer

signal start_game
signal delete_level
signal skin_card_pressed(skin_id: int)
signal shop_opened
signal reset_purchases

@onready var title_screen = $TitleScreen
@onready var pause_screen = $PauseScreen
@onready var game_over_screen = $GameOverScreen
@onready var game_over_score_label = $GameOverScreen/Box/ScoreLabel
@onready var game_over_highscore_label = $GameOverScreen/Box/HighScoreLabel
@onready var shop_screen = $ShopScreen
@onready var tutorial_screen = $TutorialScreen

var current_screen = null

var tutorial_seen_path = "user://tutorial_seen.save"

func _ready():
	register_buttons()

func register_buttons():
	var buttons = get_tree().get_nodes_in_group("buttons")
	change_screen(title_screen)
	if buttons.size() > 0:
		for button in buttons:
			if button is ScreenButton:
				button.clicked.connect(_on_button_pressed, CONNECT_PERSIST)

func _on_button_pressed(button):
	SoundFx.play("Click")
	match button.name:
		"TitlePlay":
			if !FileAccess.file_exists(tutorial_seen_path):
				change_screen(tutorial_screen)
			else:
				change_screen(null)
				await(get_tree().create_timer(0.5).timeout)
				start_game.emit()
		"TutorialGotIt":
			var file = FileAccess.open(tutorial_seen_path, FileAccess.WRITE)
			file.store_var(true)
			file.close()
			change_screen(null)
			await(get_tree().create_timer(0.5).timeout)
			start_game.emit()
		"TitleShop":
			change_screen(shop_screen)
			shop_opened.emit()
		"PauseRetry":
			change_screen(null)
			await(get_tree().create_timer(0.75).timeout)
			get_tree().paused = false 
			start_game.emit()
		"PauseBack":
			change_screen(title_screen)
			get_tree().paused = false 
			#SoundFx.stop_sound("Level")
			SoundFx.play("Title")
			delete_level.emit()
		"PauseRateUs":
			rate_app()
		"PauseClose":
			change_screen(null)
			await(get_tree().create_timer(0.75).timeout)
			get_tree().paused = false 
			SoundFx.play("Level")
		"GameOverRetry":
			change_screen(null)
			await(get_tree().create_timer(0.5).timeout)
			start_game.emit()
		"GameOverBack":
			change_screen(title_screen)
			SoundFx.play("Title")
			delete_level.emit()
		"ShopBack":
			change_screen(title_screen)
		"ShopSkin2":
			skin_card_pressed.emit(2)
		"ShopSkin3":
			skin_card_pressed.emit(3)
		"ShopSkin4":
			skin_card_pressed.emit(4)
		"ShopSkin5":
			skin_card_pressed.emit(5)
		"ShopResetPurchases":
			reset_purchases.emit()

func _process(delta):
	pass

func change_screen(new_screen):
	if current_screen != null:
		var disappear_tween = current_screen.disappear()
		await(disappear_tween.finished)
		current_screen.visible = false
	current_screen = new_screen
	if current_screen != null:
		var appear_tween = current_screen.appear()
		await(appear_tween.finished)
		get_tree().call_group("buttons", "set_disabled", false)

func game_over(score, highscore):
	game_over_score_label.text = "Score: " + str(score)
	game_over_highscore_label.text = "Best: " + str(highscore)
	change_screen(game_over_screen)

func pause_game():
	change_screen(pause_screen)

func refresh_shop(unlocked_skins: Dictionary, equipped_skin: int):
	shop_screen.refresh(unlocked_skins, equipped_skin)

func rate_app():
	var package_name = "com.dinismcosta.jumperjam"
	if OS.get_name() == "Android":
		if OS.shell_open("market://details?id=" + package_name) != OK:
			OS.shell_open("https://play.google.com/store/apps/details?id=" + package_name)
	else:
		OS.shell_open("https://play.google.com/store/apps/details?id=" + package_name)
	
