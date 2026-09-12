extends Node

@onready var game = $Game
@onready var screens = $Screens
@onready var iap_manager = $IAPManager

var game_in_progress: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	SoundFx.play("Title")
	DisplayServer.window_set_window_event_callback(_on_window_event)
	screens.start_game.connect(_on_screens_start_game, CONNECT_PERSIST)
	screens.delete_level.connect(_on_screens_delete_level, CONNECT_PERSIST)
	game.player_died.connect(_on_game_player_died, CONNECT_PERSIST)
	game.pause_game.connect(_on_game_pause_game, CONNECT_PERSIST)
	
	#IAP Signals
	iap_manager.skin_unlocked.connect(_on_iap_manager_skin_unlocked)
	iap_manager.purchases_reset.connect(_on_iap_manager_purchases_reset)
	screens.skin_card_pressed.connect(_on_screens_skin_card_pressed)
	screens.shop_opened.connect(_on_screens_shop_opened)
	screens.reset_purchases.connect(_on_screens_reset_purchases)

func _on_screens_skin_card_pressed(skin_id: int):
	if game.unlocked_skins.has(skin_id):
		game.equip_skin(skin_id)
	else:
		iap_manager.purchase_skin(skin_id)
	screens.refresh_shop(game.unlocked_skins, game.equipped_skin)

func _on_screens_shop_opened():
	screens.refresh_shop(game.unlocked_skins, game.equipped_skin)

func _on_iap_manager_skin_unlocked(skin_id: int, equip: bool):
	game.unlock_skin(skin_id)
	if equip:
		game.equip_skin(skin_id)
	screens.refresh_shop(game.unlocked_skins, game.equipped_skin)

func _on_iap_manager_purchases_reset():
	game.reset_skins()
	screens.refresh_shop(game.unlocked_skins, game.equipped_skin)

func _on_window_event(event):
	match event:
		DisplayServer.WINDOW_EVENT_FOCUS_IN:
			MyUtility.addLogMessage("Focus In")
		DisplayServer.WINDOW_EVENT_FOCUS_OUT:
			MyUtility.addLogMessage("Focus Out")
			if game_in_progress == true && !get_tree().paused:
				_on_game_pause_game()
		DisplayServer.WINDOW_EVENT_CLOSE_REQUEST:
			get_tree().quit()

func _on_game_pause_game():
	get_tree().paused = true
	SoundFx.stop_sound("Level")
	screens.pause_game()

func _on_game_player_died(score, highscore):
	game_in_progress = false
	SoundFx.stop_sound("Level")
	await (get_tree().create_timer(0.75).timeout)
	screens.game_over(score, highscore)
	
func _on_screens_start_game():
	game_in_progress = true
	SoundFx.stop_sound("Title")
	SoundFx.play("Level")
	game.new_game()

func _on_screens_delete_level():
	game_in_progress = false
	SoundFx.stop_sound("Level")
	game.reset_game()

func _on_screens_reset_purchases():
	iap_manager.reset_purchases()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
