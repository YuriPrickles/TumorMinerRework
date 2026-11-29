class_name StatusEffectIcon
extends TextureRect

@export var timer_bar: ProgressBar
@export var stack_text: RichTextLabel
var status:StatusEffect
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not status or status.duration <= 0:
		queue_free()
		return
	timer_bar.value = status.duration
	timer_bar.max_value = status.max_duration
	stack_text.text = "x%s" % status.current_stacks
