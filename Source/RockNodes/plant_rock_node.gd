class_name PlantRockNode
extends RockNode

func drop_loot():
	Pickup.new_pickup(PlantMatter.new(randi_range(3,6)),position)
