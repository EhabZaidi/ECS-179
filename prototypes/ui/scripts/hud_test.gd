extends Node

@onready var hud = $HUD
@onready var inventory = $Inventory

# Load puzzle state for testing
var puzzle_state = preload("res://test_data/puzzle_state.gd").new()
# Store description data
var cards: Array = []
# Remember which object the player is interacting with
var current_target: String = ""
# Remember the mouse mode before opening inventory
var previous_mouse_mode = Input.MOUSE_MODE_VISIBLE

func _ready():
	# Load description data
	var content = JSON.parse_string(FileAccess.get_file_as_string("res://test_data/content.json"))
	cards = content["cards"]
	# Update the UI whenever the puzzle state changes
	puzzle_state.changed.connect(update_ui)
	# Display the initial inventory and objective
	update_ui()

func _process(_delta):
	# Open and close the inventory
	if Input.is_action_just_pressed("inventory"):
		if inventory.is_inventory_open():
			inventory.close_inventory()
			get_tree().paused = false
			Input.mouse_mode = previous_mouse_mode
			print("Inventory closed - Gameplay resumed")
		else:
			previous_mouse_mode = Input.mouse_mode
			inventory.open_inventory()
			get_tree().paused = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			print("Inventory opened - Gameplay paused")
		return

	# Prevent gameplay inputs while reading
	if inventory.is_inventory_open():
		return

	# Simulate approaching the fire description
	if Input.is_action_just_pressed("move_left"):
		current_target = "fire_description"
		hud.show_interaction_prompt("[E] Collect Description")
		print("A - Approach fire description")
		# Approach the curator description
	if Input.is_action_just_pressed("test_curator_description"):
		current_target = "curator_description"
		hud.show_interaction_prompt("[E] Collect Description")
	# Simulate approaching the correct exhibit
	if Input.is_action_just_pressed("move_right"):
		current_target = "fire_exhibit"
		hud.show_interaction_prompt("[E] Place Description")
		print("D - Approach fire exhibit")
	# Approach the curator exhibit
	if Input.is_action_just_pressed("move_forward"):
		current_target = "curator_exhibit"
		hud.show_interaction_prompt("[E] Place Description")
	# Simulate moving away from an object
	if Input.is_action_just_pressed("move_backward"):
		current_target = ""
		hud.hide_interaction_prompt()
		print("S - Move away")
	# Interact with the current object
	if Input.is_action_just_pressed("interact"):
		interact_with_target()
	# Clear the current interaction
	if Input.is_action_just_pressed("pause"):
		current_target = ""
		hud.hide_interaction_prompt()
		hud.hide_feedback()

# Update the inventory and objective using the puzzle state
func update_ui():
	inventory.update_inventory(puzzle_state.inventory, cards)
	hud.update_objective(puzzle_state.objective())


# Interact with the current object
func interact_with_target():
	if current_target == "fire_description":
		collect_description("fire_1987")

	elif current_target == "curator_description":
		collect_description("curator_missing")

	elif current_target == "fire_exhibit":
		place_description("fire_exhibit")

	elif current_target == "curator_exhibit":
		place_description("curator_exhibit")

# Collect a description
func collect_description(card_id: String):
	# Check whether a new description was collected
	var previous_count = puzzle_state.inventory.size()
	var message = puzzle_state.collect_card(card_id)
	var success = puzzle_state.inventory.size() > previous_count
	hud.show_feedback(message, success)
	print(message)

# Try to place the selected description
func place_description(exhibit_id: String):
	# Get description selected by the player
	var card_id = inventory.get_selected_card_id()
	# Make sure description has been selected
	if card_id == "":
		hud.show_feedback("Select a description from your inventory first.", false)
		return
	# Store previous exhibit states
	var previous_fire = puzzle_state.fire_rewritten
	var previous_curator = puzzle_state.curator_rewritten
	# Attempt placeing puzzle state
	var message = puzzle_state.place_card(exhibit_id, card_id)
	var success = false

	if exhibit_id == "fire_exhibit":
		success = puzzle_state.fire_rewritten && !previous_fire

	elif exhibit_id == "curator_exhibit":
		success = puzzle_state.curator_rewritten && !previous_curator

	hud.show_feedback(message, success)
	print(message)
