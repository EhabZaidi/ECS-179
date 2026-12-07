extends Node

var failures := 0
func check(label: String, ok: bool) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1

func _ready() -> void:
	GameState.restart()
	var room = load("res://test/fire_room.tscn").instantiate()
	add_child(room)
	var visual = room.get_node("RealityVisuals")
	var light = room.get_node("DirectionalLight3D")
	check("normal light", light.light_color.is_equal_approx(visual.normal_color))
	GameState.collect_card("fire_1987")
	check("collection does not change light", light.light_color.is_equal_approx(visual.normal_color))
	GameState.place_card("fire_exhibit", "fire_1987")
	check("altered light", light.light_color.is_equal_approx(visual.altered_color))
	check("transition begins", visual._flash.color.a > 0.0)
	await get_tree().create_timer(0.8).timeout
	check("transition clears", is_zero_approx(visual._flash.color.a))
	GameState.restart()
	check("restart restores lighting", light.light_color.is_equal_approx(visual.normal_color))
	check("restart clears transition", is_zero_approx(visual._flash.color.a))
	visual.show_controls = true
	visual._update_hint()
	check("initial tutorial visible", visual._hint.visible)
	GameState.collect_card("fire_1987")
	check("inventory tutorial", visual._hint.text.begins_with("I Open"))
	GameState.place_card("fire_exhibit", "fire_1987")
	check("tutorial hides after rewrite", not visual._hint.visible)
	print("Visual checks: ", 10 - failures, "/10 passed")
	get_tree().quit(failures)
