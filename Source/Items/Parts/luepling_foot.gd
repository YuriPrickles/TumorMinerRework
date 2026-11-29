class_name LueplingFoot
extends Part

var randInx = RandomNumberGenerator.new()
var upperLimit = 100 #Can be adjusted with more luepling foot stacks

func _init(stk:int = 1) -> void:
	super(stk)
	heal_amount = 30
	points = 2
	part_type = "lueplingfoot"

func apply_effects(plr:Player):
	pass

func reset_effect(plr:Player):
	pass

var currRand:int
func on_hurt(plr:Player, elm:ElementalType): 
	currRand = randInx.randi() % upperLimit
	if (currRand > upperLimit/2):
		Global.popup_text("Damage Negated!",plr.position - Vector2(0,96),Color.BLUE_VIOLET)
		elm.damage = 0
