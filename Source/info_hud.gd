class_name InfoHud
extends Control
@export var healthbar: ProgressBar
@export var hp_text: RichTextLabel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	healthbar.value = Global.run_info.health
	healthbar.max_value = Global.run_info.max_health
	hp_text.text = str(Global.run_info.health)
	pass
