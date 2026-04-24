extends Node

signal inventory_changed
signal use_item(item: ItemInstance)
signal gold_changed

const SAVE_FILE = "inventory_saved_data.json"

var hotbar_size:   int   = 0
var backpack_size: int   = 0
var hotbar_inventory:   Array = []
var backpack_inventory: Array = []
var _drag_source: String = ""
var _drag_index:  int    = -1
var active_hotbar_slot: int = 0
var is_open: bool = false
var backpack_level: int = 1
var gold: int = 300

func initialize(h_size: int, b_size: int) -> void:
	GameManager.save_game.connect(save)

	hotbar_size   = h_size
	backpack_size = b_size

	if hotbar_inventory.size() != hotbar_size:
		hotbar_inventory = _empty_slots(hotbar_size)
	if backpack_inventory.size() != backpack_size:
		backpack_inventory = _empty_slots(backpack_size)
	load_data()

func add_item(instance: ItemInstance) -> bool:
	var remaining = instance.quantity

	remaining = _stack_into(hotbar_inventory,   instance, remaining)
	remaining = _stack_into(backpack_inventory, instance, remaining)

	if remaining > 0:
		remaining = _place_in_empty(hotbar_inventory,   instance, remaining)
	if remaining > 0:
		remaining = _place_in_empty(backpack_inventory, instance, remaining)

	if remaining > 0:
		push_warning("InventoryManager: inventory full, could not add %d x %s" % [remaining, instance.id])
		instance.quantity = remaining
		return false

	inventory_changed.emit()
	return true

func remove_item_at(inventory: String, index: int, amount: int = 1) -> void:
	var slots = _get_slots(inventory)
	if index < 0 or index >= slots.size() or slots[index] == null:
		return
	slots[index].quantity -= amount
	if slots[index].quantity <= 0:
		slots[index] = null
	inventory_changed.emit()

func swap_slots(from_inv: String, from_idx: int, to_inv: String, to_idx: int) -> void:
	var from_slots = _get_slots(from_inv)
	var to_slots   = _get_slots(to_inv)
	var from_item  = from_slots[from_idx]
	var to_item    = to_slots[to_idx]

	if from_item != null and to_item != null and _can_stack(from_item, to_item):
		var space    = _get_stack_size(to_item) - to_item.quantity
		var transfer = min(space, from_item.quantity)
		to_item.quantity   += transfer
		from_item.quantity -= transfer
		if from_item.quantity <= 0:
			from_slots[from_idx] = null
		inventory_changed.emit()
		return

	from_slots[from_idx] = to_item
	to_slots[to_idx]     = from_item
	inventory_changed.emit()

func begin_drag(inventory: String, index: int, half_stack: bool = false) -> ItemInstance:
	var slots = _get_slots(inventory)
	if index < 0 or index >= slots.size() or slots[index] == null:
		return null

	_drag_source = inventory
	_drag_index  = index

	if half_stack and slots[index].quantity > 1:
		var split_amount       = slots[index].quantity / 2
		var dragged            = _clone_instance(slots[index])
		dragged.quantity       = split_amount
		slots[index].quantity -= split_amount
		inventory_changed.emit()
		return dragged
	else:
		var dragged  = slots[index]
		slots[index] = null
		inventory_changed.emit()
		return dragged

func drop_drag(dragged: ItemInstance, to_inv: String, to_idx: int) -> ItemInstance:
	if dragged == null:
		return null

	var to_slots  = _get_slots(to_inv)
	var to_item   = to_slots[to_idx]

	var drop_amount = dragged.quantity

	if to_item == null:
		if drop_amount < dragged.quantity:
			var placed      = _clone_instance(dragged)
			placed.quantity = drop_amount
			to_slots[to_idx] = placed
			dragged.quantity -= drop_amount
		else:
			to_slots[to_idx] = dragged
			dragged = null
	elif _can_stack(dragged, to_item):
		var space    = _get_stack_size(to_item) - to_item.quantity
		var transfer = min(space, drop_amount)
		to_item.quantity  += transfer
		dragged.quantity  -= transfer
		if dragged.quantity > 0:
			add_item(dragged)
			dragged = null
	else:
		to_slots[to_idx] = dragged
		dragged = to_item
		inventory_changed.emit()
		return dragged

	if dragged == null or dragged.quantity <= 0:
		_drag_source = ""
		_drag_index  = -1
		inventory_changed.emit()
		return null

	inventory_changed.emit()
	return dragged

