class_name Item
extends Resource

const subclasses:Array[String]=[
	"Item", "Pickaxe", "Part"
]
static var items:Array[Script]
static func register_item(script:Script):
	if items.has(script): return
	items.append(script)

enum Type {
	NONE,
	MINING,
	UTILITY,
	WEAPON,
	MATERIAL,
	CONSUMABLE,
	PART
}

enum AnimationType {
	NONE,
	INVISIBLE,
	PICKAXE,
	EAT,
	RAISE
}

@export var name : String:
	get:
		return Main.main_lang.get_dialog("ITEM_%s" % get_item_class_name().to_upper())
@export var description : String:
	get:
		return Main.main_lang.get_dialog("ITEM_DESC_%s" % get_item_class_name().to_upper())
@export var max_stack : int = 1
@export var texture : Texture2D
@export var type : Type = Type.NONE
@export var anim_type: AnimationType = AnimationType.NONE
@export var use_delay: float = 1
@export var consumable: bool = false
@export var auto_use:bool = false

@export var damage: int = 0
@export var food_value: int = 0
var stack: int = 1:
	set(value):
		if value > max_stack:
			stack = max_stack
			return
		stack = value

var fail_use:bool

func get_full_description():
	var full_desc:String = ""
	full_desc += "[font_size=48]%s[font_size=32][br]" % name
	full_desc += "%s[font_size=24][br]" % description
	if self is Pickaxe and (self as Pickaxe).strength:
		full_desc += "[br][color=gray]Mining Power: " + str((self as Pickaxe).strength)
		if use_delay:
			full_desc += "[br][color=gray]Use Speed: " + str(use_delay)
	if damage:
		full_desc += "[br][color=gray]Damage: " + str(damage)
		if use_delay:
			full_desc += "[br][color=gray]Use Speed: " + str(use_delay)
	return full_desc

func _init(stk:int = 1) -> void:
	texture = get_texture()
	stack = stk
	if not type:
		type = Type.MATERIAL

func get_texture() -> Texture2D:
	return load("%s/%s.png" % [
		Global.items_texture_path,
		get_item_class_name().to_snake_case()
		])

func on_switch_to(plr:Player):
	pass

func on_switch_away(plr:Player):
	pass

func use_item(plr:Player) -> bool:
	if consumable:
		on_consume(plr)
		await plr.held_item.do_animation(self)
	else:
		await plr.held_item.do_animation(self)
	return true

func shift_use_item(plr:Player) -> bool:
	if consumable:
		on_consume(plr)
		await plr.held_item.do_animation(self)
	else:
		await plr.held_item.do_animation(self)
	return true

func on_consume(plr:Player):
	if fail_use: return
	stack -= 1
	Global.inv_manager.validate_item_slot(self)

func can_use_item() -> bool:
	if anim_type == AnimationType.NONE or Main.instance.inventory_ui.button.is_hovered():
		return false
	return true

func can_use_shift() -> bool:
	return false

func get_item_class_name() -> String:
	return(get_script() as Script).get_global_name()

func add_recipes():
	pass
