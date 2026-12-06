class_name InventoryUI
extends Control
@export var swap_hint: RichTextLabel

@export var grid_containers: Array[GridContainer]
var inv: Array[Item]

func reset():
	inv = Global.inv_manager.inventory

func _process(delta: float) -> void:
	swap_hint.visible = Input.is_action_pressed("display_swap_hint")
	if not Main.instance.current_floor: return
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
		if i == Global.inv_manager.current_row:
			grid_containers[i].show()
		else:
			grid_containers[i].hide()
