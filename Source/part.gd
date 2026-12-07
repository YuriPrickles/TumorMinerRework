class_name Part
extends Item

#Determines type of effect the part will give
@export var part_type:String
@export var heal_amount:int
#Identifier for individual parts, will allow specific parts to be removed 
@export var part_id:String
#Used to determine upper-limit of parts tumor can equip
@export var points:int
#@export var part_inventory:Array[Part]
var effect_type: partEffects
enum partEffects {health, blocker, dmg, resist}

func _init(stk:int = 1) -> void:
	if get_item_class_name() != "Part":
		super(stk)
	max_stack = 1
	use_delay = 0.3
	anim_type = AnimationType.EAT
	consumable = true
	stack = 1
	type = Type.PART
	food_value = 3

func get_texture() -> Texture2D:
	return load("%s/%s.png" % [
		Global.parts_texture_path,
		get_item_class_name().to_snake_case()
		])


func apply_part_effect(plr:Player, currPart:Part) : 
	if has_sufficient_points(currPart.points, plr):
		plr.plr_parts.append(currPart)
		spend_points(currPart.points, plr)
		currPart.on_apply()
	else : return

var count:int
func remove_part_effect(plr:Player, currPart:Part) : 
	count = 0
	for part in plr.plr_parts:
		if (part == currPart):
			allocate_points(part.points, plr)
			plr.plr_parts.pop_at(count)
		else : count += 1

func on_process(plr:Player, delta:float) -> void : pass
func on_hurt(plr:Player, elm:ElementalType) -> void : pass
func on_input(event:InputEvent,plr:Player) -> void: pass
func on_enemy_hurt(enemy:Enemy, elm:ElementalType, source:Variant) -> void : pass
func on_suffer_effect(plr:Player,status:StatusEffect) -> void : pass
func on_enemy_suffer_effect(enemy:Enemy,status:StatusEffect) -> void : pass
func on_rock_mine(plr:Player,rock:RockNode) -> void : pass
func on_rock_break(plr:Player,rock:RockNode) -> void : pass

func has_sufficient_points(newPoints:int, plr:Player) -> bool : 
	if (self.points + newPoints <= plr.plr_points) :
		return true
	else : return false

func allocate_points(currPoints:int, plr:Player) -> void :
	plr.plr_points += currPoints
	return

func spend_points(newPoints:int, plr:Player) -> void :
	plr.plr_points -= newPoints

func apply_effects(plr:Player): pass
func reset_effects(plr:Player): pass

func use_item(plr:Player) -> bool:
	if not Global.run_info.build.can_fit_capacity(points):
		Global.popup_text("Not enough space", plr.position + Vector2(0,-144),Color.WEB_PURPLE)
		return false
	await super(plr)
	plr.heal(heal_amount)
	apply_effects(plr)
	Global.run_info.build.parts.append(self)
	return true

#func can_use_item() -> bool:
	#if not Global.run_info.build.can_fit_capacity(points):
		#return false
	#return true

static func has_part(plr:Player, target:Part) -> bool : 
	for currPart in plr.plr_parts : 
		if (currPart == target) : return true
	return false 

func is_part(target:Part) -> bool :
	if (self == target): return true
	else: return false

func can_use_shift() -> bool:
	return false
