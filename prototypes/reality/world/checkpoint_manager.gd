class_name CheckpointManager
extends Node

@export var player_path: NodePath
@export var game_ui_path: NodePath

@onready var player: Player = get_node(player_path)


func _ready() -> void:
	var game_ui := get_node(game_ui_path)
	game_ui.retry_world_requested.connect(_on_retry)
	game_ui.restart_world_requested.connect(_on_restart)


func _on_retry(checkpoint: String) -> void:
	move_player_to(checkpoint)
	get_tree().call_group("respawn_listener", "on_player_respawned", checkpoint)


func _on_restart() -> void:
	move_player_to("lobby")
	get_tree().call_group("respawn_listener", "on_player_respawned", "lobby")


func move_player_to(checkpoint: String) -> void:
	for marker in get_tree().get_nodes_in_group("checkpoint"):
		if marker.checkpoint_name == checkpoint:
			player.respawn(marker.global_transform)
			return
	push_warning("CheckpointManager: no Checkpoint named '%s' in this scene." % checkpoint)
