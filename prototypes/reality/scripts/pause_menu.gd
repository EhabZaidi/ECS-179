extends CanvasLayer

# Signals for the three menu actions
signal resume_requested
signal restart_requested
signal quit_requested

# Get pause menu and its buttons
@onready var pause_ui: Control = $Control
@onready var resume_button: Button = $Control/PausePanel/ResumeButton
@onready var restart_button: Button = $Control/PausePanel/RestartButton
@onready var quit_button: Button = $Control/PausePanel/QuitButton

# Set up  pause menu
func _ready():
	# Hide menu when the game starts
	close_pause_menu()
	# Connect the buttons to their functions
	resume_button.pressed.connect(resume_game)
	restart_button.pressed.connect(restart_game)
	quit_button.pressed.connect(quit_game)

# Display pause menu
func open_pause_menu():
	pause_ui.visible = true

# Hide pause menu
func close_pause_menu():
	pause_ui.visible = false

# Check whether pause menu is open
func is_pause_menu_open():
	return pause_ui.visible

# Request to resume game
func resume_game():
	resume_requested.emit()

# Request to restart game
func restart_game():
	restart_requested.emit()

# Request to quit game
func quit_game():
	quit_requested.emit()
