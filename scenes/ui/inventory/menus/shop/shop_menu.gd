extends Control

@onready var sell: VBoxContainer = $VBoxContainer/PanelContainer/ScrollContainer/Sell
const SHOP_SLOT = preload("uid://buis6u3qgowgd")

var shop_data: Dictionary = {}

var purchases: Dictionary = {
	"daily": {},
	"weekly": {},
	"seasonal": {},
	"never": {}
}

const SHOP_DEFS_PATH  := "res://scenes/ui/inventory/menus/shop/shop_data/shop_data.json"
const SHOP_STATE_PATH := "res://resources/saves/save_1/shop_state.json"

func _ready() -> void:
	visible = false
	TimeManager.day_changed.connect(_on_day_changed)
	TimeManager.week_change.connect(_on_week_changed)
	TimeManager.season_changed.connect(_on_season_changed)

func initialize(shop_id: String) -> bool:
	load_shop_by_id(shop_id)

	if shop_data.is_empty():
		push_error("Shop not found: " + shop_id)
		return false

	if not is_shop_open():
		return false

	var inventory = generate_inventory()
	populate_shop(inventory)

	visible = true
	GameManager.pause(true)
	return true

func _on_day_changed(_new_day: int) -> void:
	_wipe_bucket_all_shops("daily")

func _on_week_changed(_new_week: int) -> void:
	_wipe_bucket_all_shops("weekly")

func _on_season_changed(_new_season: int) -> void:
	_wipe_bucket_all_shops("seasonal")

func _wipe_bucket_all_shops(bucket: String) -> void:
	var all_state := _load_state_file()

	for shop_id in all_state.keys():
		var shop_purchases = all_state[shop_id]
		if typeof(shop_purchases) == TYPE_DICTIONARY:
			if shop_purchases.has(bucket):
				shop_purchases[bucket] = {}
			var cache_key = "_rotating_cache_" + bucket
			if shop_purchases.has(cache_key):
				shop_purchases.erase(cache_key)

	if shop_data.has("id"):
		purchases[bucket] = {}

	_write_state_file(all_state)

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
	var default := { "daily": {}, "weekly": {}, "seasonal": {}, "never": {} }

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

func _is_in_season(entry: Dictionary) -> bool:
	if not entry.has("season"):
		return true

	var current_season_index: int = int(TimeManager.current_season)
	var seasons_raw = entry["season"]

	var seasons: Array = []
	for s in seasons_raw:
		seasons.append(int(s))

	return current_season_index in seasons

func generate_inventory() -> Array:
	var result: Array = []

	if not shop_data.has("inventory"):
		return result

	var inv: Dictionary = shop_data["inventory"]

	if inv.has("static"):
		var static_inv: Dictionary = inv["static"]

		for restock_bucket in static_inv.keys():
			var bucket_items: Dictionary = static_inv[restock_bucket]

			for item_id in bucket_items.keys():
				var entry: Dictionary = bucket_items[item_id]

				if not _is_in_season(entry):
					continue

				var base_qty: int = int(entry.get("quantity", 1))
				_add_item(result, item_id, base_qty, restock_bucket)

	if inv.has("rotating"):
		var rotating_inv: Dictionary = inv["rotating"]

		for restock_bucket in rotating_inv.keys():
			var bucket_items: Dictionary = rotating_inv[restock_bucket]

			var selected := _get_or_roll_rotating(restock_bucket, bucket_items)

			for item_id in selected.keys():
				var qty: int = selected[item_id]
				_add_item(result, item_id, qty, restock_bucket)

	return result

