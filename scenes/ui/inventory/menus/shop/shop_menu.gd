extends Control

@onready var sell: VBoxContainer = $VBoxContainer/PanelContainer/ScrollContainer/Sell
const SHOP_SLOT = preload("uid://buis6u3qgowgd")

var shop_data: Dictionary = {}

var purchases: Dictionary = {
	"daily": {},
	"weekly": {},
	"seasonal": {},
	"yearly": {},
	"never": {}
}

const SHOP_DEFS_PATH  := "res://scenes/ui/inventory/menus/shop/shop_data/shop_data.json"
const SHOP_STATE_PATH := "res://resources/saves/save_1/shop_state.json"

# --------------------------------------------------
# INIT
# --------------------------------------------------

func _ready() -> void:
	visible = false
	TimeManager.day_changed.connect(_on_day_changed)
	TimeManager.week_change.connect(_on_week_changed)
	TimeManager.season_changed.connect(_on_season_changed)
	TimeManager.year_changed.connect(_on_year_changed)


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

# --------------------------------------------------
# TIME SIGNAL HANDLERS
# --------------------------------------------------

func _on_day_changed(_new_day: int) -> void:
	_wipe_bucket_all_shops("daily")

func _on_week_changed(_new_week: int) -> void:
	_wipe_bucket_all_shops("weekly")

func _on_season_changed(_new_season: int) -> void:
	_wipe_bucket_all_shops("seasonal")

func _on_year_changed(_new_year: int) -> void:
	_wipe_bucket_all_shops("yearly")


func _wipe_bucket_all_shops(bucket: String) -> void:
	var all_state := _load_state_file()

	for shop_id in all_state.keys():
		var shop_purchases = all_state[shop_id]
		if typeof(shop_purchases) == TYPE_DICTIONARY and shop_purchases.has(bucket):
			shop_purchases[bucket] = {}

	# Also wipe in-memory if this shop is loaded
	if shop_data.has("id"):
		purchases[bucket] = {}

	_write_state_file(all_state)

# --------------------------------------------------
# LOAD
# --------------------------------------------------

func load_shop_by_id(shop_id: String) -> void:
	var data := load_json(SHOP_DEFS_PATH)

	if not data.has("shops"):
		push_error("No shops key in JSON")
		return

	var shops: Dictionary = data["shops"]

	if not shops.has(shop_id):
		push_error("Shop ID not found: " + shop_id)
		return

	shop_data = shops[shop_id]
	shop_data["id"] = shop_id
	purchases = load_purchases(shop_id)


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


func load_purchases(shop_id: String) -> Dictionary:
	var default := { "daily": {}, "weekly": {}, "seasonal": {}, "yearly": {}, "never": {} }

	var all_state := _load_state_file()
	var saved: Dictionary = all_state.get(shop_id, {})

	for key in default.keys():
		if not saved.has(key):
			saved[key] = {}

	return saved


