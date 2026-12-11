class_name Collector
extends CharacterBody3D
## The Collector. Dormant -> Patrol -> Chase -> Search. Values from docs/game-design.md.

enum State { DORMANT, PATROL, CHASE, SEARCH, HUNT }

signal state_changed(new_state: State)

@export var patrol_speed := 2.0
@export var chase_speed := 3.8
@export var sight_range := 10.0            
@export var sight_angle_degrees := 90.0     
@export var time_to_notice := 0.5           
@export var time_to_lose := 3.0             
@export var capture_distance := 0.8         
@export var search_duration := 6.0
@export var respawn_protection := 3.0
## Node3D whose Marker3D children are the patrol points, in order.
@export var patrol_route_path: NodePath
## Marker3D where the Collector appears and resets to.
@export var spawn_point_path: NodePath
## The Player node.                                                               
@export var player_path: NodePath
## Final escape: the Collector hunts the player all the way to the exit.
@export var hunt_speed := 4.0      # faster than walking (3), slower than sprinting (4.5)
@export var hunt_delay := 2.0      # seconds it waits before it starts running
## Marker3D where the hunt starts (in the archive).
@export var hunt_spawn_path: NodePath
@export var hunt_retry_distance := 3.5
## Marker3D at the fire breach. Used when the player respawns at the office checkpoint.
@export var office_respawn_path: NodePath
@export var ambush_trigger_path: NodePath
@export var ambush_spot_path: NodePath
@export var ambush_delay := 0.8   
@export var hear_walk_distance := 3.1
@export var hear_sprint_distance := 6.0
@export var sprint_threshold := 3.5
@export var active_noise_stream: AudioStream

var state := State.DORMANT
var _route: Array[Vector3] = []
var _route_index := 0
var _route_wait: Array[float] = []   
var _route_face: Array = []          
var _route_only_if: Array = []       
var _wait_time := 0.0
var _seen_time := 0.0      
var _unseen_time := 0.0    
var _last_seen := Vector3.ZERO  
var _search_time := 0.0
var _protected_time := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
const TRAIL_SPACING := 0.5   # metres between remembered player positions
const TRAIL_MAX := 80        # about 40 m of trail
var _trail: Array[Vector3] = []
var _path_target := Vector3.ZERO
var _direct := true
var _repath_time := 0.0
var _ambush_done := false

@onready var _shape: CollisionShape3D = $CollisionShape3D
@onready var _player: Node3D = get_node(player_path)  
@onready var _noise_player: AudioStreamPlayer3D = $NoisePlayer3D

func _ready() -> void:
	if _noise_player and active_noise_stream:
		_noise_player.stream = active_noise_stream
	add_to_group("respawn_listener")
	for point in get_node(patrol_route_path).get_children():
		if point is Node3D:
			_route.append(point.global_position)
			_route_wait.append(float(point.get_meta("wait", 0.0)))
			_route_face.append(point.get_meta("face") if point.has_meta("face") else null)
			_route_only_if.append(String(point.get_meta("only_if", "")))
	RealityManager.reality_shifted.connect(func(_flag, _value): _sync_with_game_state())
	GameState.changed.connect(_sync_with_game_state)
	_go_dormant()
	_sync_with_game_state()
	if not ambush_trigger_path.is_empty():
		(get_node(ambush_trigger_path) as Area3D).body_entered.connect(_on_ambush_trigger)


func _physics_process(delta: float) -> void:
	if state == State.DORMANT:
		return
	_record_player_trail()
	if _protected_time > 0.0:
		_protected_time -= delta
		if _protected_time <= 0.0:
			print("Collector: protection over")
	if not is_on_floor():
		velocity.y -= _gravity * delta
	match state:
		State.PATROL:
			_patrol(delta)
		State.CHASE:          
			_chase(delta)
		State.SEARCH:
			_search(delta)
		State.HUNT:
			_hunt(delta)
	move_and_slide()


func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	state = new_state
	_seen_time = 0.0
	_unseen_time = 0.0
	_search_time = 0.0
	_repath_time = 0.0
	_wait_time = 0.0
	_update_noise_for_state(new_state)
	print("Collector: ", State.keys()[new_state])
	state_changed.emit(new_state)


# ---------- activation ----------

func _sync_with_game_state() -> void:
	if not GameState.collector_active():
		if state != State.DORMANT:
			_go_dormant()
	elif GameState.final_rewritten:
		if state != State.HUNT:
			_start_hunt()
	elif state == State.DORMANT:
		_route_index = 0
		_activate((get_node(spawn_point_path) as Node3D).global_position)


