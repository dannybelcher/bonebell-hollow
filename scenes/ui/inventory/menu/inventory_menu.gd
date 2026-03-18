extends Control

@onready var backpack: GridContainer = %Backpack
@onready var hotbar:   GridContainer = %Hotbar

var _dragged_item:  ItemInstance = null
var _drag_preview:  Control      = null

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

	_make_preview()

func _finish_drag(to_inv: String, to_idx: int) -> void:
	var result = InventoryManager.drop_drag(_dragged_item, to_inv, to_idx)
	if result != null:
		_dragged_item = result
		_update_drag_preview()
	else:
		_clear_drag()

func _clear_drag() -> void:
	_dragged_item = null
	if _drag_preview:
		_drag_preview.queue_free()
		_drag_preview = null
		
func _update_drag_preview() -> void:
	if _drag_preview:
		_drag_preview.queue_free()
		_drag_preview = null
	if _dragged_item == null:
		return
		
	_make_preview()
	
func _make_preview():
	_drag_preview              = Control.new()
	_drag_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drag_preview.custom_minimum_size = Vector2(16, 16)

	var icon          = TextureRect.new()
	icon.texture      = ItemDatabase.get_icon(_dragged_item.id)
	icon.expand_mode  = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drag_preview.add_child(icon)
	var label = LabelSettings.new()
	label.font_size = 8
	
	var quantity          = Label.new()
	quantity.label_settings = label
	quantity.text         = "x%d" % _dragged_item.quantity

	quantity.offset_top   = 16
	quantity.offset_left = 16
	quantity.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drag_preview.add_child(quantity)

	var quality           = Label.new()
	quality.label_settings = label
	quality.text          = "★%d" % _dragged_item.quality

	quality.offset_top = -8
	quality.offset_left = 16
	quality.mouse_filter  = Control.MOUSE_FILTER_IGNORE
	_drag_preview.add_child(quality)

	add_child(_drag_preview)
func _process(_delta: float) -> void:
	if _drag_preview:
		_drag_preview.global_position = get_global_mouse_position() + Vector2(8, 8)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and _dragged_item != null:
		InventoryManager.cancel_drag(_dragged_item)
		_clear_drag()
	if event.is_action_pressed("toggle_inventory"):
		%Backpack.visible = !%Backpack.visible

func _on_button_pressed() -> void:
	var instance = ItemInstance.new()
	
	instance.id = 'wheat_seed'
	instance.quantity = 1
	instance.quality = 1
	InventoryManager.add_item(instance)

func _on_button_2_pressed() -> void:
	InventoryManager.use_active_item()
