extends Control

@onready var backpack: GridContainer = %Backpack
@onready var hotbar:   GridContainer = %Hotbar

var _dragged_item: ItemInstance = null
var _drag_label:   Label        = null


func _ready() -> void:
	InventoryManager.initialize(
		hotbar.get_child_count(),
		backpack.get_child_count()
	)
	_connect_slots(hotbar,   "hotbar")
	_connect_slots(backpack, "backpack")
	InventoryManager.inventory_changed.connect(_refresh)
	_refresh()

func _connect_slots(grid: GridContainer, inventory: String) -> void:
	for i in grid.get_child_count():
		var slot = grid.get_child(i)
		slot.set_meta("inventory", inventory)
		slot.set_meta("index", i)
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.gui_input.connect(func(event): _on_slot_input(event, slot))

func _refresh() -> void:
	_refresh_grid(hotbar,   InventoryManager.hotbar_inventory,   "hotbar")
	_refresh_grid(backpack, InventoryManager.backpack_inventory, "backpack")

func _refresh_grid(grid: GridContainer, slots: Array, inventory: String) -> void:
	var children = grid.get_children()
	for i in children.size():
		var slot_node  = children[i]
		var icon:     TextureRect = slot_node.get_node_or_null("Icon")
		var quantity: Label       = slot_node.get_node_or_null("Quantity")
		var quality:  Label       = slot_node.get_node_or_null("Quality")
		var instance = slots[i] if i < slots.size() else null

		if instance == null:
			if icon:     icon.texture      = null
			if quantity: quantity.text     = ""
			if quality:  quality.text      = ""
		else:
			var data = ItemDatabase.get_item(instance.id)
			if icon:     icon.texture      = ItemDatabase.get_icon(instance.id)
			if quantity: quantity.text     = "x%d" % instance.quantity
			if quality:  quality.text      = "★%d" % instance.quality

			if inventory == "hotbar" and i == InventoryManager.active_hotbar_slot:
				var panel: Panel = slot_node.get_node_or_null("Panel")
				if panel: panel.modulate = Color(1, 0.85, 0.2)
			else:
				var panel: Panel = slot_node.get_node_or_null("Panel")
				if panel: panel.modulate = Color.WHITE

func _on_slot_input(event: InputEvent, slot: Control) -> void:
	if not event is InputEventMouseButton or not event.pressed:
		return

	var inventory = slot.get_meta("inventory")
	var index     = slot.get_meta("index")

	match event.button_index:
		MOUSE_BUTTON_LEFT:
			if _dragged_item == null:
				_start_drag(inventory, index, false)
			else:
				_finish_drag(inventory, index)
		MOUSE_BUTTON_RIGHT:
			if _dragged_item == null:
				_start_drag(inventory, index, true)
			else:
				_finish_drag(inventory, index)

func _start_drag(inventory: String, index: int, half_stack: bool) -> void:
	_dragged_item = InventoryManager.begin_drag(inventory, index, half_stack)
	if _dragged_item == null:
		return
	_drag_label              = Label.new()
	_drag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var data                 = ItemDatabase.get_item(_dragged_item.id)
	_drag_label.text         = "%s x%d" % [data.name if data else _dragged_item.id, _dragged_item.quantity]
	add_child(_drag_label)

func _finish_drag(to_inv: String, to_idx: int) -> void:
	InventoryManager.drop_drag(_dragged_item, to_inv, to_idx)
	_clear_drag()

func _clear_drag() -> void:
	_dragged_item = null
	if _drag_label:
		_drag_label.queue_free()
		_drag_label = null

func _process(_delta: float) -> void:
	if _drag_label:
		_drag_label.global_position = get_global_mouse_position() + Vector2(8, 8)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and _dragged_item != null:
		InventoryManager.cancel_drag(_dragged_item)
		_clear_drag()

func _on_button_pressed() -> void:
	var instance = ItemInstance.new()
	
	instance.id = 'wheat_seed'
	instance.quantity = 1
	instance.quality = 1
	InventoryManager.add_item(instance)


func _on_button_2_pressed() -> void:
	InventoryManager.use_active_item()
