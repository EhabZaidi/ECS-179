extends Node

# Get UI scenes
@onready var hud = $HUD
@onready var inventory = $Inventory
@onready var pause_menu = $PauseMenu

# Load puzzle state
var puzzle_state = preload("res://test_data/puzzle_state.gd").new()

# Store description data
var cards: Array = []

# Remember the current interaction target
var current_target: String = ""

# Store the previous mouse mode
var previous_mouse_mode = Input.MOUSE_MODE_VISIBLE

func _ready():
	# Load description data
	var content = JSON.parse_string(FileAccess.get_file_as_string("res://test_data/content.json"))
	cards = content["cards"]
	# Connect puzzle state to UI
	puzzle_state.changed.connect(update_ui)
	# Connect pause menu signals
	pause_menu.resume_requested.connect(resume_game)
	pause_menu.restart_requested.connect(restart_game)
	pause_menu.quit_requested.connect(quit_game)
	# Display initial inventory and objective
	update_ui()

func _process(_delta):
	# Check if player presses Escape
	if Input.is_action_just_pressed("pause"):
		if pause_menu.is_pause_menu_open():
			resume_game()
		elif inventory.is_inventory_open():
			close_inventory()
		else:
			pause_game()
		return

	# Block gameplay and inventory inputs while paused
	if pause_menu.is_pause_menu_open():
		return

	# Open or close inventory
	if Input.is_action_just_pressed("inventory"):
		if inventory.is_inventory_open():
			close_inventory()
		else:
			open_inventory()
		return

	# Block gameplay inputs while inventory is open
	if inventory.is_inventory_open():
		return

	# Approach fire description
	if Input.is_action_just_pressed("move_left"):
		current_target = "fire_description"
		hud.show_interaction_prompt("[E] Collect Description")

	# Approach curator description
	if Input.is_action_just_pressed("test_curator_description"):
		current_target = "curator_description"
		hud.show_interaction_prompt("[E] Collect Description")

	# Approach fire exhibit
	if Input.is_action_just_pressed("move_right"):
		current_target = "fire_exhibit"
		hud.show_interaction_prompt("[E] Place Description")

	# Approach curator exhibit
	if Input.is_action_just_pressed("move_forward"):
		current_target = "curator_exhibit"
		hud.show_interaction_prompt("[E] Place Description")

	# Move away from the current object
	if Input.is_action_just_pressed("move_backward"):
		current_target = ""
		hud.hide_interaction_prompt()

	# Interact with current object
	if Input.is_action_just_pressed("interact"):
		interact_with_target()

# Open inventory and pause gameplay
func open_inventory():
	previous_mouse_mode = Input.mouse_mode
	inventory.open_inventory()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("Inventory opened")

# Close inventory and resume gameplay
func close_inventory():
	inventory.close_inventory()
	get_tree().paused = false
	Input.mouse_mode = previous_mouse_mode
	print("Inventory closed")

# Open pause menu and pause gameplay
func pause_game():
	previous_mouse_mode = Input.mouse_mode
	pause_menu.open_pause_menu()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.hide_feedback()
	print("Game paused")

# Close pause menu and resume gameplay
func resume_game():
	pause_menu.close_pause_menu()
	get_tree().paused = false
	Input.mouse_mode = previous_mouse_mode
	print("Game resumed")

# Restart the game
func restart_game():
	# Reset puzzle progress and inventory
	puzzle_state.restart()
	# Reset the current interaction and HUD
	current_target = ""
	hud.hide_interaction_prompt()
	hud.hide_feedback()
	# Close menus and resume gameplay
	inventory.close_inventory()
	resume_game()
	print("Game restarted")

# Close running game
func quit_game():
	get_tree().quit()

# Update inventory and objective using puzzle state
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
# Attempt to place the selected description
func place_description(exhibit_id: String):
	# Get the selected description
	var card_id = inventory.get_selected_card_id()
	# Make sure a description has been selected
	if card_id == "":
		hud.show_feedback("Select a description from your inventory first.", false)
		return

	# Store previous exhibit states
	var previous_fire = puzzle_state.fire_rewritten
	var previous_curator = puzzle_state.curator_rewritten

	# Attempt placement
	var message = puzzle_state.place_card(exhibit_id, card_id)
	var success = false

	# Check whether the exhibit was rewritten
	if exhibit_id == "fire_exhibit":
		success = puzzle_state.fire_rewritten && !previous_fire
	elif exhibit_id == "curator_exhibit":
		success = puzzle_state.curator_rewritten && !previous_curator
	hud.show_feedback(message, success)
	print(message)
