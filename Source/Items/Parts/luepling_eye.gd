class_name LueplingEye
extends Part
func _init(stk:int = 1) -> void:
	super(stk)
	heal_amount = 15
	points = 2
	
func on_rock_break(plr:Player,rock:RockNode) -> void:
	if randf_range(0,1) < 0.3:
		Pickup.new_pickup(Clay.new(randi_range(1,2)), rock.position)
