extends Node

# Get the HUD scene
@onready var hud = $HUD
# Get the inventory scene
@onready var inventory = $Inventory

# Check for keyboard inputs every frame
func _process(_delta):
	# Test forward movement input
	if Input.is_action_just_pressed("move_forward"):
		print("W - Move Forward")
		hud.show_interaction_prompt("[E] Inspect Exhibit")
	# Test backward movement input
	if Input.is_action_just_pressed("move_backward"):
		print("S - Move Backward")
		hud.hide_interaction_prompt()

	# Test left movement input
	if Input.is_action_just_pressed("move_left"):
		print("A - Move Left")
		hud.show_interaction_prompt("[E] Collect Description")

	# Test right movement input
	if Input.is_action_just_pressed("move_right"):
		print("D - Move Right")
		hud.show_interaction_prompt("[E] Place Description")

	# Test the interaction input and update objective
	if Input.is_action_just_pressed("interact"):
		print("E - Interact")
		hud.update_objective("Find the fire description")

	# Test the inventory input by opening and closing it
	if Input.is_action_just_pressed("inventory"):
		print("I - Inventory")
		inventory.toggle_inventory()

	# Test pause input and reset the HUD
	if Input.is_action_just_pressed("pause"):
		print("Esc - Pause")
		hud.hide_interaction_prompt()
		hud.update_objective("Explore the museum")
