extends Button

var item: ItemInstance

func _on_pressed() -> void:
	get_tree().get_first_node_in_group("shop").add_item(item, self)
