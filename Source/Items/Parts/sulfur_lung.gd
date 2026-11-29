class_name SulfurLung extends Part

var burn_dmg_mult = 1.5

func _init(stk:int = 1) -> void :
	super(stk)
	heal_amount = 5
	points = 5
	part_type = "sulfurlung"

func apply_effects(plr:Player):
	pass

func reset_effect(plr:Player):
	pass

func on_hurt(plr:Player, elm:ElementalType) -> bool:
	for part in plr.plr_parts:
		if part is SulfurLung:
			if (elm is ElementalType.ET_Fire):
				elm.damage = elm.damage * burn_dmg_mult
				return true
			else : if (elm is ElementalType.ET_Sulfur):
				elm.damage = 0
				return true
			else : return false
	return false
