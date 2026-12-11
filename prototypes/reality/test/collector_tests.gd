extends Node
## Automated checks for the Collector. Open test/collector_tests.tscn and press F6.
## Runs on test/collector_test.tscn (Mehak's museum + Collector). Takes about 15 s.

var passed := 0
var failed := 0
var world: Node3D
var player: Player
var ui: Node
var collector: Collector


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.restart()
	world = load("res://test/collector_test.tscn").instantiate()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	player = world.get_node("Player")
	ui = world.get_node("GameUI")
	collector = world.get_node("Collector")
	await _frames(10)
	await _run()
	print("\nCOLLECTOR TESTS: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _run() -> void:
	print("\n--- Dormant before the fire ---")
	_check("dormant at start", collector.state == Collector.State.DORMANT)
	_check("hidden at start", not collector.visible)

	print("\n--- Activation ---")
	GameState.collect_card("fire_1987")
	GameState.place_card("fire_exhibit", "fire_1987")
	await _frames(3)
	_check("patrols after fire rewrite", collector.state == Collector.State.PATROL)
	_check("visible after fire rewrite", collector.visible)
	var spawn: Vector3 = world.get_node("CollectorSpawn").global_position
	_check("appears at its spawn point", _flat(collector.global_position, spawn) < 1.0)

	print("\n--- Sight (movement paused) ---")
	collector.set_physics_process(false)
	await _put_player(Vector3(3, 0.05, -16))
	_put_collector(Vector3(3, 0, -12), Vector3(3, 0, -16))
	await _frames(2)
	_check("sees player in front (4 m)", collector._can_see_player(true))
	_put_collector(Vector3(3, 0, -12), Vector3(3, 0, -8))
	await _frames(2)
	_check("does not see player behind it", not collector._can_see_player(true))
	_check("tracks all around once chasing", collector._can_see_player(false))

	await _put_player(Vector3(2, 0.05, -17))
	_put_collector(Vector3(2, 0, -23), Vector3(2, 0, -17))
	await _frames(2)
	_check("walls block sight", not collector._can_see_player(false))

	await _put_player(Vector3(3, 0.05, -19.3))
	_put_collector(Vector3(3, 0, -8.6), Vector3(3, 0, -19.3))
	await _frames(2)
	_check("no sight beyond 10 m", not collector._can_see_player(false))

	await _put_player(Vector3(0, 0.05, -5))
	_put_collector(Vector3(0, 0, -11), Vector3(0, 0, -5))
	await _frames(4)
	_check("player registered in lobby safe zone", collector._player_in_safe_zone())
	_check("cannot see into the lobby", not collector._can_see_player(false))

	print("\n--- Notice, chase, capture ---")
	await _put_player(Vector3(3, 0.05, -16))
	_put_collector(Vector3(3, 0, -12), Vector3(3, 0, -16))
	collector._route_index = 6   # waypoint 7 at (3, 0, -17): it walks toward the player
	collector._seen_time = 0.0
	collector.set_physics_process(true)
	await _seconds(1.0)
	_check("notices and chases within 1 s", collector.state == Collector.State.CHASE)
	await _seconds(3.0)
	_check("catching the player calls GameState.capture()", GameState.captured)

	print("\n--- Retry ---")
	ui.retry_game()
	await _frames(3)
	_check("not captured after retry", not GameState.captured)
	_check("chase stopped after retry", collector.state == Collector.State.PATROL)
	_check("reset at least 8 m from the player",
		_flat(collector.global_position, player.global_position) >= 8.0)
	_check("3 s protection started",
		collector._protected_time > 2.5 and collector._protected_time <= 3.0)
	collector.set_physics_process(false)
	await _put_player(Vector3(3, 0.05, -16))
	_put_collector(Vector3(3, 0, -12), Vector3(3, 0, -16))
	await _frames(2)
	_check("blind while protected", not collector._can_see_player(true))
	collector._protected_time = 0.0
	_check("sees again once protection ends", collector._can_see_player(true))

	print("\n--- Lose sight -> search -> patrol ---")
	await _put_player(Vector3(3, 0.05, -27))   # R3, behind the wall
	_put_collector(Vector3(2, 0, -12), Vector3(2, 0, -16))
	collector._set_state(Collector.State.CHASE)
	collector._last_seen = collector.global_position
	collector.set_physics_process(true)
	await _seconds(3.5)
	_check("loses the player after 3 s -> SEARCH", collector.state == Collector.State.SEARCH)
	await _seconds(6.5)
	_check("gives up after 6 s -> PATROL", collector.state == Collector.State.PATROL)

	print("\n--- Safe room stops the chase ---")
	await _put_player(Vector3(0, 0.05, -5))
	_put_collector(Vector3(0, 0, -11), Vector3(0, 0, -5))
	collector._set_state(Collector.State.CHASE)
	await _seconds(2.0)
	_check("chase ends when player is in a safe room", collector.state != Collector.State.CHASE)
	_check("does not follow into the lobby", collector.global_position.z < -8.0)

	print("\n--- Final rewrite ends the threat ---")
	GameState.collect_card("curator_missing")
	GameState.place_card("curator_exhibit", "curator_missing")
	_check("curator rewrite does not reset it", collector.state != Collector.State.DORMANT)
	GameState.take_key()
	GameState.enter_archive()
	GameState.collect_card("escape_future")
	GameState.place_card("final_exhibit", "escape_future")
	await _frames(2)
	_check("final rewrite starts the escape hunt",
		collector.state == Collector.State.HUNT and collector.visible)
	GameState.exit_museum()
	await _frames(2)
	_check("dormant after escaping",
		collector.state == Collector.State.DORMANT and not collector.visible)

	print("\n--- Restart ---")
	ui.restart_game()
	await _seconds(1.0)
	_check("dormant after restart", collector.state == Collector.State.DORMANT)
	_check("hidden after restart", not collector.visible)


# ---------- helpers ----------

func _put_player(pos: Vector3) -> void:
	player.respawn(Transform3D(Basis.IDENTITY, pos))
	await _frames(3)


func _put_collector(pos: Vector3, look_target: Vector3) -> void:
	collector.global_position = pos
	collector.velocity = Vector3.ZERO
	collector.look_at(Vector3(look_target.x, pos.y, look_target.z), Vector3.UP)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _seconds(s: float) -> void:
	await get_tree().create_timer(s, true, true).timeout


func _check(label: String, ok: bool) -> void:
	if ok:
		passed += 1
		print("  PASS  ", label)
	else:
		failed += 1
		print("  FAIL  ", label)
