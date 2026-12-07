class_name Recipe
extends Object

static var recipes:Array[Recipe]
static var smelt_recipes:Array[Recipe]
static var groups:Array[Group]

@export var result_item: Item

@export var ingredient_list:Dictionary[Script,int]
var health_requirement:int = 0
var smelt_time:float = 5.0
var needs_water:bool = false
var recipe_group_list:Array[RecipeGroupRequirement]
var recipe_group_result_array:Array[RecipeGroupResult]
class RecipeGroupRequirement:
	var og_grp:Group
	var members:Array[Script]
	var amount:int
	var sum:int
	func _init(m:Array[Script],a:int) -> void:
		members = m
		amount = a
class RecipeGroupResult:
	var item:Script
	var amount:int
	func _init(i:Script,a:int) -> void:
		item = i
		amount = a

func add_ingredient(item:Script, stack:int):
	ingredient_list[item] = stack

func add_health_sacrifice(health:int):
	health_requirement = health

func add_recipe_group(group:String, amount:int):
	var grp:Group = get_group(group)
	assert(grp,"Recipe Group %s does not exist." % group)
	var rgreq:RecipeGroupRequirement = RecipeGroupRequirement.new(grp.members,amount)
	rgreq.og_grp = grp
	recipe_group_list.append(rgreq)

func add_needs_water(value:bool):
	needs_water = value

func set_result(item:Item):
	result_item = item

func check_craftable() -> bool:
	var plr : Player = Main.instance.get_player()
	var layout : Layout = Main.instance.current_floor.current_layout
	for ingredient:Script in ingredient_list.keys():
		if Global.inv_manager.get_item_count(
			ingredient) < ingredient_list.get(ingredient):
			return false
	recipe_group_result_array.clear()
	for rgreq:RecipeGroupRequirement in recipe_group_list:
		rgreq.sum = 0
		var members:Array[Script]
		var rgr_arr:Array[RecipeGroupResult]
		for item in Global.inv_manager.inventory:
			for script in rgreq.members:
				if item and item.get_script() == script:
					members.append(script)
					break
		for item in members:
			if Global.inv_manager.get_item_count(item) == rgreq.amount:
				break
			var amount_added = Global.inv_manager.get_item_count(item)
			if amount_added + rgreq.sum > rgreq.amount:
				amount_added -= amount_added + rgreq.sum - rgreq.amount
			rgr_arr.append(
				RecipeGroupResult.new(item,amount_added)
			)
			rgreq.sum += amount_added
			if rgreq.sum >= rgreq.amount:
				recipe_group_result_array = rgr_arr.duplicate()
				break
		if rgreq.sum < rgreq.amount:
			return false
	if health_requirement > 0 and Global.run_info.health <= health_requirement:
		return false
	if needs_water and not layout.check_layout_tile(plr.get_current_tile(),layout.WATER_TILE):
		return false
	return true

func craft_item() -> bool:
	if not check_craftable(): return false
	for ingredient:Script in ingredient_list.keys():
		Global.inv_manager.consume_item(ingredient, ingredient_list.get(ingredient))
	for rgres in recipe_group_result_array:
		Global.inv_manager.consume_item(rgres.item,rgres.amount)
	var result = result_item.duplicate()
	result.stack = result_item.stack
	var pickup = Pickup.new_pickup(result,Main.instance.get_player().position)
	Global.inv_manager.attempt_acquire(pickup, pickup.item_stored)
	Global.run_info.health -= health_requirement
	return true
func register():
	recipes.append(self)

func register_smelt(sm_time:float=5):
	var smelt_single_ingredient_check = ingredient_list.keys().size() == 1
	assert(smelt_single_ingredient_check, "SMELT type recipes can only use 1 ingredient!")
	smelt_time = sm_time
	smelt_recipes.append(self)

static func add_to_group(group:String, item:Item):
	for g in groups:
		if g.name == group:
			if not g.members.has(item.get_script()):
				g.members.append(item.get_script())
				return
			return
	var grp : Group = Group.new(group)
	grp.members.append(item.get_script())

func get_group(name:String) -> Group:
	for g in groups:
		if g.name == name:
			return g
	return null

class Group:
	var name:String
	var members:Array[Script]
	func _init(nm:String):
		name = nm
		for g in Recipe.groups:
			if g.name == name:
				return
		Recipe.groups.append(self)
	func get_icons() -> Array[Texture2D]:
		var arr:Array[Texture2D]
		if not members.is_empty():
			for scr in members:
				arr.append(scr.new().texture)
		return arr
