extends Node3D

func _ready() -> void:
	print("Objective: ", GameState.objective())
	print(GameState.collect_card("fire_1987"))
	print(GameState.place_card("fire_exhibit", "fire_1987"))
	print("fire_rewritten = ", GameState.fire_rewritten)
