extends Node

# Get all UI scenes
@onready var hud = $HUD
@onready var inventory = $Inventory
@onready var pause_menu = $PauseMenu
@onready var capture_screen = $CaptureScreen
@onready var ending_screen = $EndingScreen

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
	# Connect capture screen signals
	capture_screen.retry_requested.connect(retry_game)
	capture_screen.restart_requested.connect(restart_game)
	capture_screen.quit_requested.connect(quit_game)
	# Connect ending screen signals
	ending_screen.restart_requested.connect(restart_game)
	ending_screen.quit_requested.connect(quit_game)
	# Display initial inventory and objective
	update_ui()

func _process(_delta):
	# Block gameplay when captured or escaped
	if capture_screen.is_capture_screen_open():
		return
	if ending_screen.is_ending_screen_open():
		return
	# Check if player presses Escape
	if Input.is_action_just_pressed("pause"):
		if pause_menu.is_pause_menu_open():
			resume_game()
		elif inventory.is_inventory_open():
			close_inventory()
		else:
			pause_game()
		return

	# Block gameplay while pause menu is open
	if pause_menu.is_pause_menu_open():
		return
	# Open or close inventory
	if Input.is_action_just_pressed("inventory"):
		if inventory.is_inventory_open():
			close_inventory()
		else:
			open_inventory()
		return
	# Block gameplay while inventory is open
	if inventory.is_inventory_open():
		return
	# Simulate remaining gameplay events
	if Input.is_action_just_pressed("test_capture"):
		capture_player()
		return
	if Input.is_action_just_pressed("test_take_key"):
		collect_archive_key()
		return
	if Input.is_action_just_pressed("test_enter_archive"):
		enter_archive()
		return
	if Input.is_action_just_pressed("test_exit_museum"):
		exit_museum()
		return
	# Approach fire description
	if Input.is_action_just_pressed("move_left"):
		current_target = "fire_description"
		hud.show_interaction_prompt("[E] Collect Description")
	# Approach curator description
	if Input.is_action_just_pressed("test_curator_description"):
		current_target = "curator_description"
		hud.show_interaction_prompt("[E] Collect Description")
	# Approach final description
	if Input.is_action_just_pressed("test_final_description"):
		current_target = "final_description"
		hud.show_interaction_prompt("[E] Collect Description")
	# Approach fire exhibit
	if Input.is_action_just_pressed("move_right"):
		current_target = "fire_exhibit"
		hud.show_interaction_prompt("[E] Place Description")
	# Approach curator exhibit
	if Input.is_action_just_pressed("move_forward"):
		current_target = "curator_exhibit"
		hud.show_interaction_prompt("[E] Place Description")
	# Approach final exhibit
	if Input.is_action_just_pressed("test_final_exhibit"):
		current_target = "final_exhibit"
		hud.show_interaction_prompt("[E] Place Description")
	# Move away from current object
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

# Simulate Collector capturing the player
func capture_player():
	var message = puzzle_state.capture()
	# Display feedback if capture was unsuccessful
	if !puzzle_state.captured:
		hud.show_feedback(message, false)

	print(message)

# Open capture screen
func show_capture_screen():
	# Avoid opening the same screen again
	if capture_screen.is_capture_screen_open():
		return

	# Save mouse mode if gameplay is running
	if !get_tree().paused:
		previous_mouse_mode = Input.mouse_mode

	# Close other menus
	inventory.close_inventory()
	pause_menu.close_pause_menu()
	ending_screen.close_ending_screen()

	# Clear current interaction
	clear_interaction()

	# Open capture screen and pause gameplay
	capture_screen.open_capture_screen()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Retry from checkpoint
func retry_game():
	# Make sure player has been captured
	if !puzzle_state.captured:
		return
	# Retry using existing puzzle state
	var message = puzzle_state.retry()
	# Close capture screen
	capture_screen.close_capture_screen()
	# Clear interaction and resume gameplay
	clear_interaction()
	resume_game()
	# Display retry feedback
	hud.show_feedback(message, true)
	print(message)

