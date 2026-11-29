class_name BatBiters
extends Part
func _init(stk:int = 1) -> void:
	super(stk)
	heal_amount = 35
	points = 3

func on_enemy_hurt(enemy:Enemy, elm:ElementalType, source:Variant) -> void:
	if source is Projectile:
		if source.consider_as_melee:
			if randf_range(0,1) >= 0.1 : return
			var plr = Main.instance.get_player()
			plr.heal(max(1, elm.damage/4))
	
