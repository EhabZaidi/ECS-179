extends Node3D
## Manual test harness for the fire puzzle until the real player exists.

@onready var pickup := $FirePickup as DescriptionPickup
@onready var exhibit := $FireExhibit as Exhibit
@onready var probe := $PassageProbe as RayCast3D
@onready var status := $CanvasLayer/Status as Label
var _log: Array[String] = []

func _ready() -> void:
	RealityManager.reality_shifted.connect(_on_reality_shifted)
	_show("1 = collect   2 = place   R = restart   E = check passage")

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_1: _show(pickup.interact())
		KEY_2: _show(exhibit.interact("fire_1987"))
		KEY_R: _show(GameState.restart())
		KEY_E: _report_passage()

func _on_reality_shifted(flag: String, value: bool) -> void:
	print(">> REALITY SHIFTED: ", flag, " -> ", value)
	# Collision changes are deferred; wait two physics frames before probing.
	await get_tree().physics_frame
	await get_tree().physics_frame
	_report_passage()

func _report_passage() -> void:
	probe.force_raycast_update()
	_show("Passage BLOCKED" if probe.is_colliding() else "Passage OPEN")

func _show(message: String) -> void:
	_log.append(message)
	if _log.size() > 6:
		_log.pop_front()   # keep only the last 6 messages
	status.text = "\n".join(_log)
	print(message)
