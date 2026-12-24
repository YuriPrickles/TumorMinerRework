class_name EnemySprite
extends Node2D

@export var animation_player: AnimationPlayer
@export var hit_flash_player: AnimationPlayer

##To be used when at like, the "hitting point" of an animation.[br]
##(e.g. The moment an enemy bites or slams a hammer or whatever)
signal hit
@export var sprite: Sprite2D

## I'll be honest, this function was a mistake.[br]
## I don't why I made this only work with idles.[br]
## Use force_animate instead.
func animate(anim_name:String):
	if animation_player.is_playing() and animation_player.current_animation != "idle": return
	animation_player.play(anim_name)
	await animation_player.animation_finished

## The function you'll be mainly using to animate everything.
func force_animate(anim_name:String):
	animation_player.play(anim_name)
	await animation_player.animation_finished
