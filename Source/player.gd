class_name Player
extends CharacterBody2D
@export var interact_range: Area2D
@export var held_item: HeldItem
@export var hand_spot: Marker2D
@export var player_sprite: Sprite2D
@export var plr_statuses: Array[StatusEffect]

var plr_parts: Array[Part] = Global.run_info.build.parts

@export var plr_points:int = 10
const SPEED = 300.0
var   ACCEL = 1.0 #Multiplier used to adjust player speed with status effects
var speed_mult = 1 #Adjusted via Parts

var rocks:Array[RockNode]
var interactables:Array[Interactable]
var pickups:Array[Pickup]
#Defense and attack stat, both additive
#Basic Stats applied to any and all effects from the player itself
#AFFECTS BY PARTS ONLY
var atk : int = 1
var def : int = 1
var brick_defense: int:
	get:
		return floori(Global.inv_manager.get_item_count(Brick) / 10)
#Stat modifiers that are used to apply buffs, 
#can be positive OR negative depending on result of all active buffs
#AFFECTED BY STATUSES ONLY
var atk_mod : float = 1.0
var def_mod : float = 1.0
var firstLoad : bool = true


var stagger: bool:
	get:
		return stagger_timer > 0
var stagger_timer: float = 0
var stagger_delay: float = 0.2
var knockback_velocity: Vector2

var iframe_timer:float= 0.0
var IFRAMES:float = 0.2

##For the purposes of using player position in local_to_map functions.
var small_position_offset: Vector2 = Vector2(0,1)
var snapped_facing_dir:Vector2

var c_state = State.NORMAL
enum State {
	NORMAL,
	DYING
}
@export var player_anim: AnimationPlayer

#LIMBS
@export_group("Limbs")

@onready var limb_visual:PackedScene = preload("res://Source/Visuals/modular_limb.tscn")

@export_subgroup("Arms")
@export var ArmLeft:Node
@export var AdditionalArmsLeft:Node
@export var ArmRight:Node
@export var AdditionalArmsRight:Node
## Default Arm Length While Aiming
@export var arm_length:float = 70
## Default Arm Length When Using an Item
@export var arm_length_interact:float = 100
@onready var active_arm_length:float = arm_length

@export_subgroup("Legs")
@export var LegLeft:Node
@export var AdditionalLegsLeft:Node
@export var StepMarkerLeft:Node
@export var LegRight:Node
@export var AdditionalLegsRight:Node
@export var StepMarkerRight:Node


func _ready() -> void:
	interact_range.body_entered.connect(detect_thing)
	interact_range.body_exited.connect(undetect_thing)
	interact_range.area_entered.connect(detect_thing)
	interact_range.area_exited.connect(undetect_thing)
	prepare_stats()
	retrieve_effects() #Re-applies effects accrued on a previous floor IF APPLICABLE
	


func _physics_process(delta: float) -> void:
	if c_state == State.DYING:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var mouse_vector:Vector2 = position.direction_to(get_global_mouse_position()).normalized()
	snapped_facing_dir = mouse_vector.snapped(Vector2.ONE)
	#print(snapped_facing_dir)
	#region Item Use
	var current_item = Global.get_current_item()
	if current_item and current_item.can_use_item():
		var use_item_method : Callable = (
				Global.get_current_item().use_item.bind(self) 
			if
				not current_item.can_use_shift() and
				not Input.is_action_pressed("use_modifier")
			else
				Global.get_current_item().shift_use_item.bind(self)
			)
		if current_item.auto_use and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			if not held_item.animating:
				use_item_method.call()
				use_arm()
		elif Input.is_action_just_pressed("use"):
			if not held_item.animating:
				use_item_method.call()
				use_arm()
	if Input.is_action_just_pressed("interact"):
		if get_targeted_interactable():
			get_targeted_interactable().interact(self)
	#if not held_item.animating:
	hand_spot.scale.x = (-1 if aim_to_mouse().x < 0 else 1)
	#endregion
	#region Limb Logic
	
	#Arms
	var arms = [ArmLeft, ArmRight]
	var addt_arms = [AdditionalArmsLeft, AdditionalArmsRight]
	var aim_direction = int(aim_to_mouse().x >= 0)
	for i in arms.size():
		var arm = arms[i]
		var addt = addt_arms[i]
		var side = arms.find(arm)
		if side == aim_direction:
			arm.apex_destination = aim_to_mouse() * active_arm_length
			hand_spot.global_position = arm.ApexDisplay.global_position
		else:
			arm.apex_destination = Vector2(
				# X * 2 - 1 converts <0,1> to <-1,1>
				40 * (side * 2 - 1),
				50
			)
		
		for child in addt.get_children():
			var angle = PI / (arm.get_child_count() - child.get_index() + 1)
			angle *= sign(side * 2 - 1)
			child.apex_destination = arm.apex_destination.rotated(angle)
	
	#Legs
	var legs = [LegLeft, LegRight]
	var addt_legs = [AdditionalLegsLeft, AdditionalLegsRight]
	var steps = [StepMarkerLeft, StepMarkerRight]
	for i in 2:
		var dest = legs[i].get_local_destination(steps[i].global_position)
		legs[i].apex_destination = dest
		
		var addt = addt_legs[i]
		for child in addt.get_children():
			var angle = PI / (addt.get_child_count() - child.get_index() + 1)
			angle *= sign(i * 2 - 1)
			child.apex_destination = legs[i].apex_destination.rotated(angle)
	#endregion
	if stagger_timer > 0:
		stagger_timer -= delta
	#else:
		#knockback_velocity = Vector2.ZERO
	
	var direction := Input.get_vector("left", "right","up","down")
	if not stagger :
		rotation += (-PI / 12 * sign(direction.x) - rotation) * delta * 5
		rotation = clamp(rotation, -PI / 12, PI / 12)
		knockback_velocity = Vector2.ZERO
		if direction:
			velocity = direction * SPEED * speed_mult
			player_anim.play("walk")
		else:
			velocity = velocity.move_toward(Vector2.ZERO, SPEED / 3)
			player_anim.play("idle")
	if stagger or knockback_velocity != Vector2.ZERO:
		velocity = knockback_velocity
		#knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, SPEED / 3)
	move_and_slide()

