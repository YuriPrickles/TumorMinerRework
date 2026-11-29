class_name Wet
extends StatusEffect

var DMG_RATE:float:
	get:
		return max(0,0.2 - (0.05 * current_stacks))
var timer : float = 0
var damage : int:
	get:
		return 2
func on_apply(array:Array[StatusEffect], plr:Player=null, enemy:Enemy=null):
	remove_effect(array,Engulfed)
	remove_effect(array,Burned)
func process_effect(plr:Player, delta) -> void :
	super(plr,delta)
	timer += delta
	decrease_duration(delta)
	if timer > DMG_RATE:
		var elm = ElementalType.ET_Fire.new(damage,plr,true)
		elm.color = Color.ORANGE_RED
		plr.knockless_hurt(elm)
		timer = 0
	if has_effect(plr.plr_statuses, Burned):
		remove_effect(plr.plr_statuses,Burned)
	if has_effect(plr.plr_statuses, Engulfed):
		remove_effect(plr.plr_statuses,Engulfed)
func process_enemy_effect(enemy:Enemy, delta) -> void :
	super(enemy,delta)
	timer += delta
	decrease_duration(delta)
	if timer > DMG_RATE:
		var elm = ElementalType.ET_Fire.new(damage,enemy,true)
		elm.color = Color.ORANGE_RED
		enemy.knockless_hurt(elm)
		timer = 0
	if has_effect(enemy.enemy_statuses, Burned):
		remove_effect(enemy.enemy_statuses,Burned)
	if has_effect(enemy.enemy_statuses, Engulfed):
		remove_effect(enemy.enemy_statuses,Engulfed)
