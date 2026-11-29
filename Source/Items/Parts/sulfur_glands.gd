class_name SulfurGlands
extends Part
func _init(stk:int = 1) -> void:
	super(stk)
	heal_amount = 15
	points = 6

func on_enemy_hurt(enemy:Enemy, elm:ElementalType, source:Variant) -> void:
	if elm is ElementalType.ET_Sulfur and not elm.status_damage:
		elm.damage += 2
	
