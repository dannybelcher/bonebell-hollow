extends StaticBody2D

var weapon_types = [
	"pickaxe",
	"hoe"
]

var tier: int = 0
var health: int = 10

func _handle_hit(character: Character) -> void:
	var i_data = character.selected_item
	if i_data.get_data().category == "weapon" and i_data.get_data().weapon_type in weapon_types and i_data.get_data().weapon_tier >= tier:
		print("hit: " + name)
		health -= i_data.get_damage()
		if health <= 0:
			print("destoyed")
			queue_free()
