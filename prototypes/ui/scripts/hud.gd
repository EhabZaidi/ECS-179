extends CanvasLayer

# Get labels from the HUD scene
@onready var interaction_prompt: Label = $Control/InteractionPrompt
@onready var objective_label: Label = $Control/ObjectiveLabel
@onready var feedback_label: Label = $Control/FeedbackLabel

# Get timer for feedback messages
@onready var feedback_timer: Timer = $FeedbackTimer

# Runs when HUD is first loaded
func _ready():
	# Hide interaction prompt when the game starts
	hide_interaction_prompt()
	# Set the starting objective
	update_objective("Explore the museum")
	# Hide feedback when the game starts
	hide_feedback()
	# Hide feedback when the timer finishes
	feedback_timer.timeout.connect(hide_feedback)

# Displays interaction prompt when the player looks at an object
func show_interaction_prompt(prompt: String):
	interaction_prompt.text = prompt
	interaction_prompt.visible = true

# Hides the prompt when the player looks away from an object
func hide_interaction_prompt():
	interaction_prompt.visible = false

# Updates the current objective displayed on the HUD
func update_objective(objective: String):
	objective_label.text = "Objective: " + objective

# Displays feedback based on the player's action
func show_feedback(message: String, success: bool):
	# Update the feedback text
	feedback_label.text = message

	# Green for successful actions and red for unsuccessful actions
	if success:
		feedback_label.modulate = Color(0.275, 1.0, 0.6, 1.0)
	else:
		feedback_label.modulate = Color(1.0, 0.4, 0.4)
	# Display the feedback and start the timer
	feedback_label.visible = true
	feedback_timer.start()

# Hides the feedback message
func hide_feedback():
	feedback_label.visible = false
	feedback_timer.stop()
