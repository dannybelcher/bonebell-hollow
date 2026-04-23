extends StaticBody2D

var weapon_types = [
	"pickaxe",
	"hoe"
]

var tier: int = 0

func _handle_hit(character: Character) -> void:
	var i_data = character.selected_item.get_data()
	if i_data.category == "weapon" and i_data.weapon_type in weapon_types and i_data.weapon_tier >= tier:
		print("hit: " + name)
