class_name DescriptionPickup
extends StaticBody3D
## A description card lying in the world. Hides once collected; returns on restart.

@export var card_id: String = "fire_1987"

@onready var desc_sfx: AudioStreamPlayer = %DescriptionPickupSound

func _ready() -> void:
	GameState.changed.connect(_refresh)
	_refresh()

func get_prompt() -> String:
	return "[E] Collect Description"

func interact(_selected_card_id: String = "") -> String:
	print("DescriptionPickup interact called. Node:", desc_sfx, " Stream:", desc_sfx.stream if desc_sfx else null)
	if desc_sfx and desc_sfx.stream:
		desc_sfx.play()
	return GameState.collect_card(card_id)

func _refresh() -> void:
	var collected := card_id in GameState.inventory
	visible = not collected
	for child in get_children():
		if child is CollisionShape3D:
			child.set_deferred("disabled", collected)
