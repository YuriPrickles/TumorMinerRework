class_name CraftingRecipeButton
extends TextureButton
@export var stack_number: RichTextLabel
@export var name_display: Label
@export var panel: Panel


func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass


func _on_mouse_entered() -> void:
	name_display.visible = true


func _on_mouse_exited() -> void:
	name_display.visible = false
