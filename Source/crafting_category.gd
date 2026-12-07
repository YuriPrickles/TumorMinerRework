class_name CraftingCategory
extends MarginContainer
@export var item_category:Item.Type = Item.Type.NONE
@export var category_label: RichTextLabel
@export var grid_container: GridContainer

func reset():
	category_label.text = str(Item.Type.find_key(item_category)).capitalize()
	for child in grid_container.get_children():
		child.queue_free()
