class_name LuepusEgg
extends RockNode

var TIME_TO_SPAWN:float = 4.0
var spawn_timer:float=0.0
func drop_loot():
	pass
	#Pickup.new_pickup(IronOre.new(randi_range(2,4)),position)
var insta_target_player:bool = false
var luepling : PackedScene = load("res://Source/Enemies/luepling.tscn")
func _process(delta: float) -> void:
	super(delta)
	spawn_timer += delta
	if spawn_timer > TIME_TO_SPAWN:
		break_rock()
		var enemy:Luepling = luepling.instantiate()
		if insta_target_player:
			enemy.chasing = true
		Main.instance.current_floor.enemies.add_child(enemy)
		enemy.position = position
