extends CanvasLayer

# Signals for ending screen actions
signal restart_requested
signal quit_requested

# Get ending screen and its buttons
@onready var ending_ui: Control = $Control
@onready var restart_button: Button = $Control/EndingPanel/RestartButton
@onready var quit_button: Button = $Control/EndingPanel/QuitButton

# Set up ending screen
func _ready():
	# Hide ending screen when the game starts
	close_ending_screen()
	# Connect buttons to their functions
	restart_button.pressed.connect(restart_game)
	quit_button.pressed.connect(quit_game)

# Display ending screen
func open_ending_screen():
	ending_ui.visible = true

# Hide ending screen
func close_ending_screen():
	ending_ui.visible = false

# Check whether ending screen is open
func is_ending_screen_open():
	return ending_ui.visible

# Request to restart game
func restart_game():
	restart_requested.emit()

# Request to quit game
func quit_game():
	quit_requested.emit()
