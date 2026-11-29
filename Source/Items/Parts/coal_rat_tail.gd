class_name CoalRatTail
extends Part
func _init(stk:int = 1) -> void:
	super(stk)
	heal_amount = 35
	points = 5

var ember:PackedScene = preload("res://Source/Projectiles/ember.tscn")
func on_process(plr:Player, delta:float) -> void:
	if plr.stagger and Engine.get_frames_drawn() % 3 == 0:
		var proj = Projectile.new_projectile(ember,plr.position,Vector2.ZERO,plr.get_plr_Atk())
		proj.hostile = false
	
