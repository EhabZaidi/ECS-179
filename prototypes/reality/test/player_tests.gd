extends Node

var passed := 0
var failed := 0
var world: Node3D
var player: Player
var ui: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.restart()
	world = load("res://test/player_test.tscn").instantiate()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	player = world.get_node("Player")
	ui = world.get_node("GameUI")
	await _frames(30)
	await _run()
	print("\nPLAYER TESTS: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _run() -> void:
	_check("player lands on the floor", player.is_on_floor() and absf(player.global_position.y) < 0.1)

	await _place(Vector3(-2, 0.05, -3), 0)
	await _walk("move_forward", 1.0)
	var z := player.global_position.z
	_check("walks about 3 m in 1 s (moved %.2f)" % (-3 - z), absf((-3 - z) - 3.0) < 0.4)

	await _place(Vector3(0, 0.05, -1.5), 0)
	Input.action_press("sprint")
	await _walk("move_forward", 1.0)
	Input.action_release("sprint")
	var moved := -1.5 - player.global_position.z
	_check("sprints about 4.5 m in 1 s (moved %.2f)" % moved, absf(moved - 4.5) < 0.4)

	await _place(Vector3(-3, 0.05, -6), 0)
	await _walk("move_forward", 1.5)
	_check("lobby wall stops the player", player.global_position.z > -7.9)

	await _place(Vector3(0, 0.05, -2), 180)
	await _walk("move_forward", 1.5)
	_check("locked exit door blocks before final rewrite", player.global_position.z < 0.0 and not GameState.escaped)

	await _place(Vector3(-2.5, 0.05, -18.5), 0)
	await _walk("move_forward", 1.5)
	_check("intact fire wall (G1) blocks before rewrite", player.global_position.z > -19.9)

	var fire_card: Node3D = world.get_node("FirePickup")
	await _place(Vector3(2.5, 0.05, -10.5 + 3.0), 0)
	await _aim_at(fire_card)
	_check("cannot reach a card 3 m away", player._target == null)

	await _place(Vector3(2.5, 0.05, -9.3), 0)
	await _aim_at(fire_card)
	player.rotation.y += PI
	player._interact()
	await _frames(3)
	_check("E after looking away does not use the old target", not "fire_1987" in GameState.inventory)

	await _use(fire_card, Vector3(2.5, 0.05, -9.3))
	_check("E collects the fire card", "fire_1987" in GameState.inventory)
	_check("success feedback shown", ui.hud.feedback_label.visible)

	ui.inventory.selected_card_id = "fire_1987"
	await _use(world.get_node("FireExhibit"), Vector3(0.1, 0.05, -18.0))
	_check("E on fire exhibit rewrites it", GameState.fire_rewritten)

	await _place(Vector3(-2.5, 0.05, -18.5), 0)
	await _walk("move_forward", 1.5)
	_check("player walks through the breach into R3", player.global_position.z < -20.5)

	await _capture_and_retry()
	_check("retry after fire puzzle -> lobby checkpoint", _near(Vector3(0, 0, -3)))

	await _use(world.get_node("CuratorPickup"), Vector3(-2.0, 0.05, -22.5))
	_check("E collects the curator card", "curator_missing" in GameState.inventory)
	ui.inventory.selected_card_id = "curator_missing"
	await _use(world.get_node("CuratorExhibit"), Vector3(0, 0.05, -23.8))
	_check("E on curator exhibit rewrites it", GameState.curator_rewritten)

	await _place(Vector3(2.5, 0.05, -25), -90)
	await _walk("move_forward", 1.5)
	_check("player walks into the revealed office", player.global_position.x > 4.5)

	var archive_door: Node3D = world.get_node("ArchiveDoor_G2")
	await _use(world.get_node("ArchiveKey"), Vector3(6.6, 0.05, -25))
	_check("E takes the archive key", GameState.has_archive_key)
	_check("key disappears after pickup", not world.get_node("ArchiveKey").visible)

	await _capture_and_retry()
	_check("retry after key -> office checkpoint", _near(Vector3(5.3, 0, -25)))
	_check("key kept after retry", GameState.has_archive_key)

	await _use(archive_door, Vector3(0, 0.05, -28.8))
	_check("E on archive door with key opens it", GameState.archive_entered)
	await _place(Vector3(0, 0.05, -28.5), 0)
	await _walk("move_forward", 1.0)
	_check("player walks into the archive", player.global_position.z < -30.5)

	await _capture_and_retry()
	_check("retry in archive -> archive checkpoint", _near(Vector3(0, 0, -31.2)))

	await _use(world.get_node("EscapePickup"), Vector3(3, 0.05, -30.4))
	_check("E collects the escape card", "escape_future" in GameState.inventory)
	ui.inventory.selected_card_id = "escape_future"
	await _use(world.get_node("FinalExhibit"), Vector3(0, 0.05, -36.0))
	_check("E on final exhibit rewrites it", GameState.final_rewritten)
	_check("exit door opens after final rewrite", not world.get_node("ExitDoor_G4").visible)

	await _place(Vector3(0, 0.05, -2), 180)
	await _walk("move_forward", 1.5)
	_check("walking into the exit ends the game", GameState.escaped)

	ui.restart_game()
	await _frames(5)
	_check("restart puts player back in lobby", _near(Vector3(0, 0, -3)))
	_check("restart clears progress", not GameState.fire_rewritten and GameState.inventory.is_empty())
	_check("restart brings the key back", world.get_node("ArchiveKey").visible)
	_check("restart closes the archive door", archive_door.visible)
	await _place(Vector3(-2.5, 0.05, -18.5), 0)
	await _walk("move_forward", 1.5)
	_check("fire wall blocks again after restart", player.global_position.z > -19.9)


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
	var eye: Vector3 = player.head.global_position
	var d := target.global_position - eye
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
	await _place(Vector3(2, 0.05, -14), 0)
	GameState.capture()
	await _frames(2)
	ui.retry_game()
	await _frames(5)


func _near(p: Vector3) -> bool:
	var a := player.global_position
	return Vector2(a.x - p.x, a.z - p.z).length() < 0.3
