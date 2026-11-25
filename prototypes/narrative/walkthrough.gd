extends Control

const State = preload("res://puzzle_state.gd")
var state = State.new()
var content: Dictionary
var status: Label
var feedback: Label
var reading: RichTextLabel
var selection: OptionButton
var card_ids := ["fire_1987", "curator_missing", "escape_future"]

func _ready() -> void:
	content = JSON.parse_string(FileAccess.get_file_as_string("res://content.json"))
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	scroll.add_child(column)
	var title := Label.new()
	title.text = "THE MUSEUM OF TOMORROW — Puzzle walkthrough"
	title.add_theme_font_size_override("font_size", 24)
	column.add_child(title)
	var intro := Label.new()
	intro.text = content["intro"] + "\nDesign harness: no movement, 3D rooms or enemy AI."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(intro)
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status)
	selection = OptionButton.new()
	for card in content["cards"]:
		selection.add_item(card["title"])
	column.add_child(selection)
	var collect_row := HBoxContainer.new()
	column.add_child(collect_row)
	_button(collect_row, "Collect selected card", func(): _report(state.collect_card(_selected())))
	_button(collect_row, "Read selected card", _read_card)
	var place_row := HBoxContainer.new()
	column.add_child(place_row)
	for exhibit in ["fire_exhibit", "curator_exhibit", "final_exhibit"]:
		_button(place_row, "Place on " + exhibit.replace("_", " "), _place.bind(exhibit))
	var route_row := HBoxContainer.new()
	column.add_child(route_row)
	_button(route_row, "Take office key", func(): _report(state.take_key()))
	_button(route_row, "Enter archive", func(): _report(state.enter_archive()))
	_button(route_row, "Leave via lobby exit", _exit_museum)
	var retry_row := HBoxContainer.new()
	column.add_child(retry_row)
	_button(retry_row, "Simulate capture", func(): _report(state.capture()))
	_button(retry_row, "Retry checkpoint", func(): _report(state.retry()))
	_button(retry_row, "Restart", _restart)
	_button(retry_row, "Quit", func(): get_tree().quit())
	feedback = Label.new()
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback.text = "Choose a card and collect it. Invalid actions are safe to try."
	column.add_child(feedback)
	reading = RichTextLabel.new()
	reading.custom_minimum_size = Vector2(0, 240)
	column.add_child(reading)
	state.changed.connect(_refresh)
	_refresh()

func _button(parent: Node, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.pressed.connect(action)
	parent.add_child(button)

func _selected() -> String:
	return card_ids[selection.selected]

func _report(message: String) -> void:
	feedback.text = message

func _place(exhibit: String) -> void:
	_report(state.place_card(exhibit, _selected()))

func _read_card() -> void:
	if _selected() not in state.inventory:
		_report("Collect this description before reading it.")
		return
	for card in content["cards"]:
		if card["id"] == _selected():
			reading.text = card["title"] + "\n\n" + card["text"]

func _exit_museum() -> void:
	_report(state.exit_museum())
	if state.escaped:
		reading.text = content["ending"]

func _restart() -> void:
	_report(state.restart())
	reading.text = ""
	selection.select(0)

func _refresh() -> void:
	status.text = "Objective: %s\nCheckpoint: %s | Collector active: %s\nInventory: %s\nBreach: %s | Office: %s | Key: %s | Archive: %s | Exit unlocked: %s" % [
		state.objective(), state.checkpoint, state.collector_active(),
		", ".join(state.inventory), state.fire_rewritten, state.curator_rewritten,
		state.has_archive_key, state.archive_entered, state.final_rewritten]
