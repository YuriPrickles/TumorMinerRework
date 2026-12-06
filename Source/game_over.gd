extends Control
@export var button: Button
@export var run_stats: RichTextLabel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	button.pressed.connect(
		func():
			Global.start_new_run()
			queue_free()
	)
	run_stats.text = "
	%s Creatures Vanquished
	%s Floors Descended
	%s Things Broken
	" % [
		Global.run_info.vanquishes,
		Global.run_info.depth,
		Global.run_info.rocks_broken,
	]
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
