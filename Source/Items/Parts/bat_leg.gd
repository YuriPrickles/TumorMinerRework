class_name BatLeg
extends Part

var cooldown:float = 0.0
var MAX_COOLDOWN:float = 4

func _init(stk:int = 1) -> void:
	super(stk)
	max_stack = 10
	heal_amount = 20
	points = 4
	part_type = "batleg"

func apply_effects(plr:Player):
	plr.speed_mult += 1.05

func reset_effect(plr:Player):
	plr.speed_mult -= 1.05


func on_process(plr:Player, delta:float):
	if (cooldown > 0):
		cooldown -= delta
	

#Spacebar
func on_input(event:InputEvent,plr:Player) -> void: 
	if event.is_action_pressed("dash") and cooldown <= 0:
		plr.stagger_timer = plr.stagger_delay
		plr.knockback_velocity = plr.velocity * 3
		cooldown = MAX_COOLDOWN
	#for part in plr.plr_parts:
		#print(part.get_item_class_name())
		#if (part is BatLeg and cooldown):
			#print("DASH ACTIVATED")
