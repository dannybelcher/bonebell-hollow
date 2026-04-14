extends Control

@onready var backpack:  GridContainer = %Backpack
@onready var backpack2: GridContainer = %Backpack2
@onready var backpack3: GridContainer = %Backpack3
@onready var panel2:    Control       = $BackpackContainer/Panel2
@onready var panel3:    Control       = $BackpackContainer/Panel3
@onready var panel4:    Control       = $BackpackContainer/Panel4
@onready var hotbar:    GridContainer = %Hotbar

var _dragged_item:  ItemInstance   = null
var _drag_preview:  Control        = null
var _tooltip:       PanelContainer = null

const BACKPACK_MAX = 3


func _ready() -> void:
	InventoryManager.initialize(
		hotbar.get_child_count(),
		_slots_for_level(InventoryManager.backpack_level)
	)
	InventoryManager.load_data()

	_apply_backpack_level()

	_connect_slots(hotbar,    "hotbar")
	_connect_slots(backpack,  "backpack")
	_connect_slots(backpack2, "backpack")
	_connect_slots(backpack3, "backpack")

	InventoryManager.inventory_changed.connect(_refresh)
	_refresh()


func _slots_for_level(level: int) -> int:
	return backpack.get_children().size() \
		+ (backpack2.get_children().size() if level >= 2 else 0) \
		+ (backpack3.get_children().size() if level >= 3 else 0)


func _level_from_size(size: int) -> int:
	if size > backpack.get_child_count() + backpack2.get_child_count():
		return 3
	if size > backpack.get_child_count():
		return 2
	return 1


func _apply_backpack_level() -> void:
	panel2.visible    = InventoryManager.backpack_level >= 1
	backpack.visible  = InventoryManager.backpack_level >= 1
	panel3.visible    = InventoryManager.backpack_level >= 2
	backpack2.visible = InventoryManager.backpack_level >= 2
	panel4.visible    = InventoryManager.backpack_level >= 3
	backpack3.visible = InventoryManager.backpack_level >= 3

	InventoryManager.initialize(
		hotbar.get_child_count(),
		_slots_for_level(InventoryManager.backpack_level)
	)


func upgrade_backpack() -> bool:
	if InventoryManager.backpack_level >= BACKPACK_MAX:
		return false
	InventoryManager.backpack_level += 1
	_apply_backpack_level()
	_refresh()
	return true


func can_upgrade_backpack() -> bool:
	return InventoryManager.backpack_level < BACKPACK_MAX


func _connect_slots(grid: GridContainer, inventory: String) -> void:
	for i in grid.get_child_count():
		var slot = grid.get_child(i)
		slot.set_meta("inventory", inventory)
		slot.set_meta("index", i)
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.gui_input.connect(func(event): _on_slot_input(event, slot))
		slot.mouse_entered.connect(func(): _show_tooltip(slot))
		slot.mouse_exited.connect(_hide_tooltip)


func _refresh() -> void:
	_refresh_grid(hotbar,    InventoryManager.hotbar_inventory,   "hotbar")
	_refresh_backpack()


func _refresh_backpack() -> void:
	var slots    = InventoryManager.backpack_inventory
	var offset   = 0
	_refresh_grid_with_offset(backpack,  slots, "backpack", offset)
	offset += backpack.get_child_count()
	_refresh_grid_with_offset(backpack2, slots, "backpack", offset)
	offset += backpack2.get_child_count()
	_refresh_grid_with_offset(backpack3, slots, "backpack", offset)


func _refresh_grid(grid: GridContainer, slots: Array, inventory: String) -> void:
	_refresh_grid_with_offset(grid, slots, inventory, 0)


