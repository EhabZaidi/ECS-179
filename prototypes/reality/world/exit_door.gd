class_name ExitDoor
extends StaticBody3D

func _ready() -> void:
	GameState.changed.connect(_refresh)
	_refresh()


func get_prompt() -> String:
	return "[E] Museum Exit (Locked)"


func interact(_selected_card_id: String = "") -> String:
	return GameState.exit_museum()


func _refresh() -> void:
	var open := GameState.final_rewritten
	visible = not open
	for child in get_children():
		if child is CollisionShape3D:
			child.set_deferred("disabled", open)
