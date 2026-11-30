extends Node3D

func _ready() -> void:
	RealityManager.reality_shifted.connect(_on_reality_shifted)
	var pickup := $FirePickup as DescriptionPickup
	var exhibit := $FireExhibit as Exhibit

	print("Prompt: ", exhibit.get_prompt())
	print("Place before collecting: ", exhibit.interact("fire_1987"))
	print("Wrong card: ", exhibit.interact("curator_missing"))
	print("Collect: ", pickup.interact())
	print("Pickup visible after collect: ", pickup.visible)
	print("Collect again: ", pickup.interact())
	print("No selection: ", exhibit.interact())
	print("Place: ", exhibit.interact("fire_1987"))
	print("Restart: ", GameState.restart())
	print("Pickup visible after restart: ", pickup.visible)

func _on_reality_shifted(flag: String, value: bool) -> void:
	print(">> REALITY SHIFTED: ", flag, " -> ", value)
