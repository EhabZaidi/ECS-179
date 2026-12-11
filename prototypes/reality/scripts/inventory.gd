extends CanvasLayer

# Get inventory nodes
@onready var inventory_ui: Control = $Control
@onready var inventory_panel: Panel = $Control/InventoryPanel
@onready var description_list: VBoxContainer = $Control/InventoryPanel/DescriptionList
# Get reading panel nodes
@onready var reading_panel: Panel = $Control/ReadingPanel
@onready var reading_title: Label = $Control/ReadingPanel/ReadingTitle
@onready var reading_text: Label = $Control/ReadingPanel/ReadingText
@onready var back_button: Button = $Control/ReadingPanel/BackButton
# Get  selection button
@onready var select_button: Button = $Control/InventoryPanel/SelectButton
@onready var open_sound: AudioStreamPlayer = $OpenInventory
@onready var desc_sound: AudioStreamPlayer = $ReadDescription
@onready var button_sound: AudioStreamPlayer = $ChooseOption

# Store the highlighted and confirmed description IDs
var pending_card_id: String = ""
var selected_card_id: String = ""
var _is_open: bool=false

# Set up the inventory when game starts
func _ready():
	close_inventory()
	back_button.pressed.connect(back_to_inventory)
	select_button.pressed.connect(select_description)
	update_select_button()

# Open inventory
func open_inventory():
	inventory_ui.visible = true
	inventory_panel.visible = true
	reading_panel.visible = false
	if not _is_open:
		if open_sound and open_sound.stream:
			open_sound.play()
	_is_open = true

# Close inventory
func close_inventory():
	inventory_ui.visible = false
	reading_panel.visible = false
	inventory_panel.visible = true
	_is_open = false

# Toggle inventory
func toggle_inventory():
	if inventory_ui.visible:
		close_inventory()
	else:
		open_inventory()

# Update descriptions displayed in the inventory
func update_inventory(collected_ids: Array[String], cards: Array):
	# Clear selections if the descriptions are no longer collected
	if !(pending_card_id in collected_ids):
		pending_card_id = ""

	if !(selected_card_id in collected_ids):
		selected_card_id = ""

	# Remove the old inventory rows
	for child in description_list.get_children():
		description_list.remove_child(child)
		child.queue_free()

	# Group the toggles so only one can be selected at a time
	var selection_group = ButtonGroup.new()
	selection_group.allow_unpress = true

	# Go through every description
	# Only display descriptions the player has collected
	for card in cards:
		if card["id"] in collected_ids:
			create_description_row(card, selection_group)

	# Display a message if the inventory is empty
	if description_list.get_child_count() == 0:
		var empty_label = Label.new()
		empty_label.text = "No descriptions collected"
		empty_label.add_theme_font_size_override("font_size", 22)
		description_list.add_child(empty_label)
	update_select_button()

# Create one row containing a toggle and a description button
func create_description_row(card: Dictionary, selection_group: ButtonGroup):
	# Create a horizontal container for both elements
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	# Create the circular selection toggle
	# Create a visible selection button
	var toggle = Button.new()
	toggle.text = "Pick"
	toggle.custom_minimum_size = Vector2(90, 50)
	toggle.toggle_mode = true
	toggle.button_group = selection_group
	toggle.add_theme_font_size_override("font_size", 18)	# Restore the previously highlighted description
	toggle.button_pressed = card["id"] == pending_card_id
	# Remember the description when its toggle is clicked
	toggle.toggled.connect(toggle_description.bind(card["id"]))
	# Create the button used to read the description
	var button = Button.new()
	button.text = card["title"]
	button.custom_minimum_size = Vector2(0, 50)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 22)
	# Copy the appearance of our existing BackButton
	button.add_theme_stylebox_override("normal", back_button.get_theme_stylebox("normal"))
	button.add_theme_stylebox_override("hover", back_button.get_theme_stylebox("hover"))
	button.add_theme_stylebox_override("pressed", back_button.get_theme_stylebox("pressed"))
	# Open the reading panel when the title is clicked
	button.pressed.connect(read_description.bind(card))
	# Add the toggle and button to the horizontal row
	row.add_child(toggle)
	row.add_child(button)
	# Add the completed row to the inventory list
	description_list.add_child(row)

# Remember which description is highlighted
func toggle_description(pressed: bool, card_id: String):
	if pressed:
		pending_card_id = card_id
	elif pending_card_id == card_id:
		pending_card_id = ""
	update_select_button()

# Update selection button text
func update_select_button():
	# Disable the button if no description is highlighted
	select_button.disabled = pending_card_id == ""
	# Show whether highlighted description is confirmed
	if pending_card_id != "" && pending_card_id == selected_card_id:
		select_button.text = "Selected for Placement"
	else:
		select_button.text = "Select to Place Exhibit"
	

# Confirm the highlighted description for placement
func select_description():
	if pending_card_id != "":
		selected_card_id = pending_card_id
		update_select_button()
		print("Selected description: ", selected_card_id)
	if button_sound and button_sound.stream:
		button_sound.play()

# Return confirmed description ID for exhibit placement
func get_selected_card_id():
	return selected_card_id

# Display the description's contents
func read_description(card: Dictionary):
	reading_title.text = card["title"]
	reading_text.text = card["text"]
	inventory_panel.visible = false
	reading_panel.visible = true
	if desc_sound and desc_sound.stream:
		desc_sound.play()

# Return to the inventory from the reading panel
func back_to_inventory():
	reading_panel.visible = false
	inventory_panel.visible = true

# Check whether the inventory is open
func is_inventory_open():
	return inventory_ui.visible
	
