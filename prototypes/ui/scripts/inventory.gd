extends CanvasLayer

# Get Control node that has the inventory UI
@onready var inventory_ui: Control = $Control

# Get inventory panel and description list
@onready var inventory_panel: Panel = $Control/InventoryPanel
@onready var description_list: VBoxContainer = $Control/InventoryPanel/DescriptionList

# Get reading panel and its contents
@onready var reading_panel: Panel = $Control/ReadingPanel
@onready var reading_title: Label = $Control/ReadingPanel/ReadingTitle
@onready var reading_text: Label = $Control/ReadingPanel/ReadingText
@onready var back_button: Button = $Control/ReadingPanel/BackButton

# Runs when inventory is first loaded
func _ready():
	# Hide the inventory when the game starts
	close_inventory()

	# Connect the back button to its function
	back_button.pressed.connect(back_to_inventory)

# Shows the inventory
func open_inventory():
	inventory_ui.visible = true
	inventory_panel.visible = true
	reading_panel.visible = false

# Hides the inventory
func close_inventory():
	inventory_ui.visible = false
	reading_panel.visible = false
	inventory_panel.visible = true

# Switches between opening and closing the inventory
func toggle_inventory():
	if inventory_ui.visible:
		close_inventory()
	else:
		open_inventory()

# Updates the descriptions displayed in the inventory
func update_inventory(collected_ids: Array[String], cards: Array):
	# Remove the old inventory entries
	for child in description_list.get_children():
		description_list.remove_child(child)
		child.queue_free()

	# Check which descriptions have been collected
	for card in cards:
		if card["id"] in collected_ids:
			# Creates a button for the collected description
			var button = Button.new()
			button.text = card["title"]
			button.custom_minimum_size = Vector2(0, 50)
			button.add_theme_font_size_override("font_size", 22)
			button.add_theme_stylebox_override("normal", back_button.get_theme_stylebox("normal"))
			button.add_theme_stylebox_override("hover", back_button.get_theme_stylebox("hover"))
			button.add_theme_stylebox_override("pressed", back_button.get_theme_stylebox("pressed"))

			# Open the description when its button is pressed
			button.pressed.connect(read_description.bind(card))

			# Add the button to the description list
			description_list.add_child(button)

	# Displays a message if there are no descriptions
	if description_list.get_child_count() == 0:
		var empty_label = Label.new()
		empty_label.text = "No descriptions collected"
		empty_label.add_theme_font_size_override("font_size", 22)
		description_list.add_child(empty_label)

# Displays the selected description
func read_description(card: Dictionary):
	# Update the title and description text
	reading_title.text = card["title"]
	reading_text.text = card["text"]

	# Hide inventory panel and show reading panel
	inventory_panel.visible = false
	reading_panel.visible = true

# Returns the player to the inventory
func back_to_inventory():
	reading_panel.visible = false
	inventory_panel.visible = true

# Checks whether the inventory interface is open
func is_inventory_open():
	return inventory_ui.visible
