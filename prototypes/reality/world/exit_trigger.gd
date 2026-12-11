class_name ExitTrigger
extends TriggerZone

func _on_player_entered(_player: Player) -> void:
	if GameState.final_rewritten and not GameState.escaped:
		%Heartbeat.stop()
		GameState.exit_museum()
