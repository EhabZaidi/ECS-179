class_name ArchiveDoor
extends StaticBody3D

func _ready() -> void:
	GameState.changed.connect(_refresh)
	_refresh()


func get_prompt() -> String:
	if GameState.has_archive_key:
		return "[E] Unlock Archive Door"
	return "[E] Archive Door (Locked)"


func interact(_selected_card_id: String = "") -> String:
	return GameState.enter_archive()


func _refresh() -> void:
	var open := GameState.archive_entered
	visible = not open
	for child in get_children():
		if child is CollisionShape3D:
			child.set_deferred("disabled", open)
