extends Node

# Signals for gameplay controller
signal retry_world_requested(checkpoint)
signal restart_world_requested

# Get all UI scenes
@onready var hud = $HUD
@onready var inventory = $Inventory
@onready var pause_menu = $PauseMenu
@onready var capture_screen = $CaptureScreen
@onready var ending_screen = $EndingScreen

# Store description data
var cards: Array = []
# Store previous mouse mode
var previous_mouse_mode = Input.MOUSE_MODE_VISIBLE


func _ready():
	# Load shared narrative content
	var content = JSON.parse_string(
		FileAccess.get_file_as_string("res://systems/content.json")
	)
	cards = content["cards"]

	# Connect to the shared gameplay state
	GameState.changed.connect(update_ui)
	# Connect pause menu
	pause_menu.resume_requested.connect(resume_game)
	pause_menu.restart_requested.connect(restart_game)
	pause_menu.quit_requested.connect(quit_game)
	# Connect capture screen
	capture_screen.retry_requested.connect(retry_game)
	capture_screen.restart_requested.connect(restart_game)
	capture_screen.quit_requested.connect(quit_game)
	# Connect ending screen signals
	ending_screen.restart_requested.connect(restart_game)
	ending_screen.quit_requested.connect(quit_game)
	# Display initial inventory and objective
	update_ui()


func _process(_delta):
	# Block inputs while captured or escaped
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

	# Block inventory input while paused
	if pause_menu.is_pause_menu_open():
		return

	# Open or close inventory
	if Input.is_action_just_pressed("inventory"):
		if inventory.is_inventory_open():
			close_inventory()
		else:
			open_inventory()


# Update UI when gameplay state changes
func update_ui():
	inventory.update_inventory(GameState.inventory, cards)
	hud.update_objective(GameState.objective())

	# Display capture or ending screen
	if GameState.captured:
		show_capture_screen()
	elif GameState.escaped:
		show_ending_screen()

# Open inventory
func open_inventory():
	previous_mouse_mode = Input.mouse_mode
	inventory.open_inventory()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Close inventory
func close_inventory():
	inventory.close_inventory()
	get_tree().paused = false
	Input.mouse_mode = previous_mouse_mode

# Open pause menu
func pause_game():
	previous_mouse_mode = Input.mouse_mode
	pause_menu.open_pause_menu()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.hide_feedback()


# Resume game
func resume_game():
	pause_menu.close_pause_menu()
	get_tree().paused = false
	Input.mouse_mode = previous_mouse_mode


# Display capture screen
func show_capture_screen():
	# Avoid opening the same screen again
	if capture_screen.is_capture_screen_open():
		return

	# Save mouse mode if game is running
	if !get_tree().paused:
		previous_mouse_mode = Input.mouse_mode
	# Close other menus
	inventory.close_inventory()
	pause_menu.close_pause_menu()
	ending_screen.close_ending_screen()
	# Clear HUD messages
	clear_interaction()
	# Display capture screen
	capture_screen.open_capture_screen()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# Retry from checkpoint
func retry_game():
	if !GameState.captured:
		return
	# Retain existing puzzle progress
	var message = GameState.retry()
	# Request physical checkpoint respawn
	retry_world_requested.emit(GameState.checkpoint)
	# Close capture screen
	capture_screen.close_capture_screen()
	clear_interaction()
	# Resume game
	resume_game()
	hud.show_feedback(message, true)

# Display ending screen
func show_ending_screen():
	# Avoid opening the same screen again
	if ending_screen.is_ending_screen_open():
		return

	# Save mouse mode if game is running
	if !get_tree().paused:
		previous_mouse_mode = Input.mouse_mode

	# Close other menus
	inventory.close_inventory()
	pause_menu.close_pause_menu()
	capture_screen.close_capture_screen()
	# Clear HUD messages
	clear_interaction()
	# Display ending screen
	ending_screen.open_ending_screen()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# Restart game
func restart_game():
	if !get_tree().paused:
		previous_mouse_mode = Input.mouse_mode

	# Reset logical gameplay progress
	GameState.restart()
	# Request physical world reset
	restart_world_requested.emit()
	# Clear HUD messages
	clear_interaction()
	# Close all menus
	inventory.close_inventory()
	capture_screen.close_capture_screen()
	ending_screen.close_ending_screen()
	# Resume gameplay
	resume_game()

# Quit the game
func quit_game():
	get_tree().quit()

# Clear interaction prompt and feedback
func clear_interaction():
	hud.hide_interaction_prompt()
	hud.hide_feedback()

# Check whether any menu is open
func is_menu_open():
	return inventory.is_inventory_open() || pause_menu.is_pause_menu_open() || capture_screen.is_capture_screen_open() || ending_screen.is_ending_screen_open()

# Return selected description to gameplay controller
func get_selected_card_id():
	return inventory.get_selected_card_id()

# Display interaction prompt
func show_interaction_prompt(prompt: String):
	if !is_menu_open():
		hud.show_interaction_prompt(prompt)

# Hide interaction prompt
func hide_interaction_prompt():
	hud.hide_interaction_prompt()

# Display game interaction feedback
func show_feedback(message: String, success: bool):
	if !is_menu_open():
		hud.show_feedback(message, success)
