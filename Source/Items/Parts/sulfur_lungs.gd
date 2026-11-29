class_name SulfurLungs extends Part

var burn_dmg_mult = 1.5

func _init(stk:int = 1) -> void :
	super(stk)
	heal_amount = 25
	points = 5

func apply_effects(plr:Player):
	pass

func reset_effect(plr:Player):
	pass

func on_hurt(plr:Player, elm:ElementalType):
	if (elm is ElementalType.ET_Fire):
		elm.damage = elm.damage * burn_dmg_mult
	else : if (elm is ElementalType.ET_Sulfur):
		elm.damage *= 0.2