func _refresh_grid_with_offset(grid: GridContainer, slots: Array, inventory: String, offset: int) -> void:
	var children = grid.get_children()
	for i in children.size():
		var slot_node  = children[i]
		var icon:     TextureRect = slot_node.get_node_or_null("Icon")
		var quantity: Label       = slot_node.get_node_or_null("Quantity")
		var quality:  TextureRect = slot_node.get_node_or_null("Quality")
		var slot_idx  = offset + i
		var instance  = slots[slot_idx] if slot_idx < slots.size() else null

		slot_node.set_meta("index", slot_idx)

		if instance == null:
			if icon:     icon.texture    = null
			if quantity: quantity.text   = ""
			if quality:  quality.visible = false
		else:
			if icon:     icon.texture    = ItemDatabase.get_icon(instance.id)
			if quantity: quantity.text   = "%d" % instance.quantity
			if quality:
				if instance.quality <= 0:
					quality.visible = false
				else:
					quality.visible  = true
					quality.modulate = _quality_color(instance.quality)

		if inventory == "hotbar":
			var indicator = slot_node.get_node_or_null("ActiveIndicator")
			if indicator:
				indicator.visible = (slot_idx == InventoryManager.active_hotbar_slot)


func _quality_color(quality: int) -> Color:
	var colors = [
		Color.WHITE,
		Color(0.8,  0.5,  0.2),
		Color(0.75, 0.75, 0.75),
		Color(1.0,  0.85, 0.2),
		Color(0.4,  0.9,  1.0),
	]
	return colors[clamp(quality, 0, 4)]


func _show_tooltip(slot: Control) -> void:
	_hide_tooltip()
	var inventory = slot.get_meta("inventory")
	var index     = slot.get_meta("index")
	var slots     = InventoryManager.hotbar_inventory if inventory == "hotbar" else InventoryManager.backpack_inventory
	var instance  = slots[index] if index < slots.size() else null
	if instance == null:
		return
	var data = instance.get_data()
	if data == null:
		return

	_tooltip              = PanelContainer.new()
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vbox              = VBoxContainer.new()
	vbox.mouse_filter     = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 4)
	_tooltip.add_child(vbox)

	var name_label          = Label.new()
	name_label.text         = data.name
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(name_label)

	var cat_label           = Label.new()
	cat_label.text          = data.category.capitalize()
	cat_label.mouse_filter  = Control.MOUSE_FILTER_IGNORE
	cat_label.add_theme_font_size_override("font_size", 10)
	vbox.add_child(cat_label)

	var divider             = HSeparator.new()
	divider.mouse_filter    = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(divider)

	var desc_label                 = Label.new()
	desc_label.text                = data.description
	desc_label.autowrap_mode       = TextServer.AUTOWRAP_WORD_SMART
	desc_label.custom_minimum_size = Vector2(64, 0)
	desc_label.mouse_filter        = Control.MOUSE_FILTER_IGNORE
	desc_label.add_theme_font_size_override("font_size", 10)
	vbox.add_child(desc_label)

	if data is ConsumableItemData:
		var stat_configs = []
		if data.health_restore != 0:
			stat_configs.append(["Health: %s%d" % ["+" if data.health_restore > 0 else "", data.health_restore], Color(0.722, 0.0, 0.039, 1.0)])
		if data.stamina_restore != 0:
			stat_configs.append(["Stamina: %s%d" % ["+" if data.stamina_restore > 0 else "", data.stamina_restore], Color(0.0, 0.433, 0.026, 1.0)])
		if data.mana_restore != 0:
			stat_configs.append(["Mana: %s%d" % ["+" if data.mana_restore > 0 else "", data.mana_restore], Color(0.0, 0.305, 0.635, 1.0)])

		for config in stat_configs:
			var stat_label                 = Label.new()
			stat_label.text                = config[0]
			stat_label.autowrap_mode       = TextServer.AUTOWRAP_WORD_SMART
			stat_label.custom_minimum_size = Vector2(64, 0)
			stat_label.mouse_filter        = Control.MOUSE_FILTER_IGNORE
			var stat_settings              = LabelSettings.new()
			stat_settings.font_size        = 12
			stat_settings.font_color       = config[1]
			stat_settings.outline_size     = 0
			stat_settings.outline_color    = Color(0, 0, 0)
			stat_label.label_settings      = stat_settings
			vbox.add_child(stat_label)

	add_child(_tooltip)

	await get_tree().process_frame
	var tip_size = _tooltip.size
	var mouse    = get_global_mouse_position()
	var screen   = get_viewport().get_visible_rect().size
	var pos      = mouse + Vector2(12, 12)
	pos.x        = min(pos.x, screen.x - tip_size.x)
	pos.y        = min(pos.y, screen.y - tip_size.y)
	_tooltip.global_position = pos

