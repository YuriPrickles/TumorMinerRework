class_name Rock
extends Item

func _init(stk:int=1) -> void:
	anim_type = AnimationType.PICKAXE
	max_stack = 50
	use_delay = 1
	auto_use = true
	consumable = true
	damage = 11
	super(stk)
	
const rock = preload("res://Source/Projectiles/rock_projectile.tscn")
func use_item(plr:Player) -> bool:
	super(plr)
	Projectile.new_projectile(rock,plr.get_hand_pos(),plr.aim_hand_to_mouse() * 4,damage)
	return true
