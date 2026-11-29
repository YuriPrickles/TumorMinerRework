class_name CoalRatBrain extends Part


var hp_max_difference:float
var hp_difference:float

func _init(stk:int = 1) -> void :
	super(stk)
	heal_amount = 10
	points = 7

func apply_effects(plr:Player):
	Global.run_info.max_health += 50
	Global.run_info.health += 50
	pass

func reset_effects(plr:Player):
	Global.run_info.max_health -= 50
	Global.run_info.health = min(Global.run_info.max_health, Global.run_info.health)
	pass

func on_suffer_effect(plr:Player,status:StatusEffect) -> void:
	status.duration *= 1.5
	status.max_duration = status.duration
