class_name SulfuricAcidPot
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
	plr.suffer_effect(AttackBuff.new(120,3))
	plr.suffer_effect(Poisoned.new(3,9))
	return true

func add_recipes():
	var recipe:Recipe = Recipe.new()
	recipe.add_ingredient(WaterPot,1)
	recipe.add_ingredient(Sulfur,3)
	recipe.set_result(SulfuricAcidPot.new())
	recipe.register()