func _load_state_file() -> Dictionary:
	var file := FileAccess.open(SHOP_STATE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


func _write_state_file(state: Dictionary) -> void:
	var file := FileAccess.open(SHOP_STATE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Failed to write shop_state.json")
		return
	file.store_string(JSON.stringify(state))

# --------------------------------------------------
# INVENTORY GENERATION
# --------------------------------------------------

func _get_restock_type(entry) -> String:
	if typeof(entry) == TYPE_DICTIONARY and entry.has("restock"):
		return entry["restock"].to_lower()
	return "daily"


func generate_inventory() -> Array:
	var result: Array = []

	if not shop_data.has("inventory"):
		return result

	var inv = shop_data["inventory"]

	if inv.has("static"):
		for item_id in inv["static"].keys():
			var entry = inv["static"][item_id]
			var qty := int(entry) if typeof(entry) != TYPE_DICTIONARY else int(entry.get("quantity", 1))
			var restock := _get_restock_type(entry)
			_add_item(result, item_id, qty, restock)

	if inv.has("seasonal"):
		for item_id in inv["seasonal"].keys():
			var entry = inv["seasonal"][item_id]
			if is_in_season(entry):
				var restock := _get_restock_type(entry)
				_add_item(result, item_id, int(entry.get("quantity", 1)), restock)

	if inv.has("weekly"):
		for item_id in inv["weekly"].keys():
			var entry = inv["weekly"][item_id]
			if is_weekly_available(item_id):
				var restock := _get_restock_type(entry)
				_add_item(result, item_id, int(entry.get("quantity", 1)), restock)

	return result


func _add_item(result: Array, item_id: String, base_qty: int, restock_type: String) -> void:
	var bucket: Dictionary = purchases.get(restock_type, {})
	var bought: int = int(bucket.get(item_id, 0))
	var remaining: int = base_qty - bought 

	if remaining <= 0:
		return

	result.append({
		"item": item_id,
		"quantity": remaining,
		"restock": restock_type
	})

# --------------------------------------------------
# SEASON / WEEK LOGIC
# --------------------------------------------------

func is_in_season(entry: Dictionary) -> bool:
	if not entry.has("season"):
		return true
	var current_season := TimeManager.get_season_name().to_lower()
	return entry["season"].to_lower() == current_season


func is_weekly_available(item_id: String) -> bool:
	var week := TimeManager.current_week
	var seed_val := hash(item_id + str(week))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	return rng.randf() > 0.5

# --------------------------------------------------
# SHOP OPENING HOURS
# --------------------------------------------------

func is_shop_open() -> bool:
	if not shop_data.has("hours"):
		return true

	var day_index := TimeManager.current_day - 1
	var hours = shop_data["hours"][day_index]

	if hours["open"] == null or hours["close"] == null:
		return false

	return time_in_range(TimeManager.get_time_as_string(), hours["open"], hours["close"])


func time_in_range(current: String, open: String, close: String) -> bool:
	return parse_time(current) >= parse_time(open) and parse_time(current) <= parse_time(close)


func parse_time(t: String) -> int:
	return TimeManager._parse_time_to_minutes(t)

# --------------------------------------------------
# UI
# --------------------------------------------------

func populate_shop(inventory: Array) -> void:
	for child in sell.get_children():
		child.queue_free()

	for entry in inventory:
		var item_id = entry["item"]
		var quantity = entry.get("quantity", 99)
		var restock = entry.get("restock", "daily")

		var instance = ItemDatabase.create_instance(item_id)
		if instance == null:
			push_error("Invalid item: " + item_id)
			continue

		var slot = SHOP_SLOT.instantiate()
		slot.text = instance.get_name() + " x" + str(quantity)
		slot.item = instance
		slot.icon = instance.get_icon()
		slot.set_meta("item_id", item_id)
		slot.set_meta("quantity", quantity)
		slot.set_meta("restock", restock)

		sell.add_child(slot)

# --------------------------------------------------
# BUY ITEM
# --------------------------------------------------

func add_item(item: ItemInstance, slot: Node):
	if item == null:
		return

	var item_id: String = item.id
	var restock: String = slot.get_meta("restock", "daily")

	var success = InventoryManager.add_item(item)
	if not success:
		return

	if not purchases.has(restock):
		purchases[restock] = {}

	purchases[restock][item_id] = int(purchases[restock].get(item_id, 0)) + 1

	var quantity: int = int(slot.get_meta("quantity")) - 1
	slot.set_meta("quantity", quantity)
	slot.text = item.get_name() + " x" + str(quantity)

	if quantity <= 0:
		slot.queue_free()

	save_shop_data()

# --------------------------------------------------
# SELL ITEM
# --------------------------------------------------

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

# --------------------------------------------------
# CLOSE / SAVE
# --------------------------------------------------

func close_shop():
	visible = false
	GameManager.pause(false)


func save_shop_data():
	var all_state := _load_state_file()
	all_state[shop_data["id"]] = purchases
	_write_state_file(all_state)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use") and visible:
		close_shop()