func _get_or_roll_rotating(bucket: String, bucket_items: Dictionary) -> Dictionary:
	var cache_key := "_rotating_cache_" + bucket

	if purchases.has(cache_key) and typeof(purchases[cache_key]) == TYPE_DICTIONARY:
		if purchases[cache_key].size() > 0:
			return purchases[cache_key]

	var period_seed: int
	match bucket:
		"daily":    period_seed = hash(shop_data["id"] + "_d" + str(TimeManager.current_day))
		"weekly":   period_seed = hash(shop_data["id"] + "_w" + str(TimeManager.current_week))
		"seasonal": period_seed = hash(shop_data["id"] + "_s" + str(TimeManager.current_season))
		_:          period_seed = hash(shop_data["id"] + bucket)

	var rng := RandomNumberGenerator.new()
	rng.seed = period_seed

	var selection: Dictionary = {}

	for item_id in bucket_items.keys():
		var entry: Dictionary = bucket_items[item_id]

		if not _is_in_season(entry):
			continue

		var appear_chance: float = float(entry.get("chance", 50))
		if rng.randf() * 100.0 > appear_chance:
			continue

		var quantities = entry.get("quantity", [1])
		var chances    = entry.get("quantity_chance", [])
		var qty: int   = _weighted_pick(rng, quantities, chances)

		selection[item_id] = qty

	purchases[cache_key] = selection
	save_shop_data()

	return selection

func _weighted_pick(rng: RandomNumberGenerator, values: Array, weights: Array) -> int:
	if values.is_empty():
		return 1
	if weights.size() != values.size():
		return int(values[0])

	var total: float = 0.0
	for w in weights:
		total += float(w)

	var roll := rng.randf() * total
	var cumulative: float = 0.0
	for i in range(values.size()):
		cumulative += float(weights[i])
		if roll <= cumulative:
			return int(values[i])

	return int(values[-1])

func _add_item(result: Array, item_id: String, base_qty: int, restock_type: String) -> void:
	var bucket: Dictionary = purchases.get(restock_type, {})
	var bought: int = int(bucket.get(item_id, 0))
	var remaining: int = base_qty - bought

	if remaining <= 0:
		return

	for entry in result:
		if entry["item"] == item_id:
			entry["quantity"] += remaining
			entry["restock"] = _merge_restock(entry["restock"], restock_type)
			return

	result.append({
		"item": item_id,
		"quantity": remaining,
		"restock": restock_type
	})
	
func _merge_restock(a: String, b: String) -> String:
	var priority = ["daily", "weekly", "seasonal", "never"]
	return a if priority.find(a) < priority.find(b) else b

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

func populate_shop(inventory: Array) -> void:
	for child in sell.get_children():
		child.queue_free()

	for entry in inventory:
		var item_id  = entry["item"]
		var quantity = entry.get("quantity", 99)
		var restock  = entry.get("restock", "daily")

		var instance = ItemDatabase.create_instance(item_id)
		if instance == null:
			push_error("Invalid item: " + item_id)
			continue

		var slot = SHOP_SLOT.instantiate()
		slot.item = instance
		slot.icon = instance.get_icon()
		slot.text = instance.get_name() + " x" + str(quantity)

		slot.set_meta("item_id", item_id)
		slot.set_meta("quantity", quantity)
		slot.set_meta("restock", restock)

		sell.add_child(slot)

func add_item(item: ItemInstance, slot: Node) -> void:
	print(0)
	if item == null:
		print(.5)
		return

	var item_id: String  = item.id
	var restock: String  = slot.get_meta("restock", "daily")

	var success = InventoryManager.add_item(item)
	if not success:
		print(1)
		return

	if not purchases.has(restock):
		print(2)
		purchases[restock] = {}

	purchases[restock][item_id] = int(purchases[restock].get(item_id, 0)) + 1

	var quantity: int = slot.get_meta("quantity") - 1
	slot.set_meta("quantity", quantity)
	slot.text = item.get_name() + " x" + str(quantity)

	if quantity <= 0:
		print(3)
		slot.queue_free()
	print(4)
	save_shop_data()

func sell_item(inventory: String, index: int, amount: int = 1) -> void:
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

func save_shop_data() -> void:
	var all_state := _load_state_file()
	all_state[shop_data["id"]] = purchases
	_write_state_file(all_state)

func close_shop() -> void:
	visible = false
	GameManager.pause(false)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use") and visible:
		close_shop()
