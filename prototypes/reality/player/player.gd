class_name Player
extends CharacterBody3D

@export var walk_speed := 3.0
@export var sprint_speed := 4.5
@export var mouse_sensitivity := 0.002
@export var game_ui_path: NodePath
@export var walk_step_interval := 0.52
@export var sprint_step_interval := 0.34
@export var min_step_speed := 0.2

@onready var head: Node3D = $Head
@onready var ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var _footstep_player: AudioStreamPlayer3D = $FootstepPlayer3D
@onready var desc_place_sfx: AudioStreamPlayer = %DescriptionPlaceSound
@onready var fire_audio: AudioStreamPlayer3D = %FireAudio
@onready var office_sound: AudioStreamPlayer3D = %OfficeSound
@onready var heartbeat: AudioStreamPlayer = %Heartbeat
@onready var key_sound: AudioStreamPlayer = %KeySound
@onready var door_sound: AudioStreamPlayer = %ArchiveDoorSound

var game_ui: Node
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _target: Object = null
var _state_changed := false
var _step_timer := 0.0
var fire_before: bool = false
var office_before: bool = false
var final_before: bool = false
var key_before: bool = false
var archive_before: bool = false

func _ready() -> void:
	game_ui = get_node_or_null(game_ui_path)
	if game_ui == null:
		push_warning("Player: game_ui_path is not set, prompts and feedback will not show.")
	ray.add_exception(self)
	GameState.changed.connect(_on_state_changed)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if _menu_open():
		return
	if event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))
	elif event.is_action_pressed("interact"):
		_interact()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	var input := Vector2.ZERO
	if not _menu_open():
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()
	
	_update_footsteps(delta)
	_update_target()

func _update_footsteps(delta: float) -> void:
	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	var is_moving_on_ground := is_on_floor() and horiz_speed > min_step_speed and not _menu_open()
	if not is_moving_on_ground:
		# Reset so the first step plays promptly the next time movement starts
		_step_timer = 0.0
		return
	var interval := sprint_step_interval if horiz_speed > (walk_speed + sprint_speed) * 0.5 else walk_step_interval
	_step_timer -= delta
	if _step_timer <= 0.0:
		_step_timer = interval
		if _footstep_player and _footstep_player.stream:
			_footstep_player.play()

func respawn(at: Transform3D) -> void:
	global_position = at.origin
	rotation = Vector3(0, at.basis.get_euler().y, 0)
	head.rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	_target = null


func _update_target() -> void:
	var hit: Object = ray.get_collider() if ray.is_colliding() else null
	if hit != null and not hit.has_method("interact"):
		hit = null
	_target = hit
	if game_ui == null:
		return
	if _target != null and _target.has_method("get_prompt") and _target.get_prompt() != "":
		game_ui.show_interaction_prompt(_target.get_prompt())
	else:
		game_ui.hide_interaction_prompt()


func _interact() -> void:
	ray.force_raycast_update()
	_update_target()
	if _target == null or not is_instance_valid(_target):
		return
	var selected := ""
	if game_ui != null and game_ui.get_selected_card_id() != null:
		selected = game_ui.get_selected_card_id()
	_state_changed = false
	var message: String = _target.interact(selected)
	if game_ui != null and message != "":
		game_ui.show_feedback(message, _state_changed)
		if GameState.fire_rewritten and not fire_before:
			if desc_place_sfx and desc_place_sfx.stream:
				desc_place_sfx.play()
			if fire_audio and fire_audio.stream:
				fire_audio.play()
			fire_before = true
		
		if GameState.curator_rewritten and not office_before:
			if desc_place_sfx and desc_place_sfx.stream:
				desc_place_sfx.play()
			if office_sound and office_sound.stream:
				office_sound.play()
			office_before = true
			
		if GameState.final_rewritten and not final_before:
			if desc_place_sfx and desc_place_sfx.stream:
				desc_place_sfx.play()
			if heartbeat and heartbeat.stream:
				heartbeat.play()
			final_before = true
			
		if GameState.has_archive_key and not key_before:	
			if key_sound and key_sound.stream:
				key_sound.play()
			key_before = true
			
		if GameState.archive_entered and not archive_before:	
			if door_sound and door_sound.stream:
				door_sound.play()
			archive_before = true

func _on_state_changed() -> void:
	_state_changed = true


func _menu_open() -> bool:
	return game_ui != null and game_ui.is_menu_open()
