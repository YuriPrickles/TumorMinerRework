class_name CraftingUI
extends Control

@export var grid_container: GridContainer
@export var ingredients_container: GridContainer
@export var crafting_recipe_button: PackedScene
@export var item_name: RichTextLabel
@export var item_texture: TextureRect
@export var item_description: RichTextLabel
@export var craft_button: Button
@export var glossary_button: Button

var loaded_recipes:Array[Recipe]
var target_recipe:Recipe = null

var displaying_glossary:bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	craft_button.pressed.connect(craft)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func open_crafting():
	reload()
	show()
	get_tree().paused = true

func close_crafting():
	hide()
	if not Main.instance.in_menu:
		get_tree().paused = false

func reload():
	if target_recipe and not target_recipe.check_craftable():
		target_recipe = null
		item_name.text = ""
		item_texture.texture = null
		item_description.text = ""
	loaded_recipes.clear()
	for child in grid_container.get_children():
		child.queue_free()
	for child in ingredients_container.get_children():
		child.queue_free()
	for recipe in Recipe.recipes:
		if displaying_glossary or recipe.check_craftable():
			loaded_recipes.append(recipe)
	
	for recipe in loaded_recipes:
		var button:CraftingRecipeButton = crafting_recipe_button.instantiate()
		button.texture_normal = recipe.result_item.texture
		button.pressed.connect(update_results.bind(recipe))
		button.stack_number.text = "[right]%s" % recipe.result_item.stack
		button.name_display.text = recipe.result_item.name
		if not recipe.check_craftable():
			var sbox:StyleBoxFlat = button.panel.get_theme_stylebox("panel").duplicate()
			sbox.border_color = Color("ff545dac")
			(button.panel.remove_theme_stylebox_override("panel"))
			(button.panel.add_theme_stylebox_override("panel",sbox))
		else:
			var sbox:StyleBoxFlat = button.panel.get_theme_stylebox("panel").duplicate()
			sbox.border_color = Color("54ff82ac")
			(button.panel.remove_theme_stylebox_override("panel"))
			(button.panel.add_theme_stylebox_override("panel",sbox))
		grid_container.add_child(button)
	
	
	if displaying_glossary:
		glossary_button.text = "View Craftable Only"
	else:
		glossary_button.text = "View Recipe Glossary"

func update_results(recipe:Recipe):
	target_recipe = recipe
	item_name.text = "[center]%s" % recipe.result_item.name
	item_texture.texture = recipe.result_item.texture
	item_description.text = "[center][font_size=32]%s" % recipe.result_item.description
	if recipe.result_item is Pickaxe and (recipe.result_item as Pickaxe).strength:
		item_description.text += "\n[font_size=32][br][color=gray]Mining Power: " + str((recipe.result_item as Pickaxe).strength)
		if recipe.result_item.use_delay:
			item_description.text += "\n[font_size=32][color=gray]Use Speed: " + str(recipe.result_item.use_delay)
	if recipe.result_item.damage:
		item_description.text += "\n[font_size=32][br][color=gray]Damage: " + str(recipe.result_item.damage)
		if recipe.result_item.use_delay:
			item_description.text += "\n[font_size=32][color=gray]Use Speed: " + str(recipe.result_item.use_delay)

	craft_button.visible = recipe.check_craftable()
	
	for child in ingredients_container.get_children():
		child.queue_free()
	
	if recipe.health_requirement:
		var button:CraftingRecipeButton = crafting_recipe_button.instantiate()
		button.texture_normal = load("res://Assets/Temporary/heart.png")
		button.stack_number.text = str(recipe.health_requirement)
		button.name_display.text = "Costs %s HP" % recipe.health_requirement
		ingredients_container.add_child(button)
	
	for ingredient in recipe.ingredient_list:
		var button:CraftingRecipeButton = crafting_recipe_button.instantiate()
		var instance = ingredient.new()
		button.texture_normal = instance.texture
		button.stack_number.text = "[right]%s" % recipe.ingredient_list[ingredient]
		button.name_display.text = instance.name
		ingredients_container.add_child(button)

func craft():
	if not target_recipe: return
	if target_recipe.craft_item():
		reload()


func _on_glossary_button_pressed() -> void:
	displaying_glossary = !displaying_glossary
	reload()
