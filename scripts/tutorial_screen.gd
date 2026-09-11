extends "res://scripts/base_screen.gd"

@onready var tip1 = $Box/Tip1

func _ready():
	super._ready()
	var os_name = OS.get_name()
	if os_name == "Android" || os_name == "iOS":
		tip1.text = "Tilt your phone left and right to move."
	else:
		tip1.text = "Use A / D or the arrow keys to move."