var tickDuration : float
func _process(delta: float) -> void:
	if c_state == State.DYING:
		return
	tickDuration += delta
	if iframe_timer > 0:
		iframe_timer -= delta
	#prepare_stats()
	#print(fmod(tickDuration, 100))
	#if (fmod(tickDuration, 100) > 1) :
		#tickDuration = 0
	for eff in plr_statuses:
		eff.process_effect(self, delta) 
			#NOTE: Consider changing this to a set interval, 
				#since this is already set to be called once a second
	for part in plr_parts:
		part.on_process(self, delta)

## leftovers of a bygone system... maybe it will find its use someday
func detect_thing(body:Node2D):
	if body is RockNode:
		body.on_detect()
		rocks.append(body)
	if body is Interactable:
		body.on_detect()
		interactables.append(body)
	if body is Pickup:
		body.on_detect()
		pickups.append(body)

## leftovers of a bygone system... maybe it will find its use someday
func undetect_thing(body:Node2D):
	if body is RockNode and rocks.has(body):
		body.on_undetect()
		rocks.erase(body)
	if body is Interactable and interactables.has(body):
		body.on_undetect()
		interactables.erase(body)
	if body is Pickup and pickups.has(body):
		body.on_undetect()
		pickups.erase(body)

func get_targeted_interactable() -> Interactable:
	var c_floor :Floor = Main.instance.current_floor
	var tiles :TileMapLayer = c_floor.current_layout.layout_tiles
	for interactable in c_floor.get_interactables():
		if get_targeted_tile() == interactable.get_current_tile() or get_current_tile() == interactable.get_current_tile():
			return interactable
	return null

func _input(event: InputEvent) -> void:
	if c_state == State.DYING:
		return
	for part in plr_parts:
		part.on_input(event,self)
	#region Inventory Control
	if event.is_action_pressed("drop_item") and Global.get_current_item():
		var pickup = Pickup.new_pickup(Global.get_current_item(),position)
		pickup.delay_before_sentience = 3
		Global.inv_manager.inventory[Global.current_item_index] = null
		
	var old_item = Global.get_current_item()
	var invmgr:InventoryManager = Global.inv_manager
	Global.current_item_index += roundi(Input.get_axis("inv_back","inv_forward"))
	for i: int in 9:
		if event.is_action_pressed("slot%s" % (i + 1)):
			if Input.is_action_pressed("send_to_other_row"):
				invmgr.swap_slots(Global.current_item_index, i,true)
			else:
				invmgr.swap_slots(Global.current_item_index, i,false)
			return
	#print(Global.current_item_index," ",invmgr.get_invrow_offset())
	if Global.current_item_index < 0 + invmgr.get_invrow_offset():
		Global.current_item_index = 8 + invmgr.get_invrow_offset() 
	if Global.current_item_index > 8 + invmgr.get_invrow_offset():
		Global.current_item_index = 0 + invmgr.get_invrow_offset()
	if event.is_action_pressed("change_invrow"):
		invmgr.current_row += 1
		if invmgr.current_row >= invmgr.max_invrows:
			Global.current_item_index -= Global.inv_manager.get_invrow_offset()
			invmgr.current_row = 0
		else:
			Global.current_item_index += Global.inv_manager.get_invrow_offset()
	if old_item != Global.get_current_item():
		if old_item:
			old_item.on_switch_away(self)
		if Global.get_current_item():
			Global.get_current_item().on_switch_to(self)
	#endregion

func request_mine_action(rock, strength):
	rock.on_mine(strength, self)

func aim_to_mouse() -> Vector2:
	return position.direction_to(get_global_mouse_position())
func aim_hand_to_mouse() -> Vector2:
	return get_hand_pos().direction_to(get_global_mouse_position())

func hurt(elm:ElementalType, source_position:Vector2, kb_force = 500):
	if iframe_timer > 0 or c_state == State.DYING: return
	Global.trigger_combat_state()
	stagger_timer = stagger_delay
	iframe_timer = IFRAMES
	#Test using player position for separting status vs. enemy damage
	#Revamp atk/def stat for player and enemies
	knockback_velocity = position.direction_to(source_position) * -kb_force
	knockless_hurt(elm)

