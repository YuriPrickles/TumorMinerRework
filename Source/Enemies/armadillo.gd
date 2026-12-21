class_name Armadillo
extends Enemy
@export var hitbox: CollisionShape2D
@export var detection_range: Area2D
@export var ground_pound_area: Area2D
@export var initial_ball_health:int
var ball_health = 0
enum State {
	IDLE,
	CHASING,
	GROUNDPOUND,
	BALL_TRANSITION,
	BALL,
	STUN,
	STUN_RECOVER
}
var c_state:State = State.IDLE
var plr_in_bite_range = false
var ground_pound_cooldown_timer:float = 0
const BITE_COOLDOWN:float = 3
var times_hit : int = 0
const HITS_TO_SCARE = 3
var stun_timer:float = 0
const STUN_COOLDOWN:float = 5

func _ready() -> void:
	super()
	detection_range.body_entered.connect(
		func(body):
			if body is Player and not c_state == State.GROUNDPOUND and not c_state == State.BALL and not c_state == State.BALL_TRANSITION and not c_state == State.STUN:
				c_state = State.CHASING
	)
	#detection_range.body_exited.connect(
	#	func(body):
	#		if body is Player:
	#			pass
	#)
	ground_pound_area.body_entered.connect(
		func(body):
			if body is Player:
				check_for_groundpound()
	)
func check_for_groundpound():
	if ground_pound_cooldown_timer <= 0 and not c_state == State.GROUNDPOUND and not c_state == State.BALL and not c_state == State.BALL_TRANSITION and not c_state == State.STUN:
		start_ground_pound()
func _process(delta: float) -> void:
	super(delta)
	if stun_timer > 0:
		stun_timer -= delta
	elif c_state == State.STUN:
		c_state = State.STUN_RECOVER
		enemy_sprite.force_animate("post_stun_idle")
		await enemy_sprite.animation_player.animation_finished
		ground_pound_cooldown_timer = BITE_COOLDOWN
		c_state = State.CHASING
	if ground_pound_cooldown_timer > 0:
		ground_pound_cooldown_timer -= delta
func _physics_process(delta: float) -> void:
	super(delta)
	var plr : Player = Main.instance.get_player()
	if ground_pound_area.get_overlapping_bodies().has(plr):
		check_for_groundpound()
	enemy_sprite.sprite.flip_h = sign(velocity.x) > 0
	if c_state == State.STUN:
		velocity = Vector2.ZERO
		move_and_collide(velocity * delta)
		return
	if c_state == State.CHASING or c_state == State.BALL:
		basic_movement(delta)
	if c_state == State.CHASING:
		enemy_sprite.animate("walk")
	if override_velocity != Vector2.ZERO:
		velocity = override_velocity
		move_and_collide(velocity * delta)
var override_velocity:Vector2

func set_hitbox_disabled(value:bool):
	hitbox.disabled = value
func start_ground_pound():
	if c_state == State.STUN: return
	var plr : Player = Main.instance.get_player()
	call_deferred("set_hitbox_disabled",true)
	c_state = State.GROUNDPOUND
	enemy_sprite.force_animate("ground_pound")
	await enemy_sprite.hit
	override_velocity = position.direction_to(plr.position) * (3 * movement_speed)
	await enemy_sprite.hit
	override_velocity = Vector2.ZERO
	await enemy_sprite.hit
	var bodies = ground_pound_area.get_overlapping_bodies()
	plr_in_bite_range = bodies.has(plr)
	if plr_in_bite_range:
		plr.hurt(ElementalType.ET_Neutral.new(15,plr), position)
	var flr : Floor = Main.instance.current_floor
	for rock in flr.get_rock_nodes():
		if bodies.has(rock):
			rock.on_mine(3, Main.instance.get_player())
	await enemy_sprite.animation_player.animation_finished
	call_deferred("set_hitbox_disabled",false)
	ground_pound_cooldown_timer = BITE_COOLDOWN
	if c_state == State.GROUNDPOUND:
		enemy_sprite.animate("walk")
		c_state = State.CHASING
	velocity = Vector2.ZERO

func on_collide_player(plr:Player):
	if c_state == State.BALL:
		plr.hurt(ElementalType.ET_Neutral.new(5,plr), position)

func curl_into_ball():
	if c_state == State.BALL_TRANSITION or c_state == State.BALL:
		return
	c_state = State.BALL_TRANSITION
	enemy_sprite.force_animate("scare")
	await enemy_sprite.hit
	ball_health = initial_ball_health
	c_state = State.BALL
	await enemy_sprite.animation_player.animation_finished
	enemy_sprite.animate("ball_idle")

func unball():
	if c_state == State.STUN:
		return
	c_state = State.BALL_TRANSITION
	enemy_sprite.force_animate("pre_stun_idle")
	await enemy_sprite.animation_player.animation_finished
	c_state = State.STUN
	stun_timer = STUN_COOLDOWN
	enemy_sprite.force_animate("stun_idle")

func on_hurt(damage:int, source):
	super(damage,source)
	if c_state != State.BALL and c_state != State.BALL_TRANSITION and c_state != State.STUN:
		times_hit += 1
		if times_hit >= HITS_TO_SCARE:
			times_hit = 0
			curl_into_ball()

func knockless_hurt(elm:ElementalType):
	if c_state == State.BALL or c_state == State.BALL_TRANSITION:
		elm.damage = 1
	super(elm)

func on_mine(strength:int):
	if c_state == State.BALL:
		ball_health -= strength
		Global.popup_text(str(strength),position - Vector2(0,64),Color.WEB_GRAY)

		if ball_health <= 0:
			unball()
	
func is_mineable(target_tile:Vector2i):
	if super(target_tile):
		if target_tile.distance_to(get_current_tile()) <= 2:
			return true
	return false
