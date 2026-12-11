class_name Exhibit
extends StaticBody3D
## A display the player places a description on. All rules live in GameState.

@export var exhibit_id: String = "fire_exhibit"

@onready var desc_place_sfx: AudioStreamPlayer = %DescriptionPlaceSound
@onready var fire_audio: AudioStreamPlayer3D = %FireAudio

func get_prompt() -> String:
	return "[E] Place Description"

func interact(selected_card_id: String = "") -> String:
	if selected_card_id.is_empty():
		return "Select a description in your inventory first."
	return GameState.place_card(exhibit_id, selected_card_id)
	
