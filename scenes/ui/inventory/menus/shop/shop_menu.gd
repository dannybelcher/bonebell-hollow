extends Control

@onready var sell: VBoxContainer = $VBoxContainer/PanelContainer/ScrollContainer/Sell
const SHOP_SLOT = preload("uid://buis6u3qgowgd")

var shop_data: Dictionary = {}

func _ready() -> void:
	visible = false
	
func initialize(shop_id: String) -> bool:
	load_shop_by_id(shop_id)

	if shop_data.is_empty():
		push_error("Shop not found: " + shop_id)
		return false

	if not is_shop_open():
		print("Shop is closed")
		return false

	var inventory = generate_inventory()
	populate_shop(inventory)
	
	visible = true
	GameManager.pause(true)

	return true

func load_shop_by_id(shop_id: String) -> void:
	var path := "res://scenes/ui/inventory/menus/shop/shop_data/shop_data.json"

	var data := load_json(path)

	if not data.has("shops"):
		push_error("No shops array in JSON")
		return

	for shop in data["shops"]:
		if shop.has("id") and shop["id"] == shop_id:
			shop_data = shop
			
			return

	push_error("Shop ID not found: " + shop_id)

func load_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Failed to open file: " + path)
		return {}

	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Invalid JSON: " + path)
		return {}

	return parsed

func generate_inventory() -> Array:
	var result: Array = []

	if not shop_data.has("inventory"):
		return result

	var inv = shop_data["inventory"]

	if inv.has("static"):
		for entry in inv["static"]:
			result.append(entry)

	if inv.has("seasonal"):
		for entry in inv["seasonal"]:
			if is_in_season(entry):
				result.append(entry)

	if inv.has("weekly"):
		for entry in inv["weekly"]:
			if is_weekly_available(entry):
				result.append(entry)

	return result

func is_in_season(entry: Dictionary) -> bool:
	if not entry.has("season"):
		return true

	var current_season := TimeManager.get_season_name().to_lower()
	return entry["season"].to_lower() == current_season

func is_weekly_available(entry: Dictionary) -> bool:
	var week := TimeManager.current_week
	var seed := hash(entry["item"] + str(week))

	var rng := RandomNumberGenerator.new()
	rng.seed = seed

	return rng.randf() > 0.5

func is_shop_open() -> bool:
	if not shop_data.has("hours"):
		return true

	var day_index := TimeManager.current_day - 1

	var hours = shop_data["hours"][day_index]

	if hours["open"] == null or hours["close"] == null:
		return false

	var current_time := TimeManager.get_time_as_string()

	return time_in_range(current_time, hours["open"], hours["close"])

func time_in_range(current: String, open: String, close: String) -> bool:
	var current_minutes := parse_time(current)
	var open_minutes := parse_time(open)
	var close_minutes := parse_time(close)

	return current_minutes >= open_minutes and current_minutes <= close_minutes

func parse_time(t: String) -> int:
	return TimeManager._parse_time_to_minutes(t)

func populate_shop(inventory: Array) -> void:
	for child in sell.get_children():
		child.queue_free()

	for entry in inventory:
		var item_id = entry["item"]
		var quantity = entry.get("quantity", 99)

		var instance = ItemDatabase.create_instance(item_id)
		if instance == null:
			push_error("Invalid item: " + item_id)
			continue

		var slot = SHOP_SLOT.instantiate()

		slot.text = instance.get_name() + " x" + str(quantity)
		slot.item = instance
		slot.set_meta("item_id", item_id)
		slot.set_meta("quantity", quantity)

		sell.add_child(slot)

func close_shop():
	visible = false
	GameManager.pause(false)
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use") and visible:
		close_shop()

func add_item(item: ItemInstance, slot: Node):
	if item == null:
		return
	
	var single = ItemDatabase.create_instance(item.id)
	single.quantity = 1

	var success = InventoryManager.add_item(single)

	if success:
		var quantity = slot.get_meta("quantity")
		quantity -= 1
		slot.set_meta("quantity", quantity)

		slot.text = item.get_name() + " x" + str(quantity)

		if quantity <= 0:
			slot.queue_free()

func sell_item(inventory: String, index: int, amount: int = 1):
	var slots = InventoryManager._get_slots(inventory)

	if index < 0 or index >= slots.size():
		return

	var item = slots[index]
	if item == null or not item.get_data().category in shop_data["buy_categories"]:
		return

	var sell_price = get_sell_price(item)
	
	amount = min(amount, item.quantity)

	InventoryManager.add_gold(sell_price * amount)
	InventoryManager.remove_item_at(inventory, index, amount)

func get_sell_price(item: ItemInstance) -> int:
	var data = item.get_data()
	if data == null:
		return 1
	return int(data.value * 0.5)
