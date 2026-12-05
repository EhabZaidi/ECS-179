class_name Collector
extends CharacterBody3D
## The Collector. Dormant -> Patrol -> Chase -> Search. Values from docs/game-design.md.

enum State { DORMANT, PATROL, CHASE, SEARCH }

@export var patrol_speed := 2.0
@export var chase_speed := 3.8
## Node3D whose Marker3D children are the patrol points, in order.
@export var patrol_route_path: NodePath
## Marker3D where the Collector appears and resets to.
@export var spawn_point_path: NodePath

var state := State.DORMANT
var _route: Array[Vector3] = []
var _route_index := 0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var _shape: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	add_to_group("respawn_listener")
	for point in get_node(patrol_route_path).get_children():
		if point is Node3D:
			_route.append(point.global_position)
	RealityManager.reality_shifted.connect(func(_flag, _value): _sync_with_game_state())
	_go_dormant()
	_sync_with_game_state()


func _physics_process(delta: float) -> void:
	if state == State.DORMANT:
		return
	if not is_on_floor():
		velocity.y -= _gravity * delta
	match state:
		State.PATROL:
			_patrol()
	move_and_slide()


# ---------- activation ----------

## Turns on after the fire rewrite, off after the final rewrite or a restart.
func _sync_with_game_state() -> void:
	var should_be_active := GameState.collector_active()
	if should_be_active and state == State.DORMANT:
		_activate()
	elif not should_be_active and state != State.DORMANT:
		_go_dormant()


func _activate() -> void:
	global_position = (get_node(spawn_point_path) as Node3D).global_position
	velocity = Vector3.ZERO
	visible = true
	_shape.set_deferred("disabled", false)
	_route_index = 0
	state = State.PATROL
	print("Collector: active, patrolling")


func _go_dormant() -> void:
	state = State.DORMANT
	velocity = Vector3.ZERO
	visible = false
	_shape.set_deferred("disabled", true)


## Called by Mehak's CheckpointManager on Retry/Restart (group "respawn_listener").
## Step 4 adds the 3 s protection; for now it just resets to the spawn point.
func on_player_respawned(_checkpoint: String) -> void:
	_go_dormant()
	_sync_with_game_state()


# ---------- patrol ----------

func _patrol() -> void:
	if _route.is_empty():
		return
	if _flat_distance(_route[_route_index]) < 0.3:
		_route_index = (_route_index + 1) % _route.size()
	_move_toward(_route[_route_index], patrol_speed)


# ---------- helpers ----------

func _move_toward(target: Vector3, speed: float) -> void:
	var to := target - global_position
	to.y = 0.0
	if to.length() < 0.05:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var dir := to.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	look_at(global_position + dir, Vector3.UP)


func _flat_distance(p: Vector3) -> float:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length()
