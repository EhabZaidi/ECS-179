extends Node
## Automated edge-case checks for the Reality Manager and the fire puzzle.
## Open this scene and press F6 (Run Current Scene). Results print to Output.

const FIRE_ROOM := preload("res://test/fire_room.tscn")

var _room: Node3D
var _passed := 0
var _failed := 0
var _shifts := 0

func _ready() -> void:
	RealityManager.reality_shifted.connect(func(_flag, _value): _shifts += 1)
	GameState.restart()
	_shifts = 0
	await _load_room()

	print("\n--- Fresh run ---")
	_check("wall blocks passage", _passage_blocked())
	_check("intact wall visible", _wall().visible)
	_check("pickup visible", _pickup().visible)
	_check("Collector dormant", not GameState.collector_active())

	print("\n--- Wrong and early actions change nothing ---")
	_exhibit().interact("fire_1987")        # not collected yet
	_exhibit().interact("curator_missing")  # wrong card
	GameState.collect_card("curator_missing")  # too early in the route
	await _settle()
	_check("still blocked", _passage_blocked())
	_check("inventory still empty", GameState.inventory.is_empty())
	_check("no reality shifts", _shifts == 0)

	print("\n--- Collect ---")
	_pickup().interact()
	await _settle()
	_check("card in inventory", "fire_1987" in GameState.inventory)
	_check("pickup hidden", not _pickup().visible)
	_check("pickup collision off", _pickup_shape().disabled)
	_pickup().interact()
	_check("no duplicate card", GameState.inventory.count("fire_1987") == 1)

	print("\n--- Rewrite ---")
	_exhibit().interact("fire_1987")
	await _settle()
	_check("passage open", not _passage_blocked())
	_check("intact wall hidden", not _wall().visible)
	_check("exactly one shift", _shifts == 1)
	_check("Collector active", GameState.collector_active())

	print("\n--- Repeat placement ---")
	_exhibit().interact("fire_1987")
	await _settle()
	_check("no extra shift", _shifts == 1)
	_check("still open", not _passage_blocked())

	print("\n--- Reload room mid-run ---")
	await _load_room()
	_check("still open after reload", not _passage_blocked())
	_check("pickup still hidden after reload", not _pickup().visible)

	print("\n--- Capture and retry ---")
	GameState.capture()
	_check("actions blocked while captured",
		_exhibit().interact("fire_1987").begins_with("Choose Retry"))
	GameState.retry()
	await _settle()
	_check("breach kept after retry", not _passage_blocked())
	_check("card kept after retry", "fire_1987" in GameState.inventory)

	print("\n--- Restart ---")
	GameState.restart()
	await _settle()
	_check("blocked again", _passage_blocked())
	_check("pickup back", _pickup().visible)
	_check("pickup collision back on", not _pickup_shape().disabled)
	_check("inventory cleared", GameState.inventory.is_empty())
	_check("Collector dormant again", not GameState.collector_active())
	_check("restart shifted back once", _shifts == 2)
	await _load_room()
	_check("still blocked after reload", _passage_blocked())

	print("\n=== %d passed, %d failed ===" % [_passed, _failed])

# ---------- helpers ----------

func _load_room() -> void:
	if _room:
		_room.queue_free()
		await get_tree().process_frame
	_room = FIRE_ROOM.instantiate() as Node3D
	add_child(_room)
	await _settle()

## Wait for deferred collision changes to take effect.
func _settle() -> void:
	for i in 3:
		await get_tree().physics_frame

func _passage_blocked() -> bool:
	var probe := _room.get_node("PassageProbe") as RayCast3D
	probe.force_raycast_update()
	return probe.is_colliding()

func _wall() -> Node3D:
	return _room.get_node("WallIntact") as Node3D

func _pickup() -> DescriptionPickup:
	return _room.get_node("FirePickup") as DescriptionPickup

func _pickup_shape() -> CollisionShape3D:
	return _room.get_node("FirePickup/CollisionShape3D") as CollisionShape3D

func _exhibit() -> Exhibit:
	return _room.get_node("FireExhibit") as Exhibit

func _check(label: String, ok: bool) -> void:
	if ok:
		_passed += 1
		print("  PASS  ", label)
	else:
		_failed += 1
		print("  FAIL  ", label)
