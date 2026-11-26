extends CanvasLayer

# Get the labels from HUD scene
@onready var interaction_prompt: Label = $Control/InteractionPrompt
@onready var objective_label: Label = $Control/ObjectiveLabel

# Runs when the HUD is first loaded
func _ready():
	# Hide the interaction prompt when the game starts
	hide_interaction_prompt()
	# Set starting objectives
	update_objective("Explore the museum")

# Displays the interaction prompt when the player looks at an object
func show_interaction_prompt(prompt: String):
# Update the text of the prompt
	interaction_prompt.text = prompt
	# Make prompt visible
	interaction_prompt.visible = true

# Hides the prompt when the player looks away from an object
func hide_interaction_prompt():
	interaction_prompt.visible = false

# Updates the current objective displayed on HUD
func update_objective(objective: String):
	objective_label.text = "Objective: " + objective
