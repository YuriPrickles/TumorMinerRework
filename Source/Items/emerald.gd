class_name Emerald
extends Item

func _init(stk:int=1) -> void:
	anim_type = AnimationType.NONE
	max_stack = 20
	super(stk)

func add_recipes():
	Recipe.add_to_group("Gems",self)
