class_name Rejuvenator
extends Interactable
var has_healed:bool
func _process(delta: float) -> void:
	set_outline(hovered)
func interact(plr:Player):
	if not has_healed:
		plr.heal(Global.run_info.max_health)
		has_healed = true
