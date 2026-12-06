extends Control

@export var start_button: Button
@export var check_box: CheckBox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_button.pressed.connect(
		func():
			Global.start_new_run()
			hide()
	)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	Global.disable_health_drain = check_box.button_pressed
