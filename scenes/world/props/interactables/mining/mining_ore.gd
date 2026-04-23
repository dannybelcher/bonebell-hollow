extends StaticBody2D

var weapon_types = [
	"pickaxe",
	"hoe"
]

func _handle_hit(character: Character) -> void:
	var i_data = character.selected_item.get_data()
	if i_data.category == "weapon" and i_data.weapon_type in weapon_types:
		print("hit: " + name)
