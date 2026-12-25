class_name FireAnt
extends Enemy

@export var fireball_scene :PackedScene
@export var detection_range: Area2D

enum State {
	IDLE,
	CHASING,
	SHOOTING,
	DONE_SHOOTING,
	DYING
}

var c_state:State = State.IDLE
const FIRESHOT_DELAY : float = 3.0
var fireshot_timer : float = FIRESHOT_DELAY

func _ready() -> void:
	super()
	detection_range.body_entered.connect(
		func(body):
			if body is Player and c_state == State.IDLE:
				c_state = State.CHASING
	)
func _process(delta: float) -> void:
	super(delta)
	if c_state == State.CHASING:
		if c_state == State.CHASING and fireshot_timer > 0:
			fireshot_timer -= delta
		else:
			c_state = State.SHOOTING

func _physics_process(delta: float) -> void:
	super(delta)
	enemy_sprite.sprite.flip_h = sign(velocity.x) > 0
	var plr = Main.instance.get_player()
	match c_state:
		State.IDLE:
			enemy_sprite.force_animate("walk")
		State.CHASING:
			enemy_sprite.force_animate("walk")
			if get_current_tile().distance_to(plr.get_current_tile()) > 2:
				basic_movement(delta)
			else:
				var dir = plr.position.direction_to(position)
				velocity = velocity.move_toward(dir * movement_speed,delta * acceleration)
				move_and_slide()
		State.SHOOTING:
			c_state = State.DONE_SHOOTING
			velocity = Vector2.ZERO
			enemy_sprite.force_animate("shoot")
			await enemy_sprite.hit
			var plr_dir:Vector2 = position.direction_to(plr.position) * 7
			Projectile.new_projectile(fireball_scene,position,plr_dir)
			fireshot_timer = FIRESHOT_DELAY
			c_state = State.CHASING
