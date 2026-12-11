extends CanvasLayer

# Signals for the screen actions
signal retry_requested
signal restart_requested
signal quit_requested

# Get capture screen and its buttons
@onready var capture_ui: Control = $Control
@onready var retry_button: Button = $Control/CapturePanel/RetryButton
@onready var restart_button: Button = $Control/CapturePanel/RestartButton
@onready var quit_button: Button = $Control/CapturePanel/QuitButton
@onready var capture_audio: AudioStreamPlayer = $PlayerCaught

# Set up capture screen
func _ready():
	# Hide capture screen when the game starts
	close_capture_screen()
	# Connect buttons to their functions
	retry_button.pressed.connect(retry_game)
	restart_button.pressed.connect(restart_game)
	quit_button.pressed.connect(quit_game)

# Display capture screen
func open_capture_screen():
	capture_ui.visible = true
	if capture_audio and capture_audio.stream:
		capture_audio.play()
# Hide capture screen
func close_capture_screen():
	capture_ui.visible = false
	if capture_audio and capture_audio.playing:
		capture_audio.stop()
# Check if capture screen is open
func is_capture_screen_open():
	return capture_ui.visible
# Request to retry from checkpoint
func retry_game():
	retry_requested.emit()
# Request to restart game
func restart_game():
	restart_requested.emit()
# Request to quit game
func quit_game():
	quit_requested.emit()
