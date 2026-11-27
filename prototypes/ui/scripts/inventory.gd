extends CanvasLayer

# Get the Control node that has the inventory UI
@onready var inventory_ui: Control = $Control

# Runs when inventory is first loaded
func _ready():
	# Hide the inventory when the game starts
	close_inventory()

# shows the inventory
func open_inventory():
	inventory_ui.visible = true

# hides the inventory
func close_inventory():
	inventory_ui.visible = false

# Switches between opening and closing the inventory
func toggle_inventory():
	if inventory_ui.visible:
		close_inventory()
	else:
		open_inventory()
