class_name ItemSlot
extends TextureRect
@export var stack_number: RichTextLabel
@export var color_rect: ColorRect
@export var name_display: Label
var selected:bool = false
var item_name:String = ""

func _ready() -> void:
	mouse_entered.connect(_on_button_mouse_entered)
	mouse_exited.connect(_on_button_mouse_exited)
	pass # Replace with function body.


func _process(delta: float) -> void:
	color_rect.color = Color("3936578c") if not selected else Color("b583d48c")


func _on_button_mouse_entered() -> void:
	name_display.text = item_name
	name_display.visible = true


func _on_button_mouse_exited() -> void:
	name_display.visible = false