func cancel_drag(dragged: ItemInstance) -> void:
	if dragged == null:
		return
	var from_slots = _get_slots(_drag_source)
	if _drag_index >= 0 and from_slots[_drag_index] == null:
		from_slots[_drag_index] = dragged
	else:
		add_item(dragged)
	_drag_source = ""
	_drag_index  = -1
	inventory_changed.emit()

func set_active_hotbar_slot(index: int) -> void:
	active_hotbar_slot = clamp(index, 0, max(hotbar_size - 1, 0))
	inventory_changed.emit()
	GameManager.get_player().selected_item = get_active_item()
	
func get_active_item() -> ItemInstance:
	if hotbar_inventory.is_empty():
		return null
	return hotbar_inventory[active_hotbar_slot]

func use_active_item() -> void:
	if get_active_item() == null:
		return

	get_active_item().use(GameManager.get_player())

func equip_item(item: ItemInstance, mods: Array[ItemModifier]):
	pass
	
func save() -> void:
	var data = {
		"gold": gold,
		"backpack_level": backpack_level,
		"hotbar_size":    hotbar_size,
		"backpack_size":  backpack_size,
		"hotbar":         _serialize_slots(hotbar_inventory),
		"backpack":       _serialize_slots(backpack_inventory),
	}
	var path = GameManager.save_path + SAVE_FILE
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
	else:
		push_error("InventoryManager: could not save to %s" % path)

func load_data() -> void:
	var path = GameManager.save_path + SAVE_FILE
	if not FileAccess.file_exists(path):
		return
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return
	hotbar_inventory   = _deserialize_slots(parsed.get("hotbar",   []), hotbar_size)
	backpack_inventory = _deserialize_slots(parsed.get("backpack", []), backpack_size)
	backpack_level = parsed.get("backpack_level", 1)
	gold = parsed.get("gold", 300)
	inventory_changed.emit()

func _get_slots(inventory: String) -> Array:
	return hotbar_inventory if inventory == "hotbar" else backpack_inventory

func _empty_slots(size: int) -> Array:
	var slots = []
	slots.resize(size)
	slots.fill(null)
	return slots

func _can_stack(a: ItemInstance, b: ItemInstance) -> bool:
	return a.id == b.id and a.quality == b.quality

func _get_stack_size(instance: ItemInstance) -> int:
	var data = instance.get_data()
	return data.stack_size if data else 99

func _stack_into(slots: Array, instance: ItemInstance, remaining: int) -> int:
	for i in slots.size():
		if remaining <= 0:
			break
		var slot = slots[i]
		if slot == null or not _can_stack(slot, instance):
			continue
		var space    = _get_stack_size(slot) - slot.quantity
		var transfer = min(space, remaining)
		slot.quantity += transfer
		remaining     -= transfer
	return remaining

func _place_in_empty(slots: Array, instance: ItemInstance, remaining: int) -> int:
	for i in slots.size():
		if remaining <= 0:
			break
		if slots[i] != null:
			continue
		var placed      = _clone_instance(instance)
		var stack_size  = _get_stack_size(instance)
		placed.quantity = min(remaining, stack_size)
		remaining      -= placed.quantity
		slots[i]        = placed
	return remaining

func _clone_instance(instance: ItemInstance) -> ItemInstance:
	return ItemDatabase.create_instance(
		instance.id,
		instance.quantity,
		instance.quality
	)
	
func _serialize_slots(slots: Array) -> Array:
	var out = []
	for slot in slots:
		out.append(slot.to_dict() if slot != null else null)
	return out

func _deserialize_slots(data: Array, expected_size: int) -> Array:
	var slots = _empty_slots(expected_size)
	for i in min(data.size(), expected_size):
		if data[i] != null:
			match ItemDatabase.get_item(data[i].id).category:
				"consumable", "crop":
					slots[i] = ConsumableItemInstance.from_dict(data[i])
				"seed":
					slots[i] = SeedItemInstance.from_dict(data[i])
				"weapon":
					slots[i] = WeaponItemInstance.from_dict(data[i])
				_:
					slots[i] = ItemInstance.from_dict(data[i])
	return slots

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use") and not GameManager.is_paused:
		use_active_item()

func add_gold(new_amt: int):
	gold += new_amt
	gold_changed.emit()
