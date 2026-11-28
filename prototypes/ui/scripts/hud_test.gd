extends Node

# Get the HUD scene
@onready var hud = $HUD
# Get the inventory scene
@onready var inventory = $Inventory
# Store the mouse mode before opening the inventory
var previous_mouse_mode = Input.MOUSE_MODE_VISIBLE
func _ready():
	var content = JSON.parse_string(FileAccess.get_file_as_string("res://test_data/content.json"))
	# Simulate all the descriptions
	var collected_ids: Array[String] = ["fire_1987", "curator_missing", "escape_future"]
	# Display the collected descriptions
	inventory.update_inventory(collected_ids, content["cards"])

func _process(_delta):
	# Check if the player presses I
	if Input.is_action_just_pressed("inventory"):
		if inventory.is_inventory_open():
			# Close inventory and resume gameplay
			inventory.close_inventory()
			get_tree().paused = false
			# Restore the previous mouse mode
			Input.mouse_mode = previous_mouse_mode
			print("Inventory closed - Gameplay resumed")
		else:
			# Save the current mouse mode
			previous_mouse_mode = Input.mouse_mode
			# Open inventory and pause gameplay
			inventory.open_inventory()
			get_tree().paused = true
			# Make the mouse cursor visible
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			print("Inventory opened - Gameplay paused")
		return
	# Ignore gameplay inputs while inventory is open
	if inventory.is_inventory_open():
		return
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
	# Test pause input and reset the HUD
	if Input.is_action_just_pressed("pause"):
		print("Esc - Pause")
		hud.hide_interaction_prompt()
		hud.update_objective("Explore the museum")
