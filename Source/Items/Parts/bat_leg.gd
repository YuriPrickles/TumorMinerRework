class_name BatLeg
extends Part

func _init(stk:int = 1) -> void:
	super(stk)
	heal_amount = 20
	points = 2
	part_type = "batleg"
	cooldown = 7.0
	effect_timer = 3.0

func apply_effects(plr:Player):
	plr.speed_mult += 1.05

func reset_effect(plr:Player):
	plr.speed_mult -= 1.05

func end_cooldown(plr:Player):
	self.disabled = false
	cooldown = 7.0

func on_process(plr:Player, delta:float):
	if (effect_timer > 0 and self.disabled):
		effect_timer -= delta
		return
	
	if (self.disabled):
		reset_effect(plr)
	self.cooldown -= delta
	if (self.cooldown <= 0):
		end_cooldown(plr)
	

#Spacebar
func on_dash_pressed(plr:Player) -> void : 
	print("Dash Detected in BatLeg")
	for part in plr.plr_parts:
		if (part.part_type == "batleg" and not part.disabled) :
			print("DASH ACTIVATED")
			apply_effects(plr)
			part.disabled = true