func _activate(at: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	visible = true
	_shape.set_deferred("disabled", false)
	_set_state(State.PATROL)


func _go_dormant() -> void:
	_set_state(State.DORMANT)
	_stop_noise()
	velocity = Vector3.ZERO
	visible = false
	_shape.set_deferred("disabled", true)

func _update_noise_for_state(target_state: State) -> void:
	if _noise_player == null:
		return
	var should_make_noise := target_state in [State.CHASE, State.SEARCH, State.HUNT]
	if not should_make_noise:
		_stop_noise()
		return
	if _noise_player.stream == null and active_noise_stream != null:
		_noise_player.stream = active_noise_stream
	if not _noise_player.playing:
		_noise_player.play()


func _stop_noise() -> void:
	if _noise_player and _noise_player.playing:
		_noise_player.stop()

## Called by Mehak's CheckpointManager on Retry/Restart, AFTER the player has been moved.
func on_player_respawned(checkpoint: String) -> void:
	_trail.clear()
	_go_dormant()
	if not GameState.collector_active():
		return   # Restart: stays dormant until the fire is rewritten again
	if GameState.final_rewritten:
		_start_hunt()   # same 1 s pause as the first time
		# Start the same distance behind the player as the first time, not all the way back in the corner.
		var back := global_position - _player.global_position
		back.y = 0.0
		if back.length() > hunt_retry_distance:
			var p := _player.global_position + back.normalized() * hunt_retry_distance
			global_position = Vector3(p.x, global_position.y, p.z)
		return
	if checkpoint == "office" and not office_respawn_path.is_empty():
		_activate((get_node(office_respawn_path) as Node3D).global_position)
		_route_index = _nearest_reachable_waypoint()
	else:
		_route_index = _farthest_waypoint_from_player()
		_activate(_route[_route_index])
	_protected_time = respawn_protection
	print("Collector: reset after respawn, protected for %.0f s" % respawn_protection)


# ---------- patrol ----------

func _patrol(delta: float) -> void:
	if _can_hear_player():
		_set_state(State.CHASE)
		return
	if _can_see_player(true):
		_seen_time += delta
		if _seen_time >= time_to_notice:
			_set_state(State.CHASE)
			return
	else:
		_seen_time = 0.0

	if _route.is_empty():
		return

	# Standing at a lookout point.
	if _wait_time > 0.0:
		_wait_time -= delta
		velocity.x = 0.0
		velocity.z = 0.0
		if _wait_time <= 0.0:
			_route_index = (_route_index + 1) % _route.size()
		return

	if _flat_distance(_route[_route_index]) < 0.3:
		if _should_wait_at(_route_index):
			_wait_time = _route_wait[_route_index]
			var face = _route_face[_route_index]
			if face is Vector3:
				look_at(Vector3(face.x, global_position.y, face.z), Vector3.UP)
			return
		_route_index = (_route_index + 1) % _route.size()
	_move_toward(_route[_route_index], patrol_speed)


## A point only makes it stop if it has a wait time, and its only_if flag (if any) is true.
func _should_wait_at(i: int) -> bool:
	if _route_wait[i] <= 0.0:
		return false
	var flag: String = _route_only_if[i]
	return flag.is_empty() or bool(GameState.get(flag))


# ---------- chase (NEW) ----------

func _chase(delta: float) -> void:
	# Player reached a safe room: stop at the boundary and search from here.
	if _player_in_safe_zone():
		_last_seen = global_position
		_set_state(State.SEARCH)
		return

	if _can_see_player(false):
		_last_seen = _player.global_position
		_unseen_time = 0.0
	else:
		_unseen_time += delta
		if _unseen_time >= time_to_lose:
			_set_state(State.SEARCH)
			return

	_pursue(_last_seen, chase_speed, delta)

	if _flat_distance(_player.global_position) <= capture_distance:
		GameState.capture()
		

# ---------- search ----------

func _search(delta: float) -> void:
	if _can_see_player(true):
		_seen_time += delta
		if _seen_time >= time_to_notice:
			_set_state(State.CHASE)
			return
	else:
		_seen_time = 0.0

	_search_time += delta
	if _search_time >= search_duration:
		_route_index = _nearest_reachable_waypoint()
		_set_state(State.PATROL)
		return

	if _flat_distance(_last_seen) > 0.3:
		_move_toward(_last_seen, patrol_speed)
	else:
		# At the spot: stand still and slowly turn to look around.
		velocity.x = 0.0
		velocity.z = 0.0
		rotate_y(1.5 * delta)


## Nearest patrol point with no wall in between, so it never walks into a wall.
func _nearest_reachable_waypoint() -> int:
	var best := _route_index
	var best_distance := INF
	var space := get_world_3d().direct_space_state
	for i in _route.size():
		var from := global_position + Vector3.UP
		var to := _route[i] + Vector3.UP
		var query := PhysicsRayQueryParameters3D.create(from, to)
		query.exclude = [get_rid(), (_player as CollisionObject3D).get_rid()]
		if not space.intersect_ray(query).is_empty():
			continue   # something is in the way
		var d := _flat_distance(_route[i])
		if d < best_distance:
			best_distance = d
			best = i
	return best

# ---------- final hunt ----------

func _start_hunt() -> void:
	if not hunt_spawn_path.is_empty():
		global_position = (get_node(hunt_spawn_path) as Node3D).global_position
	velocity = Vector3.ZERO
	visible = true
	_shape.set_deferred("disabled", false)
	_protected_time = hunt_delay
	_ambush_done = false
	_set_state(State.HUNT)


## Always knows where the player is. Ignores safe rooms, sight and giving up.
func _hunt(delta: float) -> void:
	if _protected_time > 0.0:   # short pause so the player can start running
		velocity.x = 0.0
		velocity.z = 0.0
		return
	_pursue(_player.global_position, hunt_speed, delta)
	if _flat_distance(_player.global_position) <= capture_distance:
		GameState.capture()

## The player made it back through the fire breach: jump ahead of them, near the lobby.
func _on_ambush_trigger(body: Node3D) -> void:
	if body != _player or state != State.HUNT or _ambush_done or ambush_spot_path.is_empty():
		return
	_ambush_done = true
	global_position = (get_node(ambush_spot_path) as Node3D).global_position
	velocity = Vector3.ZERO
	_repath_time = 0.0
	_protected_time = ambush_delay
	print("Collector: ambush")


# ---------- sight (NEW) ----------

## True if the player is in range, (optionally) inside the vision cone, and not behind a wall.
func _can_see_player(use_cone: bool) -> bool:
	if _protected_time > 0.0:
		return false
	if _player_in_safe_zone():
		return false
	var eyes := global_position + Vector3.UP * 1.6
	var target := _player.global_position + Vector3.UP * 1.5
	var to := target - eyes
	if to.length() > sight_range:
		return false
	if use_cone:
		var forward := -global_basis.z
		var flat := Vector3(to.x, 0.0, to.z).normalized()
		if rad_to_deg(forward.angle_to(flat)) > sight_angle_degrees / 2.0:
			return false
	var query := PhysicsRayQueryParameters3D.create(eyes, target)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == _player

func _can_hear_player() -> bool:
	var body := _player as CharacterBody3D
	var speed := Vector2(body.velocity.x, body.velocity.z).length()
	var radius := hear_sprint_distance if speed > sprint_threshold else hear_walk_distance
	if _flat_distance(_player.global_position) > radius:
		return false
	return _can_see_player(false)   # same wall, safe-room and protection checks as sight, but no cone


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

func _player_in_safe_zone() -> bool:
	for zone in get_tree().get_nodes_in_group("safe_zone"):
		if zone.player_inside:
			return true
	return false

func _farthest_waypoint_from_player() -> int:
	var best := 0
	var best_distance := -1.0
	for i in _route.size():
		var p := _route[i]
		var d := Vector2(p.x - _player.global_position.x, p.z - _player.global_position.z).length()
		if d > best_distance:
			best_distance = d
			best = i
	return best

func _record_player_trail() -> void:
	var p := _player.global_position
	if _trail.is_empty() or Vector2(p.x - _trail.back().x, p.z - _trail.back().z).length() >= TRAIL_SPACING:
		_trail.append(p)
		if _trail.size() > TRAIL_MAX:
			_trail.pop_front()


## Moves toward goal. If a wall is in the way, heads for the newest point on the
## player's trail it can reach in a straight line instead (the way the player went).
func _pursue(goal: Vector3, speed: float, delta: float) -> void:
	_repath_time -= delta
	if _repath_time <= 0.0:
		_repath_time = 0.2   # re-check 5 times a second, not every frame
		_direct = _clear_path_to(goal)
		if not _direct:
			_path_target = goal
			for i in range(_trail.size() - 1, -1, -1):
				if _clear_path_to(_trail[i]):
					_path_target = _trail[i]
					break
	_move_toward(goal if _direct else _path_target, speed)


## True if a body as wide as the player could slide straight to target without hitting a wall.
func _clear_path_to(target: Vector3) -> bool:
	var shape := SphereShape3D.new()
	shape.radius = 0.35
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), global_position + Vector3.UP)
	var to := target - global_position
	to.y = 0.0
	query.motion = to
	query.exclude = [get_rid(), (_player as CollisionObject3D).get_rid()]
	return get_world_3d().direct_space_state.cast_motion(query)[0] >= 1.0
