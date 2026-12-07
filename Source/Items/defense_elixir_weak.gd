class_name DefenseElixirWeak
extends Item

func _init(stk:int=1) -> void:
	type = Type.CONSUMABLE
	anim_type = AnimationType.EAT
	max_stack = 20
	use_delay = 0.3
	auto_use = false
	consumable = true
	super(stk)

func use_item(plr:Player) -> bool:
	super(plr)
	plr.suffer_effect(DefenseBuff.new(90,1))
	return true

func add_recipes():
	var recipe:Recipe = Recipe.new()
	recipe.add_ingredient(WaterPot,1)
	recipe.add_ingredient(Emerald,1)
	recipe.add_ingredient(Rock,7)
	recipe.set_result(DefenseElixirWeak.new())
	recipe.register()
