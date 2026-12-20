class_name AreaInfo
extends Resource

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
