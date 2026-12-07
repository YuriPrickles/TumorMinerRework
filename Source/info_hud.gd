class_name InfoHud
extends Control
@export var health_drain_bar: ProgressBar
@export var depth_text: RichTextLabel

@export var healthbar: ProgressBar
@export var hp_text: RichTextLabel
@export var status_icon_container: VBoxContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

var status_icon_scene:PackedScene = preload("res://Source/status_effect_icon.tscn")
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var plr :Player = Main.instance.get_player()
	if not plr: return
	depth_text.text = str(Global.run_info.depth)
	for ic:StatusEffectIcon in status_icon_container.get_children():
		if not ic.status:
			ic.queue_free()
	for status in plr.plr_statuses:
		var skip:bool = false
		if not status: continue
		for ic:StatusEffectIcon in status_icon_container.get_children():
			if not ic.status or not status:
				skip = true
				ic.queue_free()
			elif ic.status.get_script() == status.get_script():
				skip = true
		if not skip:
			var icon:StatusEffectIcon = status_icon_scene.instantiate()
			icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			icon.texture = status.get_icon()
			icon.status = status
			status_icon_container.add_child(icon)
	healthbar.value = Global.run_info.health
	healthbar.max_value = Global.run_info.max_health
	hp_text.text = str(Global.run_info.health)
	health_drain_bar.value = Global.base_health_drain_delay - Global.health_drain_timer
	health_drain_bar.max_value = Global.base_health_drain_delay
	pass
