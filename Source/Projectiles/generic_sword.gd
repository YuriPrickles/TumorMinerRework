class_name GenericSwordProjectile
extends Projectile

@export var sword_texture:Texture2D
@export var sprite: Sprite2D


var rotation_start:float
var swing_time:float

func _ready() -> void:
	super()
	body_entered.connect(check_collision)
	var hypotenuse = sqrt(
		pow(sword_texture.get_size().x,2) + pow(sword_texture.get_size().y,2)
		)
	#sprite.position = Vector2(0,-hypotenuse)
	sprite.offset = sword_texture.get_size() / 2
	sprite.offset.y *= -1
	(collision_shape.shape as RectangleShape2D).size.y = hypotenuse
	collision_shape.position.y = hypotenuse / -2
	rotation_start = wrapf(wrapf(velocity.angle(),0,TAU) + deg_to_rad(90),0,TAU)
	if rotation_start + rotation_sweep_angle > TAU:
		rotation_start = wrapf(rotation_start - rotation_sweep_angle * 2,0,TAU)
		rotation_sweep_angle *= 1
	print(rad_to_deg(rotation_start), "  ", rad_to_deg(wrapf(velocity.angle(),0,TAU)),"  ",rad_to_deg(rotation_sweep_angle))
	sword_tween()

var rotation_sweep_angle:float = deg_to_rad(135)
func _physics_process(delta: float) -> void:
	super(delta)
	#rotation = wrapf(rotation,0,TAU)
func sword_tween():
	var tween = create_tween()
	tween.tween_property(self, "rotation", rotation_start + rotation_sweep_angle,swing_time).set_ease(Tween.EASE_OUT)
	tween.tween_callback(destroy)
func movement():
	position = Main.instance.get_player().hand_spot.global_position

func tick_down(delta:float):
	pass
