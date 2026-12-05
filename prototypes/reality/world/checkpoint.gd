class_name Checkpoint
extends Marker3D

@export var checkpoint_name := "lobby"


func _ready() -> void:
	add_to_group("checkpoint")
