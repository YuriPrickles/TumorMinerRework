class_name LueplingFoot
extends Part

#@export 

func _init(stk:int = 1) -> void:
	super(stk)
	heal_amount = 10
	points = 2
	part_type = "lueplingfoot"

func apply_effects(plr:Player):
	pass

func reset_effect(plr:Player):
	pass

func on_hurt(plr:Player) -> bool : 
	return false
