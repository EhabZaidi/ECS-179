extends Node3D

# Get gameplay objects and UI
@onready var fire_room = $FireRoom
@onready var pickup = $FireRoom/FirePickup
@onready var exhibit = $FireRoom/FireExhibit
@onready var probe = $FireRoom/PassageProbe
@onready var game_ui = $GameUI


func _ready():
	# Disable the original test keyboard controls
	fire_room.set_process_unhandled_input(false)
	# Hide the original testing label
	fire_room.get_node("CanvasLayer").visible = false
	# Connect world reset requests for testing
	game_ui.retry_world_requested.connect(test_retry)
	game_ui.restart_world_requested.connect(test_restart)
	print("UI integration test ready")

func _unhandled_input(event):
	# Only respond to new key presses
	if !(event is InputEventKey):
		return

	if !event.pressed || event.echo:
		return

	# Block gameplay while a menu is open
	if game_ui.is_menu_open():
		return

	# Test gameplay interactions
	match event.keycode:
		KEY_1:
			collect_description()
		KEY_2:
			place_description()
		KEY_E:
			check_passage()
		KEY_C:
			test_capture()
		KEY_X:
			test_ending()

# Collect actual fire description
func collect_description():
	var previous_count = GameState.inventory.size()
	var message = pickup.interact()
	var success = GameState.inventory.size() > previous_count
	game_ui.show_feedback(message, success)
	print(message)

# Place selected description
func place_description():
	var card_id = game_ui.get_selected_card_id()
	var previous_fire = GameState.fire_rewritten
	var message = exhibit.interact(card_id)
	var success = GameState.fire_rewritten && !previous_fire
	game_ui.show_feedback(message, success)
	print(message)


# Check if the passage is open
func check_passage():
	probe.force_raycast_update()

	if probe.is_colliding():
		print("Passage BLOCKED")
	else:
		print("Passage OPEN")


# Simulate a Collector capture
func test_capture():
	var message = GameState.capture()

	if !GameState.captured:
		game_ui.show_feedback(message, false)
	print(message)

# Verify that the retry signal is received
func test_retry(checkpoint):
	print("World retry requested: ", checkpoint)

# Verify that the restart signal is received
func test_restart():
	print("World restart requested")

# Test remaining logical progression and ending
func test_ending():
	# Make sure the first puzzle is completed
	if !GameState.fire_rewritten:
		game_ui.show_feedback("Complete the fire puzzle first.", false)
		return

	# Complete curator puzzle
	GameState.collect_card("curator_missing")
	GameState.place_card("curator_exhibit", "curator_missing")
	# Collect key and enter the archive
	GameState.take_key()
	GameState.enter_archive()
	# Complete final puzzle
	GameState.collect_card("escape_future")
	GameState.place_card("final_exhibit", "escape_future")
	# Escape the museum
	var message = GameState.exit_museum()
	print(message)
