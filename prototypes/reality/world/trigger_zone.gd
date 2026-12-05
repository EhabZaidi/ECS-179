class_name TriggerZone
extends Area3D

signal player_entered(player: Player)
signal player_exited(player: Player)

var player_inside := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		player_inside = true
		player_entered.emit(body)
		_on_player_entered(body)


func _on_body_exited(body: Node3D) -> void:
	if body is Player:
		player_inside = false
		player_exited.emit(body)


func _on_player_entered(_player: Player) -> void:
	pass
