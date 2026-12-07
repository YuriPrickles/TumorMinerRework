class_name CraftingRecipeButton
extends TextureButton
@export var stack_number: RichTextLabel
@export var name_display: Label
@export var panel: Panel
var texture_array:Array[Texture2D]

var arr_index:int
func _ready() -> void:
	if not texture_array.is_empty():
		arr_index = randi() % texture_array.size()
		texture_normal = texture_array[arr_index]
var swap_timer:float = 0.0
var swap_delay:float = 0.8
func _process(delta: float) -> void:
	if not texture_array.is_empty():
		swap_timer += delta
		if swap_timer > swap_delay:
			swap_timer = 0
			arr_index = wrapi(arr_index + 1, 0, texture_array.size())
			texture_normal = texture_array[arr_index]

func _on_mouse_entered() -> void:
	name_display.visible = true


func _on_mouse_exited() -> void:
	name_display.visible = false
