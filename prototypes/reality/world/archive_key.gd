class_name ArchiveKey
extends StaticBody3D

@onready var key_sound: AudioStreamPlayer = %KeySound

func _ready() -> void:
	GameState.changed.connect(_refresh)
	_refresh()


func get_prompt() -> String:
	return "[E] Take Archive Key"


func interact(_selected_card_id: String = "") -> String:
	return GameState.take_key()


func _refresh() -> void:
	var taken:= GameState.has_archive_key
	visible = not taken
	for child in get_children():
		if child is CollisionShape3D:
			child.set_deferred("disabled", taken)
