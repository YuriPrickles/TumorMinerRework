class_name LueplingFangs
extends Part
func _init(stk:int = 1) -> void:
	super(stk)
	heal_amount = 25
	points = 4

func on_enemy_suffer_effect(enemy:Enemy,status:StatusEffect) -> void:
	status.duration *= 1.2