# Collect the archive key
func collect_archive_key():
	var previous_key = puzzle_state.has_archive_key
	var message = puzzle_state.take_key()
	# Check whether key was collected
	var success = puzzle_state.has_archive_key && !previous_key
	hud.show_feedback(message, success)
	print(message)

# Enter the central archive
func enter_archive():
	var previous_archive = puzzle_state.archive_entered
	var message = puzzle_state.enter_archive()
	# Check whether archive was entered
	var success = puzzle_state.archive_entered && !previous_archive
	hud.show_feedback(message, success)
	print(message)

# Attempt to escape the museum
func exit_museum():
	var message = puzzle_state.exit_museum()
	# Display feedback if exit is still locked
	if !puzzle_state.escaped:
		hud.show_feedback(message, false)
	print(message)

# Open ending screen
func show_ending_screen():
	# Avoid opening the same screen again
	if ending_screen.is_ending_screen_open():
		return
	# Save mouse mode if gameplay is running
	if !get_tree().paused:
		previous_mouse_mode = Input.mouse_mode
	# Close other menus
	inventory.close_inventory()
	pause_menu.close_pause_menu()
	capture_screen.close_capture_screen()
	# Clear current interaction
	clear_interaction()
	# Open ending screen and pause gameplay
	ending_screen.open_ending_screen()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Clear interaction and feedback
func clear_interaction():
	current_target = ""
	hud.hide_interaction_prompt()
	hud.hide_feedback()

# Restart the game
func restart_game():
	# Reset puzzle progression and inventory
	puzzle_state.restart()
	# Reset current interaction
	clear_interaction()
	# Close menus
	inventory.close_inventory()
	capture_screen.close_capture_screen()
	ending_screen.close_ending_screen()
	# Resume gameplay
	resume_game()
	print("Game restarted")
# Close running game
func quit_game():
	get_tree().quit()
# Update the UI using puzzle state
func update_ui():
	inventory.update_inventory(puzzle_state.inventory, cards)
	hud.update_objective(puzzle_state.objective())
	# Display screen based on puzzle state
	if puzzle_state.captured:
		show_capture_screen()
	elif puzzle_state.escaped:
		show_ending_screen()
# Interact with current object
func interact_with_target():
	if current_target == "fire_description":
		collect_description("fire_1987")
	elif current_target == "curator_description":
		collect_description("curator_missing")
	elif current_target == "final_description":
		collect_description("escape_future")
	elif current_target == "fire_exhibit":
		place_description("fire_exhibit")
	elif current_target == "curator_exhibit":
		place_description("curator_exhibit")
	elif current_target == "final_exhibit":
		place_description("final_exhibit")

# Collect a description
func collect_description(card_id: String):
	var previous_count = puzzle_state.inventory.size()
	var message = puzzle_state.collect_card(card_id)
	var success = puzzle_state.inventory.size() > previous_count
	hud.show_feedback(message, success)
	print(message)

# Attempt placement
func place_description(exhibit_id: String):
	# Get selected description
	var card_id = inventory.get_selected_card_id()
	# Make sure description is selected
	if card_id == "":
		hud.show_feedback("Select a description from your inventory first.", false)
		return

	# Store previous exhibit states
	var previous_fire = puzzle_state.fire_rewritten
	var previous_curator = puzzle_state.curator_rewritten
	var previous_final = puzzle_state.final_rewritten

	# Attempt placement
	var message = puzzle_state.place_card(exhibit_id, card_id)
	var success = false

	# Check whether exhibit was rewritten
	if exhibit_id == "fire_exhibit":
		success = puzzle_state.fire_rewritten && !previous_fire
	elif exhibit_id == "curator_exhibit":
		success = puzzle_state.curator_rewritten && !previous_curator
	elif exhibit_id == "final_exhibit":
		success = puzzle_state.final_rewritten && !previous_final
	hud.show_feedback(message, success)
	print(message)
