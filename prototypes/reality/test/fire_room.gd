extends Node3D

func _ready() -> void:
	RealityManager.reality_shifted.connect(_on_reality_shifted)

	print("Objective: ", GameState.objective())
	print(GameState.collect_card("fire_1987"))
	print(GameState.place_card("fire_exhibit", "fire_1987"))
	print("--- placing again (should NOT shift) ---")
	print(GameState.place_card("fire_exhibit", "fire_1987"))
	print("--- restart (should shift back to false) ---")
	print(GameState.restart())

func _on_reality_shifted(flag: String, value: bool) -> void:
	print(">> REALITY SHIFTED: ", flag, " -> ", value)
