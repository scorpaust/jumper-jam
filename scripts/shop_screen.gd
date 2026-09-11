extends "res://scripts/base_screen.gd"

@onready var skin_cards = {
	2: $Box/ShopSkin2,
	3: $Box/ShopSkin3,
	4: $Box/ShopSkin4,
	5: $Box/ShopSkin5,
}

func refresh(unlocked_skins: Dictionary, equipped_skin: int):
	for skin_id in skin_cards.keys():
		var label = skin_cards[skin_id].get_node("Label")
		if equipped_skin == skin_id:
			label.text = "EQUIPPED"
		elif unlocked_skins.has(skin_id):
			label.text = "SELECT"
		else:
			label.text = "BUY"
