## When a new floor is made, it looks at the current AreaInfo held by Main.[br]
## This is where it gets all the data for the following:[br]
## - Normal Floor Layouts[br]
## - Breakroom Layouts[br]
## - Boss Floor Layouts[br]
## - Enemy Spawns for pre-breakroom and post-breakroom[br]
## - Rock Node Spawns for pre-breakroom and post-breakroom
class_name AreaInfo
extends Resource

## Contains layouts for normal floors.
@export var normal_layouts:Array[LayoutPool]
@export var break_layouts:Array[LayoutPool]
@export var boss_layouts:Array[LayoutPool]
@export var early_enemy_spawns:Array[EnemySpawn]
@export var late_enemy_spawns:Array[EnemySpawn]
@export var early_rock_spawns:Array[RockSpawn]
@export var late_rock_spawns:Array[RockSpawn]

## Returns an instantiated scene from the specified LayoutPool array.
func get_layout(array:Array[LayoutPool]) -> Layout:
	return array.pick_random().layout_pool.pick_random().instantiate()
