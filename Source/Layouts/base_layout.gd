class_name Layout
extends Node2D
@export var layout_tiles: TileMapLayer
@export var event_tiles: TileMapLayer
@export var top_left: Marker2D
@export var bottom_right: Marker2D
## Will use what the AreaInfo has if this is empty.[br]
## Manually set in the editor to override it.
@export var rock_spawn:RockSpawn
## Will use what the AreaInfo has if this is empty.[br]
## Manually set in the editor to override what the AreaInfo has.
@export var enemy_spawn:EnemySpawn
## Stop ladders from spawning when breaking rocks.[br]
## Use for special floors (boss floors, for example)
@export var allow_random_ladder:bool = true
const TILE_SIZE = 64
const WALL = Vector2i(0,0)
const WATER_TILE = Vector2i(0,3)
const ROCK_SPAWN = Vector2i(1,0)
const ENEMY_SPAWN = Vector2i(1,1)
const PLAYER_SPAWN = Vector2i(1,2)
const CRATE_SPAWN = Vector2i(2,0)
const GUARANTEED_LADDER_ON_CLEAR = Vector2i(2,1)
const REJUVENATOR_SPAWN = Vector2i(2,2)

var guaranteed_ladder_spots:Array
var rng = RandomNumberGenerator.new()
var astar_grid:AStarGrid2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rng.seed = randi()
	if Global.run_info.depth % 10 <= 5:
		if not rock_spawn: rock_spawn = Main.instance.current_area.early_rock_spawns.pick_random()
		if not enemy_spawn: enemy_spawn = Main.instance.current_area.early_enemy_spawns.pick_random()
	else:
		if not rock_spawn: rock_spawn = Main.instance.current_area.late_rock_spawns.pick_random()
		if not enemy_spawn: enemy_spawn = Main.instance.current_area.late_enemy_spawns.pick_random()
	astar_setup()
	spawn_things()

func astar_setup() -> void:
	astar_grid = AStarGrid2D.new()
	astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar_grid.cell_size = layout_tiles.tile_set.tile_size
	astar_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	astar_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	astar_grid.region = Rect2(top_left.position/ astar_grid.cell_size,(bottom_right.position - top_left.position)/ astar_grid.cell_size)
	astar_grid.update()


static var rejuvenator:PackedScene = preload("res://Source/Interactables/rejuvenator.tscn")
func spawn_things():
	for tile in event_tiles.get_used_cells():
		match get_event_tile(tile):
			ENEMY_SPAWN:
				spawn_enemy(tile)
			ROCK_SPAWN:
				spawn_rocks(tile)
			PLAYER_SPAWN:
				spawn_player(tile)
			CRATE_SPAWN:
				spawn_crate(tile)
			GUARANTEED_LADDER_ON_CLEAR:
				guaranteed_ladder_spots.append(tile)
			REJUVENATOR_SPAWN:
				var juv:Rejuvenator = rejuvenator.instantiate()
				juv.position = layout_tiles.map_to_local(tile)
				Main.instance.current_floor.interactables.add_child(juv)
	for tile in layout_tiles.get_used_cells():
		if is_wall(tile):
			astar_grid.set_point_solid(tile)
	event_tiles.hide()
	layout_tiles.hide()

func spawn_player(coords:Vector2i):
	var plr:Player = preload("res://Source/player.tscn").instantiate()
	plr.position = layout_tiles.map_to_local(coords)
	Main.instance.current_floor.add_child(plr)

func spawn_rocks(coords:Vector2i):
	if randf_range(0,1) < rock_spawn.rock_spawn_chance:
		var chosen_rock_weight = rock_spawn.rock_weights[rng.rand_weighted(rock_spawn.get_weights())]
		var rock:RockNode = chosen_rock_weight.rock_type.instantiate()
		astar_grid.set_point_solid(coords)
		rock.position = layout_tiles.map_to_local(coords) + rock.rock_placement_offset
		Main.instance.current_floor.rock_nodes.add_child(rock)

var crate_scene:PackedScene = preload("res://Source/RockNodes/crate_node.tscn")
func spawn_crate(coords:Vector2i):
	if randf_range(0,1) < rock_spawn.crate_spawn_chance:
		var rock:RockNode = crate_scene.instantiate()
		astar_grid.set_point_solid(coords)
		rock.position = layout_tiles.map_to_local(coords) + rock.rock_placement_offset
		Main.instance.current_floor.rock_nodes.add_child(rock)

func spawn_enemy(coords:Vector2i):
	if randf_range(0,1) < enemy_spawn.enemy_spawn_chance:
		var chosen_enemy_weight = enemy_spawn.enemy_weights[rng.rand_weighted(enemy_spawn.get_weights())]
		var enemy:Enemy = chosen_enemy_weight.enemy_type.duplicate().instantiate()
		enemy.position = layout_tiles.map_to_local(coords)
		Main.instance.current_floor.enemies.add_child(enemy)

func is_wall(coords:Vector2i) -> bool:
	return layout_tiles.get_cell_atlas_coords(coords) == WALL

##Check if an Event Tile is of a certain type.
func check_event_tile(coords:Vector2i, type:Vector2i) -> bool:
	return event_tiles.get_cell_atlas_coords(coords) == type

##Returns the TileSet coords of a given Event Tile.
func get_event_tile(coords:Vector2i) -> Vector2i:
	return event_tiles.get_cell_atlas_coords(coords)

##Check if an Layout Tile is of a certain type.
func check_layout_tile(coords:Vector2i, type:Vector2i) -> bool:
	return layout_tiles.get_cell_atlas_coords(coords) == type
	
##Returns the TileSet coords of a given Layout Tile.
func get_layout_tile(coords:Vector2i) -> Vector2:
	return layout_tiles.get_cell_atlas_coords(coords)

func get_random_free_tile() -> Vector2i:
	var picked_tile:Vector2i = Vector2i.MIN
	picked_tile = layout_tiles.get_used_cells().pick_random()
	while (is_wall(picked_tile) or astar_grid.is_point_solid(picked_tile) or
	layout_tiles.local_to_map(top_left.position) >= picked_tile or
	layout_tiles.local_to_map(bottom_right.position) <= picked_tile):
		picked_tile = layout_tiles.get_used_cells().pick_random()
		#print(is_wall(picked_tile), layout_tiles.local_to_map(top_left.position) <= picked_tile, layout_tiles.local_to_map(bottom_right.position) >= picked_tile)
	return picked_tile