func knockless_hurt(elm:ElementalType):
	if c_state == State.DYING:
		return
	var dmg_value:int = elm.damage
	if not elm.status_damage:
		for part in plr_parts:
			part.on_hurt(self, elm)
		dmg_value = roundi(max(1, elm.damage - (self.get_plr_Def())))
	Global.run_info.health -= dmg_value
	Global.popup_text(str(dmg_value),position,elm.color)
	check_for_death()
func true_damage(dmg:int):
	Global.run_info.health -= dmg
	Global.popup_text(str(dmg),position,Color.WHITE)
	check_for_death()

func check_for_death():
	if c_state == State.DYING: return
	if Global.run_info.health <= 0:
		c_state = State.DYING
		Main.instance.crafting_ui.close_crafting()
		Main.instance.parts_menu_ui.close_menu()
		player_anim.stop()
		player_anim.play("death")
		await player_anim.animation_finished
		Main.instance.game_over()
		plr_statuses.clear()

func heal(value):
	if c_state == State.DYING:
		return
	Global.popup_text(str("+",value),position,Color.GREEN)
	Global.run_info.health = min(Global.run_info.max_health, Global.run_info.health + value)

#Call this function from your enemy to give the player a status!
func suffer_effect(effect:StatusEffect) -> void :
	for part in plr_parts:
		part.on_suffer_effect(self, effect)
	StatusEffect.add_effect(plr_statuses, effect, self, null)

func save_effects() -> void:
	Global.save_plr_effects(self)

func retrieve_effects() -> void:
	plr_statuses = Global.load_plr_effects()
	for status in plr_statuses:
		status.on_refresh_floor(plr_statuses,self,null)

##Returns a Vector2i position on the tilemap. Use map_to_local to actually do things with it.
func get_current_tile() -> Vector2i:
	var c_floor :Floor = Main.instance.current_floor
	var tiles :TileMapLayer = c_floor.current_layout.layout_tiles
	var current_tile := tiles.local_to_map(position - small_position_offset)
	return current_tile

##Returns a Vector2i position on the tilemap. Use map_to_local to actually do things with it.
func get_targeted_tile() -> Vector2i:
	var target_tile = get_current_tile() + Vector2i(snapped_facing_dir)
	return target_tile

func react_to_element(type:ElementalType,is_status:bool = false):
	pass

func get_plr_Atk() -> float :
	return roundi(self.atk * self.atk_mod)

func get_plr_Def() -> float : 
	return roundi((self.def + brick_defense) * self.def_mod)

func prepare_stats() -> void :
	self.atk_mod = 1.0
	self.def_mod = 1.0

func apply_plr_atkMod(newMod:float) -> void:
	self.atk_mod += newMod

func apply_plr_defMod(newMod:float) -> void:
	self.def_mod += newMod

func apply_plr_speedMod(newMod: float) -> void:
	self.speed_mult = newMod

func reset_plr_speedMod() -> void :
	self.speed_mult = 1.0

#Let me know if you want me to move this somewhere else in the script
## Pulse the arm for juicy effect
func use_arm(time:float = 0.1):
	active_arm_length = arm_length_interact
	await get_tree().create_timer(time).timeout
	active_arm_length = arm_length

func load_limb_visuals(limbs:Array):
	var limb_visuals = [AdditionalArmsRight, AdditionalArmsRight]
	# Clear limbs
	for visual in limb_visuals:
		for child in visual.get_children():
			child.queue_free()
	
	var iter_arms = 0
	var iter_legs = 0
	for i in limbs.size():
		var limb_instance = limb_visual.instantiate()
		
		var arms = [ArmLeft, ArmRight]
		var legs = [LegLeft, LegRight]
		var addt_arms = [AdditionalArmsLeft, AdditionalArmsRight]
		var addt_legs = [AdditionalLegsLeft, AdditionalLegsRight]
		
		var limbs_array = null
		var addt = null
		
		var side = 0
		match limbs[i].part_type:
			"arm":
				limbs_array = arms
				addt = addt_arms
				
				side = iter_arms % 2
				
				if iter_arms == 0:
					ArmLeft.source_limb = limbs[i]
					iter_arms += 1
					continue
				elif iter_arms == 1:
					ArmRight.source_limb = limbs[i]
					iter_arms += 1
					continue
				
				iter_arms += 1
			"leg":
				limbs_array = legs
				addt = addt_legs
				
				side = iter_legs % 2
				
				if iter_legs == 0:
					LegLeft.source_limb = limbs[i]
					iter_legs += 1
					continue
				elif iter_legs == 1:
					LegRight.source_limb = limbs[i]
					iter_legs += 1
					continue
				
				iter_legs += 1
		
		var parent = addt[side]
		var limb = limbs_array[side]
		
		parent.add_child(limb_instance)
		limb_instance.Origin = limb.Origin
		limb_instance.modulate.v = max(0, 1 - int( (i + 1) / 2) * 0.1)

func get_hand_pos()->Vector2:
	return hand_spot.global_position
