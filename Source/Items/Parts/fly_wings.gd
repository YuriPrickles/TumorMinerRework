class_name FlyWings
extends Part
func _init(stk:int = 1) -> void:
	super(stk)
	heal_amount = 55
	points = 5

func reset_effects(plr:Player):
	plr.player_sprite.position.y = 0
	plr.set_collision_mask_value(2, true)

func on_process(plr:Player, delta:float) -> void:
	plr.player_sprite.position.y = -16
	plr.set_collision_mask_value(2, false)
	
func add_recipes():
	var recipe:Recipe = Recipe.new()
	recipe.add_ingredient(TatteredFlyWings,15)
	recipe.set_result(FlyWings.new())
	recipe.register()
