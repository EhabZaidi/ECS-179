extends Node

var passed := 0
var failed := 0
var world: Node3D
var player: Player
var ui: Node
var collector: Collector


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.restart()
	world = load("res://game.tscn").instantiate()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	player = world.get_node("Player")
	ui = world.get_node("GameUI")
	collector = world.get_node("Collector")
	await _frames(30)
	await _run_route()
	await _run_collector()
	print("\nGAME TESTS: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _run_route() -> void:
	_check("player spawns on the lobby floor", player.is_on_floor() and _near(Vector3(0, 0, 0)))
	_check("Collector dormant at start", collector.state == Collector.State.DORMANT)

	await _place(Vector3(-3, 0.05, -5), 0)
	await _walk("move_forward", 1.5)
	_check("lobby wall stops the player", player.global_position.z > -7.0)

	await _place(Vector3(0, 0.05, 1.5), 180)
	await _walk("move_forward", 1.5)
	_check("exit door blocks before final rewrite", player.global_position.z < 3.0 and not GameState.escaped)

	await _place(Vector3(0, 0.05, -34), 0)
	await _frames(30)
	_check("archive floor has collision", player.global_position.y > -0.1)
	await _place(Vector3(-3, 0.05, -34), 90)
	await _walk("move_forward", 1.5)
	_check("archive walls have collision", player.global_position.x > -4.0)

	await _place(Vector3(-2, 0.05, -18.5), 0)
	await _walk("move_forward", 1.5)
	_check("fire wall blocks before fire rewrite", player.global_position.z > -19.4)

	await _place(Vector3(2.5, 0.05, -24.8), -90)
	await _walk("move_forward", 1.5)
	_check("office wall blocks before curator rewrite", player.global_position.x < 4.0)

	var fire_card: Node3D = world.get_node("FirePickup")
	await _place(Vector3(0.2, 0.05, -10.5), 0)
	await _aim_at(fire_card)
	_check("cannot reach a card 3 m away", player._target == null)

	await _use(fire_card, Vector3(-1.6, 0.05, -10.5))
	_check("collect fire card", "fire_1987" in GameState.inventory)
	ui.inventory.selected_card_id = "fire_1987"
	await _use(world.get_node("FireExhibit"), Vector3(0.6, 0.05, -17.3))
	_check("rewrite fire exhibit", GameState.fire_rewritten)
	await _frames(5)
	_check("Collector wakes up after fire rewrite", collector.state != Collector.State.DORMANT and collector.visible)
	collector.process_mode = Node.PROCESS_MODE_DISABLED

	await _place(Vector3(-2, 0.05, -18.5), 0)
	await _walk("move_forward", 1.5)
	_check("player walks through the fire breach", player.global_position.z < -20.2)

	await _capture_and_retry()
	_check("retry -> lobby checkpoint", _near(Vector3(0, 0, 0)))

	await _use(world.get_node("CuratorPickup"), Vector3(-2.2, 0.05, -23))
	_check("collect curator card", "curator_missing" in GameState.inventory)
	ui.inventory.selected_card_id = "curator_missing"
	await _use(world.get_node("CuratorExhibit"), Vector3(0.5, 0.05, -23.5))
	_check("rewrite curator exhibit", GameState.curator_rewritten)

	var archive_door: Node3D = world.get_node("ArchiveDoor_G2")
	await _use(archive_door, Vector3(0, 0.05, -28.8))
	_check("archive door stays locked without key", not GameState.archive_entered)

	await _place(Vector3(2.5, 0.05, -24.8), -90)
	await _walk("move_forward", 1.5)
	_check("player walks into the office", player.global_position.x > 4.8)

	await _use(world.get_node("ArchiveKey"), Vector3(7.4, 0.05, -24.8))
	_check("take archive key", GameState.has_archive_key)

	await _capture_and_retry()
	_check("retry -> office checkpoint", _near(Vector3(5.4, 0, -24.8)))

	await _use(archive_door, Vector3(0, 0.05, -28.6))
	_check("archive door opens with key", GameState.archive_entered)
	await _place(Vector3(0, 0.05, -28.6), 0)
	await _walk("move_forward", 1.0)
	_check("player walks into the archive", player.global_position.z < -30.6)

	await _capture_and_retry()
	_check("retry -> archive checkpoint", _near(Vector3(0, 0, -31.4)))

	await _use(world.get_node("EscapePickup"), Vector3(1.8, 0.05, -31.5))
	_check("collect escape card", "escape_future" in GameState.inventory)
	ui.inventory.selected_card_id = "escape_future"
	await _use(world.get_node("FinalExhibit"), Vector3(0, 0.05, -36.2))
	_check("rewrite final exhibit", GameState.final_rewritten)
	_check("exit door opens", not world.get_node("ExitDoor_G4").visible)
	_check("Collector hunts after final rewrite", collector.state == Collector.State.HUNT)
	
	await _place(Vector3(0, 0.05, 1.5), 180)
	await _walk("move_forward", 1.5)
	_check("Collector stops after escaping", collector.state == Collector.State.DORMANT)

	ui.restart_game()
	await _frames(5)
	_check("restart -> lobby", _near(Vector3(0, 0, 0)))
	_check("restart brings back key and closes archive", world.get_node("ArchiveKey").visible and archive_door.visible)
	await _place(Vector3(-2, 0.05, -18.5), 0)
	await _walk("move_forward", 1.5)
	_check("fire wall blocks again after restart", player.global_position.z > -19.4)
	await _place(Vector3(2.5, 0.05, -24.8), -90)
	await _walk("move_forward", 1.5)
	_check("office wall seals again after restart", player.global_position.x < 4.0)


func _run_collector() -> void:
	collector.process_mode = Node.PROCESS_MODE_INHERIT
	await _place(Vector3(0, 0.05, 0), 0)
	GameState.collect_card("fire_1987")
	GameState.place_card("fire_exhibit", "fire_1987")
	await _frames(5)

	var visited := {}
	var t := 0.0
	while t < 40.0:
		visited[collector._route_index] = true
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_check("Collector patrols the whole loop without getting stuck (%d/%d points)" % [visited.size(), collector._route.size()],
		visited.size() == collector._route.size())
	_check("Collector never catches a player in the safe lobby", not GameState.captured)

	await _place(collector._route[collector._route_index] + Vector3(0, 0.05, 0), 0)
	t = 0.0
	while t < 5.0 and not GameState.captured:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_check("Collector chases and catches the player in the gallery", GameState.captured)

	ui.retry_game()
	await _frames(5)
	_check("retry after capture -> lobby", _near(Vector3(0, 0, 0)))
	_check("Collector reset with protection", collector._protected_time > 0.0 and collector.state == Collector.State.PATROL)


func _check(name: String, ok: bool) -> void:
	if ok:
		passed += 1
		print("  PASS  ", name)
	else:
		failed += 1
		print("  FAIL  ", name, "   (player at ", player.global_position, ")")


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _place(pos: Vector3, yaw_degrees: float) -> void:
	player.respawn(Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_degrees)), pos))
	await _frames(3)


func _walk(action: String, seconds: float) -> void:
	Input.action_press(action)
	await get_tree().create_timer(seconds, true, true).timeout
	Input.action_release(action)
	await _frames(2)


func _aim_at(target: Node3D) -> void:
	var d := target.global_position - player.head.global_position
	player.rotation.y = atan2(-d.x, -d.z)
	player.head.rotation.x = atan2(d.y, Vector2(d.x, d.z).length())
	await _frames(3)


func _use(target: Node3D, stand_at: Vector3) -> void:
	await _place(stand_at, 0)
	await _aim_at(target)
	if player._target != target:
		print("  (could not aim at ", target.name, ", ray hit ", player._target, ")")
	player._interact()
	await _frames(3)


func _capture_and_retry() -> void:
	GameState.capture()
	await _frames(2)
	ui.retry_game()
	await _frames(5)


func _near(p: Vector3) -> bool:
	var a := player.global_position
	return Vector2(a.x - p.x, a.z - p.z).length() < 0.3