func _hide_tooltip() -> void:
	if _tooltip:
		_tooltip.queue_free()
		_tooltip = null

func _on_slot_input(event: InputEvent, slot: Control) -> void:
	if not event is InputEventMouseButton or not event.pressed or not InventoryManager.is_open:
		return

	var inventory = slot.get_meta("inventory")
	var index     = slot.get_meta("index")
	var shop      = get_tree().get_first_node_in_group("shop")

	match event.button_index:

		MOUSE_BUTTON_LEFT:
			if shop.visible:
				shop.sell_item(inventory, index, 1)
			else:
				if _dragged_item == null:
					_start_drag(inventory, index, false)
				else:
					_finish_drag(inventory, index)

		MOUSE_BUTTON_RIGHT:
			if shop.visible:
				var slots = InventoryManager._get_slots(inventory)
				var item = slots[index]
				if item:
					var amount = max(1, item.quantity / 2)
					shop.sell_item(inventory, index, amount)
			else:
				if _dragged_item == null:
					_start_drag(inventory, index, true)
				else:
					_finish_drag(inventory, index)


func _start_drag(inventory: String, index: int, half_stack: bool) -> void:
	_hide_tooltip()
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


func _make_preview() -> void:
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

	var label_settings       = LabelSettings.new()
	label_settings.font_size = 12

	var quantity            = Label.new()
	quantity.label_settings = label_settings
	quantity.text           = "%d" % _dragged_item.quantity
	quantity.offset_top     = 14
	quantity.offset_left    = 14
	quantity.mouse_filter   = Control.MOUSE_FILTER_IGNORE
	_drag_preview.add_child(quantity)

	var quality             = TextureRect.new()
	quality.texture         = preload("uid://crep58m5xqfy0")
	quality.modulate        = _quality_color(_dragged_item.quality)
	quality.offset_top      = -6
	quality.offset_left     = 13
	quality.mouse_filter    = Control.MOUSE_FILTER_IGNORE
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
		if _dragged_item != null:
			return
		$BackpackContainer.visible = !$BackpackContainer.visible
		InventoryManager.is_open = $BackpackContainer.visible
		GameManager.pause(InventoryManager.is_open)
		
	if event.is_action_pressed("hotbar_left"):
		InventoryManager.set_active_hotbar_slot((InventoryManager.active_hotbar_slot - 1 + InventoryManager.hotbar_size) % InventoryManager.hotbar_size)
	if event.is_action_pressed("hotbar_right"):
		InventoryManager.set_active_hotbar_slot((InventoryManager.active_hotbar_slot + 1) % InventoryManager.hotbar_size)

	if event.is_action_pressed("hotbar_1"):     InventoryManager.set_active_hotbar_slot(0)
	if event.is_action_pressed("hotbar_2"):     InventoryManager.set_active_hotbar_slot(1)
	if event.is_action_pressed("hotbar_3"):     InventoryManager.set_active_hotbar_slot(2)
	if event.is_action_pressed("hotbar_4"):     InventoryManager.set_active_hotbar_slot(3)
	if event.is_action_pressed("hotbar_5"):     InventoryManager.set_active_hotbar_slot(4)
	if event.is_action_pressed("hotbar_6"):     InventoryManager.set_active_hotbar_slot(5)
	if event.is_action_pressed("hotbar_7"):     InventoryManager.set_active_hotbar_slot(6)
	if event.is_action_pressed("hotbar_8"):     InventoryManager.set_active_hotbar_slot(7)
	if event.is_action_pressed("hotbar_9"):     InventoryManager.set_active_hotbar_slot(8)
	if event.is_action_pressed("hotbar_0"):     InventoryManager.set_active_hotbar_slot(9)
	if event.is_action_pressed("hotbar_minus"): InventoryManager.set_active_hotbar_slot(10)
	if event.is_action_pressed("hotbar_equal"): InventoryManager.set_active_hotbar_slot(11)


func _on_button_pressed() -> void:
	InventoryManager.save()
