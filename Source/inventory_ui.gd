class_name InventoryUI
extends Control
@export var swap_hint: RichTextLabel
@export var item_desc: RichTextLabel
@export var item_name: RichTextLabel
@export var desc_container: MarginContainer
@export var grid_containers: Array[GridContainer]
@export var button: Button
@export var button_text: RichTextLabel
var inv: Array[Item]

func _ready() -> void:
	button.pressed.connect(
		func():
			item_desc.visible = !item_desc.visible
	)
func reset():
	inv = Global.inv_manager.inventory



func _process(_delta: float) -> void:
	swap_hint.visible = Input.is_action_pressed("display_swap_hint")
	if not Main.instance.current_floor: return
	button_text.text = "🢁" if item_desc.visible else "🢃"
	if Global.get_current_item() and not Main.instance.in_menu:
		item_name.text = Global.get_current_item().name
		item_desc.text = Global.get_current_item().get_full_description()
		desc_container.show()
	else:
		item_name.text = ""
		desc_container.hide()
	for i in (inv.size()):
		var item_slot:ItemSlot = grid_containers[((9 - (i % 9) + i) - 1) / 9].get_child(i % 9)
		item_slot.selected = Global.current_item_index == (i)
		if inv[i]:
			item_slot.stack_number.text = "[right]%s" % inv[i].stack if inv[i].stack > 1 else ""
			item_slot.texture = inv[i].texture
			item_slot.item_name = inv[i].name
		else:
			item_slot.stack_number.text = ""
			item_slot.texture = null
			item_slot.item_name = ""
	for i in grid_containers.size():
		if Main.instance.crafting_ui.visible:
			grid_containers[i].show()
			continue
		if i == Global.inv_manager.current_row:
			grid_containers[i].show()
		else:
			grid_containers[i].hide()
