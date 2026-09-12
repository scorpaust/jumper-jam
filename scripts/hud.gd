extends Control

signal pause_game

@onready var top_bar = $TopBar
@onready var top_bar_bg = $TopBarBG
@onready var score_label = $TopBar/ScoreLabel

# Called when the node enters the scene tree for the first time.
func _ready():
	var os_name = OS.get_name()
	if os_name == "Android" || os_name == "iOS":
		var safe_area = DisplayServer.get_display_safe_area()
		var safe_area_top = safe_area.position.y

		# get_display_safe_area() is in real window pixels, but this Control
		# is laid out in the stretched canvas' logical units, so convert
		# using the same scale factor Godot uses to stretch the canvas.
		var window_width = DisplayServer.window_get_size().x
		var canvas_width = get_viewport().get_visible_rect().size.x
		if canvas_width > 0 and window_width > 0:
			safe_area_top = safe_area_top / (window_width / canvas_width)

		top_bar.position.y += safe_area_top
		var margin = 10
		top_bar_bg.size.y += safe_area_top + margin

		print("Safe area (raw px): " + str(safe_area))
		print("Window size: " + str(DisplayServer.window_get_size()))
		print("Canvas size: " + str(get_viewport().get_visible_rect().size))
		print("safe_area_top (converted): " + str(safe_area_top))
		print("top bar pos: " + str(top_bar.position))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_pause_button_pressed():
	SoundFx.play("Click")
	pause_game.emit()

func set_score(new_score: int):
	score_label.text = str(new_score)
