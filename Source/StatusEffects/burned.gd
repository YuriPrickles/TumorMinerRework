class_name Burned
extends StatusEffect

var DMG_RATE:float:
	get:
		return abs(0.5 - (0.05 * current_stacks))
var timer : float = 0
var damage : int:
	get:
		return 2
func _init(time:float,stack:int = 1) -> void:
	super(time,stack)
	max_stacks = 5
func on_apply(array:Array[StatusEffect], plr:Player=null, enemy:Enemy=null):
	if has_effect(array, Sulfured) and has_effect(array, Burned):
		remove_effect(array,Sulfured)
		remove_effect(array,Burned)
		add_effect(array,Engulfed.new(3))
	super(array,plr,enemy)
func process_effect(plr:Player, delta) -> void :
	super(plr,delta) #Set initial duration and 
	timer += delta
	decrease_duration(delta)
	if timer > DMG_RATE:
		plr.knockless_hurt(ElementalType.ET_Fire.new(damage,plr,true))
		timer = 0

func process_enemy_effect(enemy:Enemy, delta) -> void :
	super(enemy,delta)
	timer += delta
	decrease_duration(delta)
	if timer > DMG_RATE:
		enemy.knockless_hurt(ElementalType.ET_Fire.new(damage,enemy,true))
		timer = 0
