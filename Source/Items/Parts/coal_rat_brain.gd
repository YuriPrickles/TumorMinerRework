class_name CoalRatBrain extends Part

var max_HP_mod = 0.5
var HP_mod = 0.5

var hp_max_difference:float
var hp_difference:float

func _init(stk:int = 1) -> void :
	super(stk)
	heal_amount = 10
	points = 7
	part_type = "coalratbrain"

func apply_effects(plr:Player):
	hp_max_difference = Global.run_info.max_health * max_HP_mod
	hp_difference = Global.run_info.health * HP_mod
	Global.run_info.max_health += hp_max_difference
	Global.run_info.health += hp_difference
	pass

func reset_effect(plr:Player):
	Global.run_info.max_health -= hp_max_difference
	Global.run_info.health -= hp_difference
	pass

func use_item(plr:Player):
	apply_effects(plr)
	return true
